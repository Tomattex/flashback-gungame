import { RtmfpRouter, trysteroBridge, VirtualNetwork } from "../../flashnet/index.ts";
import { joinRoom, selfId } from "@trystero-p2p/mqtt";
import { RTMFP_ENDPOINT } from "./game.ts";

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
  }
}

const params = new URLSearchParams(location.search);
const roomCode = params.get("room") ?? "lobby";
const debug = params.has("debug");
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

const net = new VirtualNetwork({ debug });
// Game rooms are hosted by a player's SWF; everyone talks to it over RTMFP
// direct NetStreams, which the patched SWF carries to this router.
const bridge = trysteroBridge({ selfId, room: joinRoom({ appId: "flashback-gungame" }, roomCode) });
const router = new RtmfpRouter({ net, bridge, endpoint: RTMFP_ENDPOINT, debug });

const textResponse = (body: string) => ({ body, headers: { "Content-Type": "text/plain" } });

const local = async (path: string, url: URL, type: string): Promise<Response> => {
  const file = await fetch(new URL(`${import.meta.env.BASE_URL}games/gungame/${path}`, location.origin));
  const response = new Response(await file.arrayBuffer(), { status: file.status, headers: { "Content-Type": type } });
  // Ruffle uses Response.url for loaderInfo.url.
  Object.defineProperty(response, "url", { value: url.href });
  return response;
};

const MIME: Record<string, string> = { mp3: "audio/mpeg", txt: "text/plain", swf: "application/x-shockwave-flash" };

net.listenHttp(
  (url) => /(^|\.)multiplayer\.gg$/.test(url.hostname),
  async (_request, url) => {
    if (url.href === SWF_URL) return local("Project_GunGame.swf", url, MIME.swf!);
    if (REMOTE_ASSETS.has(url.pathname)) return local(`remote${url.pathname}`, url, MIME[url.pathname.split(".").pop()!]!);
    // Many call sites re-request immediately and forever on any I/O error,
    // so the scripts never get one. The backend itself comes later; until
    // then fetchlocationcache.php (requested at startup) gets a neutral answer.
    if (url.pathname === "/gungame/scripts/fetchlocationcache.php") return textResponse("latitude=0&longitude=0&country=");
    if (debug) console.log("[gungame] not emulated yet", url.pathname);
    return textResponse("result=ok");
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
  allowScriptAccess: true,
  autoplay: "on",
  unmuteOverlay: "hidden",
  splashScreen: false,
  maxExecutionDuration: 30,
  letterbox: "on",
  scale: "showAll",
  forceScale: true,
  logLevel: debug ? "info" : "error",
  ...net.ruffleConfig(),
});

window.addEventListener("beforeunload", () => {
  router.dispose();
  bridge.close();
  net.dispose();
});
