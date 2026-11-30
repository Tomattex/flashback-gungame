import { createSession, RtmfpRouter, trysteroBridge, VirtualNetwork } from "../../flashnet/index.ts";
import { joinRoom, selfId } from "@trystero-p2p/mqtt";
import { BASE_PASSWORD, passwordHash, type Vault } from "./backend.ts";
import { BACKEND_ENDPOINT, gungame, RTMFP_ENDPOINT } from "./game.ts";
import { createTraffic, recordMessage, type Traffic } from "./traffic.ts";

type RufflePlayerElement = HTMLElement & {
  load?: (config: object) => unknown;
  ruffle?: () => { load(config: object): unknown };
};

declare global {
  interface Window {
    RufflePlayer: {
      newest(): {
        createPlayer?: () => RufflePlayerElement;
        createPlayerElement?: () => RufflePlayerElement;
      };
    };
    /** NetStream message counts by handler (`?debug` only; read by the E2E test). */
    gungameTraffic?: Traffic;
  }
}

const params = new URLSearchParams(location.search);
const roomCode = params.get("room") ?? "lobby";
const debug = params.has("debug");
/**
 * Lighter rendering for slow machines and automated tests: low quality. Not the
 * canvas renderer: it lacks BitmapData.draw, which the game needs on addedToStage.
 */
const lite = params.has("lite");
const VAULT_KEY = "gungame.vault.v1";
/** Where the SWF lived; the archived gungame1q_secure.swf is byte-identical to ours. */
const SWF_URL = "http://www.multiplayer.gg/gungame/Project_GunGame.swf";
/**
 * The live site loaded the game through GunGameLiveVersion.swf, which handed
 * it `customLoaderInfo` = its own URL. §_-eG§.§_-k§ takes the domain from it
 * and §_-JR§/§_-kj§ lock character customisation unless it is
 * www.multiplayer.gg.
 */
const CUSTOM_LOADER_INFO = "http://www.multiplayer.gg/gungame/GunGameLiveVersion.swf";

/**
 * Remote files the game loads at runtime, recovered from the Wayback Machine
 * (tools/gungame/assets-manifest.json) into public/games/gungame/remote/.
 * ominous_piano_atmosphere80a.mp3 was never archived - see the manifest.
 */
const REMOTE_ASSETS = new Set([
  "/gungame/Ambient_Ocean64a.mp3",
  "/gungame/meditari80a.mp3",
  "/gungame/scripts/weeksurvivalscores.txt",
]);

// -- local vault: accounts, levels and clans persist in this browser ---------------

const emptyVault = (): Vault => ({ accounts: [], maps: [], clans: [] });

const loadVault = (): Vault => {
  try {
    const parsed = JSON.parse(localStorage.getItem(VAULT_KEY) ?? "{}") as Partial<Vault>;
    return {
      accounts: Array.isArray(parsed.accounts) ? parsed.accounts : [],
      maps: Array.isArray(parsed.maps) ? parsed.maps : [],
      clans: Array.isArray(parsed.clans) ? parsed.clans : [],
    };
  } catch {
    return emptyVault();
  }
};

/** Upsert by id; the host only ever sends records this browser owns. */
const saveVault = (update: Partial<Vault>): void => {
  const vault = loadVault();
  const merge = <T extends { id: number }>(list: T[], incoming: T[] | undefined): T[] => {
    const byId = new Map(list.map((record) => [record.id, record]));
    for (const record of incoming ?? []) byId.set(record.id, record);
    return [...byId.values()];
  };
  const next: Vault = {
    accounts: merge(vault.accounts, update.accounts),
    maps: merge(vault.maps, update.maps),
    clans: merge(vault.clans, update.clans),
  };
  // A clan this browser's accounts left is no longer ours to keep.
  const ownIds = new Set(next.accounts.map((account) => account.id));
  next.clans = next.clans.filter((clan) => clan.members.some((member) => ownIds.has(member.userId)));
  try {
    localStorage.setItem(VAULT_KEY, JSON.stringify(next));
  } catch (error) {
    console.warn("[gungame] could not save vault:", error);
  }
};

/**
 * The page's line to the backend on the session host. Survives host
 * migration (stateful session); requests made while reconnecting are queued.
 */
class BackendClient {
  #ws: WebSocket | null = null;
  #nextId = 1;
  #pending = new Map<number, { resolve: (body: string) => void; payload: string }>();
  #disposed = false;

