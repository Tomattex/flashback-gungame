import {
  defineGame,
  framed,
  type GameDefinition,
  type GameServer,
  type GameServerContext,
  type MessageSocket,
  nullTerminated,
  type Socket,
  text,
} from "../../flashnet/index.ts";
import { type BackendState, GungameBackend, type Params, type Vault } from "./backend.ts";

/**
 * Project Gungame (Chaz Robinson, multiplayer.gg) server emulation.
 *
 * Game rooms are peer-hosted: the creating player's SWF is the room server
 * and everyone else connects to it over RTMFP direct NetStreams
 * (§_-hn§/NetworkEngine.as; routed by flashnet's RtmfpRouter). What used to
 * be central is the PHP backend under multiplayer.gg/gungame/scripts/ -
 * accounts, the room list, the level vault and clans. That backend runs
 * here, on the session host, and every page reaches it through one virtual
 * socket (null-terminated JSON), like Tiny Tanks:
 *
 *   page -> host  { t: "hello", vault }                  offer the browser's records
 *                 { t: "php", id, script, params }       one scripts/* request
 *   host -> page  { t: "php", id, body }                 the response body
 *                 { t: "vault", vault }                  records this browser owns
 */

export const BACKEND_ENDPOINT = "backend.multiplayer.gg:7777";
/** Where the patched NetConnection (tools/gungame/shim) connects for rtmfp://pggpackets.multiplayer.gg/. */
export const RTMFP_ENDPOINT = "pggpackets.multiplayer.gg:1935";

export interface GungameOptions {
  backendEndpoint?: string;
  debug?: boolean;
  /** Clock for the backend (tests). */
  now?: () => number;
}

type ClientMessage =
  | { t: "hello"; vault?: Partial<Vault> }
  | { t: "php"; id: number; script: string; params: Params };

interface SavedState {
  backend: BackendState;
  /** account id -> peer ids whose browser keeps the account. */
  owners: Record<string, string[]>;
}

export class GungameServer implements GameServer {
  #ctx: GameServerContext;
  #debug: boolean;
  #backend: GungameBackend;
  #owners = new Map<number, Set<string>>();
  #conns = new Map<string, MessageSocket<string>>();
  #timer: ReturnType<typeof setInterval>;
  #exportTimer: ReturnType<typeof setTimeout> | null = null;

  constructor(ctx: GameServerContext, options: GungameOptions = {}) {
    this.#ctx = ctx;
    this.#debug = options.debug ?? false;
    this.#backend = new GungameBackend(options.now);
    this.#timer = setInterval(() => {
      const expired = this.#backend.expireRooms();
      if (this.#backend.sampleHistory() || expired) ctx.publishState();
    }, 10_000);
  }

  get backend(): GungameBackend {
    return this.#backend;
  }

  onConnection(socket: Socket, playerId: string): void {
    this.#bind(socket, playerId);
  }

  onResume(socket: Socket, playerId: string): void {
    this.#bind(socket, playerId);
  }

  onPlayerLeave(playerId: string): void {
    this.#conns.delete(playerId);
    if (this.#backend.removeRoomsOf(playerId)) this.#ctx.publishState();
  }

  saveState(): SavedState {
    return {
      backend: this.#backend.save(),
      owners: Object.fromEntries([...this.#owners].map(([id, peers]) => [String(id), [...peers]])),
    };
  }

  loadState(value: unknown): void {
    const state = value as SavedState | null;
    this.#backend.load(state?.backend);
    // A departed host's leave event fired before we took over - drop its rooms.
    this.#backend.retainRoomsOf(new Set([this.#ctx.selfId, ...this.#ctx.session.peers]));
    this.#owners = new Map(Object.entries(state?.owners ?? {}).map(([id, peers]) => [Number(id), new Set(peers)]));
  }

  dispose(): void {
    clearInterval(this.#timer);
    if (this.#exportTimer) clearTimeout(this.#exportTimer);
  }

  #bind(socket: Socket, playerId: string): void {
    const conn = framed(socket, nullTerminated(), text());
    this.#conns.set(playerId, conn);
    conn.on("message", (raw) => {
      let message: ClientMessage;
      try {
        message = JSON.parse(raw) as ClientMessage;
      } catch {
        return;
      }
      this.#handle(playerId, conn, message);
    });
    conn.on("close", () => {
      if (this.#conns.get(playerId) === conn) this.#conns.delete(playerId);
    });
  }

  #handle(playerId: string, conn: MessageSocket<string>, message: ClientMessage): void {
    if (message.t === "hello") {
      const vault = message.vault ?? {};
      if (this.#backend.importVault(vault)) this.#log("imported vault of", playerId);
      // The browser keeps these accounts - as long as they are the ones we know.
      for (const raw of Array.isArray(vault.accounts) ? vault.accounts : []) {
        const account = this.#backend.account(raw?.name);
        if (account && account.id === raw.id && account.pwhash === raw.pwhash) this.#own(account.id, playerId);
      }
      this.#changed(true);
      return;
    }
    if (message.t !== "php" || typeof message.script !== "string") return;
    let body: string;
    let changed = false;
    let vault = false;
    try {
      const result = this.#backend.handle(message.script, message.params ?? {}, playerId);
      body = result.body;
      changed = result.changed ?? false;
      vault = result.vault ?? false;
      if (result.owns !== undefined) {
        this.#own(result.owns, playerId);
        vault = true;
      }
    } catch (error) {
      console.error("[gungame] backend error:", error);
      body = "code=error";
    }
    this.#log(playerId, message.script, message.params?.task ?? message.params?.taskstring ?? "", "->", body.slice(0, 160));
    conn.send(JSON.stringify({ t: "php", id: message.id, body }));
    if (changed || vault) this.#changed(vault);
  }

  #own(accountId: number, playerId: string): void {
    let owners = this.#owners.get(accountId);
    if (!owners) this.#owners.set(accountId, (owners = new Set()));
    owners.add(playerId);
  }

  /** Replicate state now; if persistent records changed, push vaults to their owners shortly after. */
  #changed(vault: boolean): void {
    this.#ctx.publishState();
    if (!vault) return;
    if (this.#exportTimer) clearTimeout(this.#exportTimer);
    this.#exportTimer = setTimeout(() => {
      this.#exportTimer = null;
      for (const [playerId, conn] of this.#conns) {
        const ids = new Set([...this.#owners].filter(([, peers]) => peers.has(playerId)).map(([id]) => id));
        if (ids.size > 0) conn.send(JSON.stringify({ t: "vault", vault: this.#backend.vaultOf(ids) }));
      }
    }, 200);
  }

  #log(...values: unknown[]): void {
    if (this.#debug) console.log("[gungame]", ...values);
  }
}

export function gungame(options: GungameOptions = {}): GameDefinition {
  return defineGame({
    id: "gungame",
    endpoints: [options.backendEndpoint ?? BACKEND_ENDPOINT],
    statefulMigration: true,
    createServer: (ctx) => new GungameServer(ctx, options),
  });
}