  constructor(private readonly proxyUrl: string) {
    this.#connect();
  }

  request(script: string, params: Record<string, string>): Promise<string> {
    return new Promise((resolve) => {
      const id = this.#nextId++;
      const payload = JSON.stringify({ t: "php", id, script, params });
      this.#pending.set(id, { resolve, payload });
      this.#send(payload);
    });
  }

  /** Offer this browser's vault to the backend (again, e.g. after a host change). */
  announce(): void {
    this.#send(JSON.stringify({ t: "hello", vault: loadVault() }));
  }

  dispose(): void {
    this.#disposed = true;
    this.#ws?.close();
  }

  #connect(): void {
    if (this.#disposed) return;
    const ws = new WebSocket(this.proxyUrl);
    ws.binaryType = "arraybuffer";
    this.#ws = ws;
    let buffer = "";
    ws.onopen = () => {
      this.announce();
      for (const { payload } of this.#pending.values()) this.#send(payload);
    };
    ws.onmessage = (event) => {
      buffer += new TextDecoder().decode(new Uint8Array(event.data as ArrayBuffer));
      let end;
      while ((end = buffer.indexOf("\0")) !== -1) {
        const raw = buffer.slice(0, end);
        buffer = buffer.slice(end + 1);
        let message: { t: string; id?: number; body?: string; vault?: Partial<Vault> };
        try {
          message = JSON.parse(raw);
        } catch {
          continue;
        }
        if (message.t === "php" && message.id !== undefined) {
          this.#pending.get(message.id)?.resolve(message.body ?? "");
          this.#pending.delete(message.id);
        } else if (message.t === "vault" && message.vault) {
          saveVault(message.vault);
        }
      }
    };
    ws.onclose = () => {
      if (this.#ws === ws) this.#ws = null;
      if (!this.#disposed) setTimeout(() => this.#connect(), 1000);
    };
  }

  #send(payload: string): void {
    if (this.#ws?.readyState === WebSocket.OPEN) this.#ws.send(new TextEncoder().encode(payload + "\0"));
  }
}

// -- session ------------------------------------------------------------------------

/**
 * Optional TURN relay for players whose NAT blocks direct WebRTC (set at
 * build time: VITE_TURN_URLS=turns:turn.example.com:443,...,
 * VITE_TURN_USERNAME, VITE_TURN_CREDENTIAL - see src/games/gungame/README.md).
 */
const turnUrls = String(import.meta.env.VITE_TURN_URLS ?? "")
  .split(",")
  .map((url) => url.trim())
  .filter(Boolean);
const turnConfig = turnUrls.length
  ? [{ urls: turnUrls, username: import.meta.env.VITE_TURN_USERNAME, credential: import.meta.env.VITE_TURN_CREDENTIAL }]
  : undefined;

const net = new VirtualNetwork({ debug });
const session = await createSession(gungame({ debug }), {
  net,
  bridge: trysteroBridge({ selfId, room: joinRoom({ appId: "flashback-gungame", ...(turnConfig ? { turnConfig } : {}) }, roomCode) }),
  settleMs: 4000,
});
const traffic = createTraffic();
const router = new RtmfpRouter({
  net,
  bridge: session.bridge,
  endpoint: RTMFP_ENDPOINT,
  debug,
  onMessage: debug ? (payload, direction) => void recordMessage(traffic, payload, direction) : undefined,
});
if (debug) window.gungameTraffic = traffic;
const backendProxy = session.ruffleConfig().socketProxy.find(
  (proxy) => `${proxy.host}:${proxy.port}` === BACKEND_ENDPOINT,
);
const backend = new BackendClient(backendProxy!.proxyUrl);

/**
 * Rooms this page hosts, as last registered (updateroominfo tasks 0, 3, 5).
 * A new backend host normally restores them from the replicated state, but
 * after a split-brain merge the winner never had them - so every host change
 * re-registers them.
 */
const ownRooms = new Map<string, Array<Record<string, string>>>();

session.on("host-changed", (hostId, isHost) => {
  console.log("[gungame] backend host:", hostId, isHost ? "(us)" : "");
  backend.announce();
  for (const requests of ownRooms.values()) {
    for (const request of requests) void backend.request("updateroominfo.php", request);
  }
});
if (debug) {
  console.log("[gungame] self:", session.selfId);
  session.on("join", (peerId) => console.log("[gungame] peer joined:", peerId));
  session.on("leave", (peerId) => console.log("[gungame] peer left:", peerId));
}

// -- HTTP: multiplayer.gg ---------------------------------------------------------------

const formParams = (body: string, url: URL): Record<string, string> => {
  const result: Record<string, string> = {};
  for (const [key, value] of url.searchParams) result[key] = value;
  for (const [key, value] of new URLSearchParams(body)) result[key] = value;
  return result;
};

/**
 * NetworkEngine's room requests do `loader = new URLLoader(request)` and
 * later `loader.load(request)`. Flash cancels the constructor's load, so the
 * server saw one request and the SWF got one COMPLETE (which starts the 25 s
 * heartbeat interval). Ruffle runs both. An identical request right after its
 * twin is that phantom first load: leave it pending forever.
 */
const recentRequests = new Map<string, number>();
const isDuplicate = (key: string): boolean => {
  const now = Date.now();
  for (const [seen, at] of recentRequests) if (now - at > 2000) recentRequests.delete(seen);
  if (recentRequests.has(key)) return true;
  recentRequests.set(key, now);
  return false;
};

/**
 * Answer an intercepted request. Ruffle names what a Loader/Sound loaded
 * after Response.url (loaderInfo.url), and a Response made in the page has
 * none ("Failed to parse loader URL ... relative URL without a base"), so it
 * gets the URL the SWF asked for.
 */
const reply = (url: URL, body: BodyInit | null, type: string, status = 200): Response => {
  const response = new Response(body, { status, headers: { "Content-Type": type } });
  Object.defineProperty(response, "url", { value: url.href });
  return response;
};

const textResponse = (url: URL, body: string) => reply(url, body, "text/plain");

const local = async (path: string, url: URL, type: string): Promise<Response> => {
  const file = await fetch(new URL(`${import.meta.env.BASE_URL}games/gungame/${path}`, location.origin));
  return reply(url, await file.arrayBuffer(), type, file.status);
};

/** Two-letter region of the browser's locale, for the room list / scoreboard flags. */
const country = (navigator.languages ?? [navigator.language])
  .map((tag) => tag.match(/-([A-Za-z]{2})\b/)?.[1]?.toUpperCase())
  .find((code): code is string => !!code) ?? "";

/** Scripts that the backend handles (the rest are answered right here). */
const BACKEND_SCRIPTS = new Set([
  "updateroominfo.php",
  "getrooms.php",
  "account6.php",
  "maps3.php",
  "clans.php",
  "getplayercounthistory.php",
  "sessionlog.php",
]);

const MIME: Record<string, string> = { mp3: "audio/mpeg", txt: "text/plain", swf: "application/x-shockwave-flash" };

net.listenHttp(
  (url) => /(^|\.)multiplayer\.gg$/.test(url.hostname),
  async (request, url) => {
    if (url.href === SWF_URL) return local("Project_GunGame.swf", url, MIME.swf!);
    // Many call sites re-request immediately and forever on any I/O error
    // (reference/gungame/http-protocol.md, section 16): never answer with one.
    if (url.pathname === "/gungame/scripts/weeksurvivalscores.txt") {
      const live = await backend.request("weeksurvivalscores.txt", {});
      // Nobody scored this week: show the last archived board.
      return live ? textResponse(url, live) : local(`remote${url.pathname}`, url, MIME.txt!);
    }
    if (REMOTE_ASSETS.has(url.pathname)) return local(`remote${url.pathname}`, url, MIME[url.pathname.split(".").pop()!]!);
    const script = url.pathname.match(/^\/gungame\/scripts\/([^/]+)$/)?.[1];
    if (script === "fetchlocationcache.php") {
      // Geo-IP of the player (§_-eG§.as:766-797). No lookup service: the
      // browser's locale gives the flag, distances show 0 km.
      return textResponse(url, `latitude=0&longitude=0&country=${country}`);
    }
    if (!script) {
      // A file we don't have - ominous_piano_atmosphere80a.mp3 (never archived,
      // see tools/gungame/assets-manifest.json). Like on the dead server, the
      // Sound fails and that music stays silent; drop the file into
      // public/games/gungame/remote/gungame/ and REMOTE_ASSETS to restore it.
      if (debug) console.log("[gungame] missing file", url.pathname);
      return reply(url, null, "text/plain", 404);
    }
    if (!BACKEND_SCRIPTS.has(script)) {
      // metrics.php (Newgrounds only, §_-O§.as:43-50) and anything unknown.
      if (debug) console.log("[gungame] answered locally", url.pathname);
      return textResponse(url, "result=ok");
    }
    const body = request.method === "POST" ? await request.text() : "";
    if (script === "updateroominfo.php" && isDuplicate(`${url.href} ${body}`)) return new Promise<never>(() => {});
    const form = formParams(body, url);
    // The backend runs in another player's browser: it only ever sees password hashes.
    for (const key of ["password", "userpassword"]) if (form[key]) form[key] = passwordHash(form[key]!);
    if (script === "updateroominfo.php" && form.basePasswordString === BASE_PASSWORD) rememberRoom(form);
    return textResponse(url, await backend.request(script, form));
  },
);

function rememberRoom(form: Record<string, string>): void {
  const address = form.addressstring ?? "";
  const task = form.taskstring;
  if (task === "0") ownRooms.set(address, [form]);
  else if (task === "2") ownRooms.delete(address);
  else if ((task === "3" || task === "5") && ownRooms.has(address)) {
    const requests = ownRooms.get(address)!.filter((request) => request.taskstring !== task);
    ownRooms.set(address, [...requests, form]);
  }
}

// YouTube Data API (jukebox titles, §_-Uj§/§_-I9§). The host relays a chat
// line with a YouTube link only once the title arrived (§_-Uj§.§_-Kg§), so
// answer with a neutral title instead of letting the message vanish.
net.listenHttp(
  (url) => url.hostname === "www.googleapis.com" && url.pathname.startsWith("/youtube/"),
  (_request, url) => reply(url, JSON.stringify({ items: [{ snippet: { title: "YouTube (offline)" } }] }), "application/json"),
);

// YouTube's AS3 API player (apiplayer?version=3) was retired; the jukebox
// (§_-I9§) calls it without null checks. Serve the offline stand-in built by
// tools/gungame/build.sh (youtube-stub/): it is "ready" and every video ends
// at once, so the background music comes back.
net.listenHttp(
  (url) => url.hostname === "www.youtube.com" && url.pathname === "/apiplayer",
  (_request, url) => local("youtube-offline.swf", url, MIME.swf!),
);

// Google Analytics (AS3 mode, UA-47882935-3, §_-O§.as:30): its GIF beacons get
// a blank 1x1 GIF, so nothing leaves the page and nothing errors.
const BLANK_GIF = Uint8Array.from(atob("R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7"), (c) => c.charCodeAt(0));
net.listenHttp(
  (url) => /(^|\.)google-analytics\.com$/.test(url.hostname),
  (_request, url) => reply(url, BLANK_GIF, "image/gif"),
);

// Everything else off-site (policy files, ...) is gone - answer locally
// instead of leaking requests.
net.listenHttp(
  (url) => url.origin !== location.origin && /^https?:$/.test(url.protocol),
  (_request, url) => {
    if (debug) console.log("[gungame] blocked", url.href);
    return reply(url, null, "text/plain", 404);
  },
);

// -- Ruffle ------------------------------------------------------------------------------

const ruffleSource = window.RufflePlayer.newest();
const player = (ruffleSource.createPlayerElement ?? ruffleSource.createPlayer)!.call(ruffleSource);
document.getElementById("player-slot")!.appendChild(player);
(player.ruffle?.() ?? player).load!({
  url: SWF_URL,
  parameters: { customLoaderInfo: CUSTOM_LOADER_INFO },
  upgradeToHttps: false,
  allowNetworking: "all",
  // The game itself never uses ExternalInterface; only the GA library would.
  allowScriptAccess: false,
  autoplay: "on",
  unmuteOverlay: "hidden",
  splashScreen: false,
  maxExecutionDuration: 30,
  // The live site embedded the game at exactly 850x600, so the NO_SCALE +
  // TOP_LEFT it sets on startup (GunGameMain.as:210) changed nothing there.
  // Here it would pin the scaled stage to the top-left corner and turn
  // Ruffle's letterbox off, showing StartupOverlayClip's gray frame and the
  // off-stage junk past it: keep the stage centered and letterboxed.
  letterbox: "on",
  scale: "showAll",
  forceScale: true,
  salign: "",
  forceAlign: true,
  logLevel: debug ? "info" : "error",
  ...(lite ? { quality: "low" } : {}),
  ...session.ruffleConfig(),
});

window.addEventListener("beforeunload", () => {
  backend.dispose();
  router.dispose();
  session.leave();
  net.dispose();
});
