import { md5 } from "../tiny-tanks/md5.ts";

/**
 * Emulation of the www.multiplayer.gg/gungame/scripts/* backend.
 *
 * Everything here is derived from the decompiled client (FFDec export of
 * Project_GunGame.swf, file:line references are into that export; the full
 * write-up is reference/gungame/http-protocol.md). The PHP itself is lost,
 * so where the client doesn't pin a rule down the choice is marked
 * "emulator choice".
 *
 * Responses are URL-encoded `key=value` pairs. getrooms.php and the account
 * login are signed: `&entirehash=md5(<everything before it> + SK)` as the
 * last pair (checkServerReponseHash, §_-hn§/§_-Mf§.as:180-194,
 * §_-hn§/§_-ZD§.as:515-529).
 *
 * Passwords never reach this class in clear text: the requesting page
 * replaces `password`/`userpassword` with passwordHash() before sending
 * (main.ts), so the browser hosting the backend only sees hashes.
 */

/**
 * Response signing key. ChazTools.SK is declared as "2s5v8igq"
 * (ChazTools.as:16), but events/§_-LA§.§_-WP§ (BeamEvent) overwrites it
 * through reflection with Base64 "NDIwMjAxNms=" = "4202016k"
 * (events/§_-LA§.as:49-54). That runs in the room browser's constructor
 * (§_-hn§/§_-Mf§.as:95), created at startup (§_-eG§.as:226) - before any
 * signed request is made.
 */
export const SK = "4202016k";
/** §_-eG§.§_-Lw§ (§_-eG§.as:78), sent as `version`/`versionstring`. */
export const GAME_VERSION = "149";
/** NetworkEngine.basePasswordString (§_-hn§/NetworkEngine.as:28). */
export const BASE_PASSWORD = "77564898";
/** "Creating a clan costs 1000" (DefineText 2101 in the SWF). */
export const CLAN_COST = 1000;
/** "This clan is full! ... 50 members." (§_-7V§/§_-UT§.as:415). */
export const MAX_CLAN_MEMBERS = 50;
/** §_-ZD§.§_-M5§: daily XP allowance on top of yesterday's total. */
const DAILY_XP = 1500;
/** §_-ZD§.§_-mt§: energy income cap. */
const ENERGY_CAP = 500;
/** Hosts heartbeat every 25 s (continueRoomDatabase, NetworkEngine.as:376-379); allow three misses. */
const ROOM_TTL_MS = 80_000;
/** The player-count graph draws 96 samples; the changelog says 48 hours (§_-8J§.as:230). */
const HISTORY_SAMPLE_MS = 30 * 60_000;
const HISTORY_SAMPLES = 96;
const MAX_CLAN_MESSAGES = 100;

export interface Account {
  id: number;
  name: string;
  /** passwordHash() of the password; the plain password never gets here. */
  pwhash: string;
  xp: number;
  level: number;
  prestige: number;
  primarycurrency: number;
  secondarycurrency: number;
  currentsetup: string;
  tempitems: string;
  minsplayed: number;
  totalxp: number;
  /** UTC day (YYYY-MM-DD) the daily XP window started, and totalxp at that moment. */
  day: string;
  dayStartXp: number;
  /** Best survival score of an ISO week (account6 task 3 `survivalscore`). */
  survivalWeek: string;
  survivalScore: number;
  energybank: number;
  energyCollectedAt: number;
  clanRatio: number;
  created: number;
  /** Bumped on every change; the higher copy wins when vaults are merged. */
  updated: number;
}

export interface Room {
  id: number;
  /** The host's RTMFP nearID - clients play its "media" stream to join. */
  address: string;
  /** Session peer whose page registered the room. */
  owner: string;
  roomname: string;
  /** MD5(password + "blah") or "" (NetworkEngine.as:390-397). */
  password: string;
  maxplayers: string;
  players: number;
  version: string;
  latitude: string;
  longitude: string;
  country: string;
  pvp: string;
  edit: string;
  gamemode: string;
  ping: number;
  hidden: boolean;
  seen: number;
}

export interface LevelMap {
  id: number;
  /** Stored exactly as sent: the client escape()s name/description itself (§_-9i§.as:283,287). */
  name: string;
  description: string;
  /** Hex of zlib-compressed AMF3 LevelDataRaw - opaque here. */
  data: string;
  thumb: string;
  authorIds: number[];
  publicmap: string;
  opensource: string;
  favourites: number[];
  created: number;
  modified: number;
}

export interface ClanMember {
  userId: number;
  /** 0 member, 1 high command, 2 founder (§_-7V§/§_-Ih§.as:126-136). */
  rank: number;
  contributed: number;
}

export interface ClanMessage {
  id: number;
  authorId: number;
  text: string;
  replyTo: number;
  at: number;
}

export interface Clan {
  id: number;
  name: string;
  tag: string;
  bio: string;
  status: string;
  emblem: string;
  level: number;
  xp: number;
  members: ClanMember[];
  invites: number[];
  applications: Array<{ userId: number; message: string }>;
  messages: ClanMessage[];
  nextMessageId: number;
  created: number;
  updated: number;
}

export interface BackendState {
  accounts: Account[];
  rooms: Room[];
  maps: LevelMap[];
  clans: Clan[];
  history: number[];
  historyAt: number;
  nextRoomId: number;
}

export interface Vault {
  accounts: Account[];
  maps: LevelMap[];
  clans: Clan[];
}

export type Params = Record<string, string>;

export interface BackendResult {
  body: string;
  /** Server state changed (replicate it). */
  changed?: boolean;
  /** Persistent records changed (owners should re-export their vault). */
  vault?: boolean;
  /** Account the requester proved to own (logged in / registered). */
  owns?: number;
}

/** What the page sends instead of a clear-text password. */
export function passwordHash(password: string): string {
  return md5(`flashback-gungame:${password}`);
}

/**
 * Strict URL encoding: only [A-Za-z0-9-_.~] stay literal, spaces are %20.
 * URLVariables decodes this reliably (no reliance on "+" for spaces).
 */
export function encodeValue(value: string | number): string {
  return encodeURIComponent(String(value)).replace(/[!'()*]/g, (c) => `%${c.charCodeAt(0).toString(16).toUpperCase()}`);
}

export function encodeVars(pairs: Array<[string, string | number]>): string {
  return pairs.map(([key, value]) => `${key}=${encodeValue(value)}`).join("&");
}

/** pairs + `&entirehash=md5(pairs + SK)`, the shape checkServerReponseHash verifies. */
export function signed(pairs: Array<[string, string | number]>): string {
  const body = encodeVars(pairs);
  return `${body}&entirehash=${md5(body + SK)}`;
}

const int = (value: string | undefined): number => {
  const parsed = Math.floor(Number(value));
  return Number.isFinite(parsed) ? parsed : 0;
};

const num = (value: string | undefined): number => {
  const parsed = Number(value);
  return Number.isFinite(parsed) ? parsed : 0;
};

const randomId = (): number => 1 + Math.floor(Math.random() * 0x3fffffff);

const utcDay = (time: number): string => new Date(time).toISOString().slice(0, 10);

/** ISO week key like "2026-W48" - the survival board is weekly. */
export function isoWeek(time: number): string {
  const date = new Date(time);
  const day = (date.getUTCDay() + 6) % 7;
  date.setUTCDate(date.getUTCDate() - day + 3);
  const firstThursday = new Date(Date.UTC(date.getUTCFullYear(), 0, 4));
  const week = 1 + Math.round(((date.getTime() - firstThursday.getTime()) / 86_400_000 - 3 + ((firstThursday.getUTCDay() + 6) % 7)) / 7);
  return `${date.getUTCFullYear()}-W${String(week).padStart(2, "0")}`;
}

/** "YYYY-MM-DD HH:MM:SS" - the clan wall parser wants exactly 10 or 19 chars (§_-Zb§/§_-Rv§.as:56-69). */
const dateTime = (time: number): string => new Date(time).toISOString().slice(0, 19).replace("T", " ");

export function newAccount(id: number, name: string, pwhash: string, now: number): Account {
  return {
    id,
    name,
    pwhash,
    xp: 0,
    level: 1,
    prestige: 0,
    primarycurrency: 0,
    secondarycurrency: 0,
    currentsetup: "0,0,0,0,0,0,0,0,0,0,0,0,0,0",
    tempitems: "",
    minsplayed: 0,
    totalxp: 0,
    day: utcDay(now),
    dayStartXp: 0,
    survivalWeek: "",
    survivalScore: 0,
    energybank: 0,
    energyCollectedAt: now,
    clanRatio: 0,
    created: now,
    updated: 1,
  };
}

export class GungameBackend {
  accounts = new Map<string, Account>();
  rooms = new Map<string, Room>();
  maps = new Map<number, LevelMap>();
  clans = new Map<number, Clan>();
  history: number[] = [];
  historyAt = 0;
  nextRoomId = 1;

  constructor(private readonly now: () => number = Date.now) {}

  // -- state ------------------------------------------------------------------

  save(): BackendState {
    return {
      accounts: [...this.accounts.values()],
      rooms: [...this.rooms.values()],
      maps: [...this.maps.values()],
      clans: [...this.clans.values()],
      history: this.history,
      historyAt: this.historyAt,
      nextRoomId: this.nextRoomId,
    };
  }

  load(state: BackendState | null | undefined): void {
    this.accounts = new Map((state?.accounts ?? []).map((account) => [account.name.toLowerCase(), account]));
    // Rooms survive a migration, but their heartbeat clock restarts on the new host.
    this.rooms = new Map((state?.rooms ?? []).map((room) => [room.address, { ...room, seen: this.now() }]));
    this.maps = new Map((state?.maps ?? []).map((map) => [map.id, map]));
    this.clans = new Map((state?.clans ?? []).map((clan) => [clan.id, clan]));
    this.history = state?.history ?? [];
    this.historyAt = state?.historyAt ?? 0;
    this.nextRoomId = state?.nextRoomId ?? 1;
  }

  account(name: string | undefined): Account | undefined {
    return name ? this.accounts.get(name.trim().toLowerCase()) : undefined;
  }

  accountById(id: number): Account | undefined {
    for (const account of this.accounts.values()) if (account.id === id) return account;
    return undefined;
  }

  clanOf(userId: number): Clan | undefined {
    for (const clan of this.clans.values()) if (clan.members.some((member) => member.userId === userId)) return clan;
    return undefined;
  }

  /** Records whose owners hold the given accounts: their accounts, their levels, their clans. */
  vaultOf(accountIds: ReadonlySet<number>): Vault {
    return {
      accounts: [...this.accounts.values()].filter((account) => accountIds.has(account.id)),
      maps: [...this.maps.values()].filter((map) => map.authorIds.some((id) => accountIds.has(id))),
      clans: [...this.clans.values()].filter((clan) => clan.members.some((member) => accountIds.has(member.userId))),
    };
  }

  /**
   * Merge a browser vault. The newer copy of a record wins; an account with
   * another password, or a record clashing with a different one, is ignored.
   */
  importVault(vault: Partial<Vault> | null | undefined): boolean {
    let changed = false;
    for (const value of Array.isArray(vault?.accounts) ? vault.accounts : []) {
      const account = sanitizeAccount(value);
      if (!account) continue;
      const current = this.account(account.name);
      if (current && (current.pwhash !== account.pwhash || current.id !== account.id || current.updated >= account.updated)) continue;
      if (!current && this.accountById(account.id)) continue;
      this.accounts.set(account.name.toLowerCase(), account);
      changed = true;
    }
    for (const value of Array.isArray(vault?.maps) ? vault.maps : []) {
      const map = sanitizeMap(value);
      const current = map && this.maps.get(map.id);
      if (!map || (current && current.modified >= map.modified)) continue;
      this.maps.set(map.id, map);
      changed = true;
    }
    for (const value of Array.isArray(vault?.clans) ? vault.clans : []) {
      const clan = sanitizeClan(value);
      if (!clan) continue;
      const current = this.clans.get(clan.id);
      if (current && current.updated >= clan.updated) continue;
      const clash = [...this.clans.values()].some(
        (other) => other.id !== clan.id && (sameText(other.name, clan.name) || sameText(other.tag, clan.tag)),
      );
      if (clash) continue;
      // A member can only be in one clan; the other copy keeps them.
      clan.members = clan.members.filter((member) => {
        const other = this.clanOf(member.userId);
        return !other || other.id === clan.id;
      });
      if (clan.members.length === 0) continue;
      this.clans.set(clan.id, clan);
      changed = true;
    }
    return changed;
  }

  /** Drop rooms whose host stopped heartbeating. Returns true if anything was removed. */
  expireRooms(): boolean {
    let removed = false;
    for (const [address, room] of this.rooms) {
      if (this.now() - room.seen > ROOM_TTL_MS) {
        this.rooms.delete(address);
        removed = true;
      }
    }
    return removed;
  }

  /** Keep only rooms whose page is still in the session. */
  retainRoomsOf(owners: ReadonlySet<string>): boolean {
    let removed = false;
    for (const [address, room] of this.rooms) {
      if (!owners.has(room.owner)) {
        this.rooms.delete(address);
        removed = true;
      }
    }
    return removed;
  }

  /** Drop all rooms registered by a page that left the session. */
  removeRoomsOf(owner: string): boolean {
    let removed = false;
    for (const [address, room] of this.rooms) {
      if (room.owner === owner) {
        this.rooms.delete(address);
        removed = true;
      }
    }
    return removed;
  }

  /** Record the online-player total every 30 minutes for getplayercounthistory.php. */
  sampleHistory(): boolean {
    if (this.now() - this.historyAt < HISTORY_SAMPLE_MS) return false;
    this.historyAt = this.now();
    const players = [...this.rooms.values()].reduce((sum, room) => sum + room.players, 0);
    this.history = [players, ...this.history].slice(0, HISTORY_SAMPLES);
    return true;
  }

  // -- dispatch ---------------------------------------------------------------

  /** Handle one scripts/<script> request. `owner` is the requesting page (session peer id). */
  handle(script: string, params: Params, owner: string): BackendResult {
    switch (script) {
      case "updateroominfo.php":
        return this.#updateRoom(params, owner);
      case "getrooms.php":
        return { body: this.#roomList(params) };
      case "account6.php":
        return this.#account(params);
      case "maps3.php":
        return this.#maps(params);
      case "clans.php":
        return this.#clans(params);
      case "getplayercounthistory.php":
        return { body: this.#playerHistory() };
      case "weeksurvivalscores.txt":
        return { body: this.#survivalScores() };
      case "sessionlog.php":
        // Dead code in this build (§_-ZD§.§_-jo§/§_-Mt§ have no callers).
        return { body: "sessionid=1" };
      default:
        return { body: "result=ok" };
    }
  }

  // -- updateroominfo.php (NetworkEngine.as) ------------------------------------

  #updateRoom(params: Params, owner: string): BackendResult {
    const address = params.addressstring ?? "";
    if (!address) return { body: "result=ok" };
    const room = this.rooms.get(address);
    // Every task is idempotent per address: Ruffle delivers the client's
    // double load (new URLLoader(request) + load(request)) twice.
    switch (int(params.taskstring)) {
      case 0: {
        // §_-Wc§ (NetworkEngine.as:356-415), on RTMFP connect of a host.
        this.rooms.set(address, {
          id: room?.id ?? this.nextRoomId++,
          address,
          owner,
          roomname: params.roomnamestring || "A game!",
          password: params.passwordstring ?? "",
          maxplayers: params.maxplayersstring ?? "0",
          players: room?.players ?? 1,
          version: params.versionstring ?? "",
          latitude: params.latitude ?? "0",
          longitude: params.longitude ?? "0",
          country: params.country ?? "",
          pvp: params.pvpon ?? "1",
          edit: params.editon ?? "1",
          gamemode: params.gamemode ?? "Sandbox",
          ping: room?.ping ?? 0,
          hidden: false,
          seen: this.now(),
        });
        return { body: "result=ok", changed: true };
      }
      case 1:
        // Heartbeat with the median ping (continueRoomDatabase). Unknown
        // addresses (deleted rooms, the tutorial) are ignored.
        if (!room) return { body: "result=ok" };
        room.ping = int(params.ping);
        room.seen = this.now();
        return { body: "result=ok", changed: true };
      case 2:
        // §_-3f§ from §_-S2§.destroy (also for the never-registered tutorial).
        return { body: "result=ok", changed: this.rooms.delete(address) };
      case 3:
        if (!room) return { body: "result=ok" };
        room.players = Math.max(0, int(params.howmanyplayers));
        room.seen = this.now();
        return { body: "result=ok", changed: true };
      case 4:
        // §_-VX§ has no caller in this build; implemented for completeness.
        if (!room) return { body: "result=ok" };
        room.hidden = params.hiddenstring === "true";
        if (params.passwordstring !== undefined) room.password = params.passwordstring;
        if (params.maxplayersstring !== undefined) room.maxplayers = params.maxplayersstring;
        return { body: "result=ok", changed: true };
      case 5:
        // §_-7e§: pvp/edit toggles and game mode (§_-S2§.as:823,829,1431).
        if (!room) return { body: "result=ok" };
        room.pvp = params.pvpon ?? room.pvp;
        room.edit = params.editon ?? room.edit;
        room.gamemode = params.gamemode ?? room.gamemode;
        return { body: "result=ok", changed: true };
      default:
        return { body: "result=ok" };
    }
  }

  // -- getrooms.php (§_-hn§/§_-Mf§.as gotRoomList) -------------------------------

  #roomList(params: Params): string {
    this.expireRooms();
    // The client never filters by version itself; the request carries it.
    const rooms = [...this.rooms.values()].filter((room) => !room.hidden && (!params.version || room.version === params.version));
    const pairs: Array<[string, string | number]> = [["cant", rooms.length]];
    rooms.forEach((room, i) => {
      pairs.push(
        [`id${i}`, room.id],
        [`roomname${i}`, room.roomname],
        [`players${i}`, room.players],
        [`maxplayers${i}`, room.maxplayers],
        [`address${i}`, room.address],
        [`password${i}`, room.password],
        [`version${i}`, room.version],
        [`playerid${i}`, 0],
        [`pvp${i}`, room.pvp],
        [`gamemode${i}`, room.gamemode],
        [`edit${i}`, room.edit],
        [`ping${i}`, room.ping],
        [`latitude${i}`, room.latitude],
        [`longitude${i}`, room.longitude],
        [`country${i}`, room.country],
      );
    });
    return signed(pairs);
  }

  // -- account6.php (§_-hn§/§_-ZD§.as) ---------------------------------------------

  #account(params: Params): BackendResult {
    switch (int(params.task)) {
      case 1:
        return this.#login(params);
      case 2:
        return this.#register(params);
      case 3:
        return this.#saveStats(params);
      case 4:
        return this.#collectEnergy(params);
      default:
        return { body: "code=data_incomplete" };
    }
  }

  /** Task 1 (login, §_-ZD§.as:143-233). Every answer is signed, failures too. */
  #login(params: Params): BackendResult {
    const name = params.usernameoremail?.trim();
    if (!name || !params.password) return { body: signed([["code", "data_incomplete"]]) };
    // Only user names: e-mail addresses are not kept (emulator choice).
    const account = this.account(name);
    if (!account) return { body: signed([["code", "username_not_found"]]) };
    if (account.pwhash !== params.password) return { body: signed([["code", "password_incorrect"]]) };
    this.#rollDay(account);
    const clan = this.clanOf(account.id);
    const member = clan?.members.find((entry) => entry.userId === account.id);
    const items = account.tempitems.split("%").filter(Boolean);
    const body = signed([
      ["code", "login_success"],
      ["id", account.id],
      ["username", account.name],
      ["xp", account.xp],
      ["level", account.level],
      ["prestige", account.prestige],
      ["primarycurrency", account.primarycurrency],
      ["secondarycurrency", account.secondarycurrency],
      ["currentsetup", account.currentsetup],
      ["minsplayed", account.minsplayed],
      ["energybank", account.energybank],
      ["energyincome", this.#energyIncome(account)],
      ["clanid", clan?.id ?? 0],
      ["clanname", clan?.name ?? ""],
      ["clantag", clan?.tag ?? ""],
      // Required even without a clan: "" decodes to an empty EmblemData (ChazTools.as:384-401).
      ["clanemblem", clan?.emblem ?? ""],
      ["clancontribution", member?.contributed ?? 0],
      ["sessionid", 1],
      ["secondstoreset", this.#secondsToReset()],
      ["totalxp", account.totalxp],
      ["todaysmaxxp", account.dayStartXp + DAILY_XP],
      ["clanratio", clan ? account.clanRatio : 0],
      ["tc", items.length],
      ...items.map((item, i): [string, string] => [`ti${i}`, item]),
    ]);
    return { body, changed: true, owns: account.id };
  }

  /** Task 2 (register, §_-ZD§.as:235-320): the guest's progress carries over. */
  #register(params: Params): BackendResult {
    const name = (params.username ?? "").trim();
    if (!name || !params.password) return { body: "code=data_incomplete" };
    // The client has no rule of its own; reject what would break the UI or
    // impersonate the game's markers (" (guest)", "serverhost").
    if (!/^[A-Za-z0-9_\-. ]{2,20}$/.test(name) || /\(guest\)|serverhost/i.test(name)) {
      return { body: "code=username_invalid" };
    }
    if (this.account(name)) return { body: "code=username_taken" };
    let id = randomId();
    while (this.accountById(id)) id = randomId();
    const account = newAccount(id, name, params.password, this.now());
    this.#applyStats(account, params);
    account.dayStartXp = account.totalxp;
    this.accounts.set(name.toLowerCase(), account);
    return {
      body: encodeVars([
        ["code", "register_success"],
        ["userid", account.id],
        ["username", account.name],
        ["secondstoreset", this.#secondsToReset()],
      ]),
      changed: true,
      vault: true,
      owns: account.id,
    };
  }

  /** Task 3 (save, §_-ZD§.as:82-141): absolute stats plus an `xpforclan` delta. Response unread. */
  #saveStats(params: Params): BackendResult {
    const account = this.accountById(int(params.userid));
    if (!account) return { body: "code=username_not_found" };
    if (account.pwhash !== params.password) return { body: "code=password_incorrect" };
    this.#applyStats(account, params);
    if (params.secondarycurrency !== undefined) account.secondarycurrency = num(params.secondarycurrency);
    const clanXp = Math.max(0, int(params.xpforclan));
    const clan = this.clanOf(account.id);
    if (clan && clanXp > 0) {
      clan.members.find((member) => member.userId === account.id)!.contributed += clanXp;
      clan.xp += clanXp;
      // Emulator choice (protocol A2): the bar shows xp/((level+1)*15)^2
      // (§_-7V§/§_-Ih§.as:96-99), read as XP within the current level.
      while (clan.xp >= ((clan.level + 1) * 15) ** 2) {
        clan.xp -= ((clan.level + 1) * 15) ** 2;
        clan.level++;
      }
      clan.updated++;
    }
    account.updated++;
    return { body: "code=success", changed: true, vault: true };
  }

  /** Task 4 (§_-ZD§.as:358-397): bank the income. Accrual mirrors the client (+1/min, cap 500) - protocol A7. */
  #collectEnergy(params: Params): BackendResult {
    const account = this.accountById(int(params.userid));
    if (!account || account.pwhash !== params.password) return { body: "code=failed" };
    account.energybank += this.#energyIncome(account);
    account.energyCollectedAt = this.now();
    account.updated++;
    return { body: "code=success", changed: true, vault: true };
  }

  #applyStats(account: Account, params: Params): void {
    const fields = account as unknown as Record<string, number>;
    const setNumber = (key: keyof Account, param: string) => {
      if (params[param] !== undefined) fields[key] = num(params[param]);
    };
    setNumber("xp", "xp");
    setNumber("level", "level");
    setNumber("prestige", "prestige");
    setNumber("primarycurrency", "primarycurrency");
    setNumber("minsplayed", "minsplayed");
    setNumber("totalxp", "totalxp");
    if (params.currentsetup) account.currentsetup = params.currentsetup;
    if (params.tempitems !== undefined) account.tempitems = params.tempitems;
    const week = isoWeek(this.now());
    const score = int(params.survivalscore);
    if (account.survivalWeek !== week) {
      account.survivalWeek = week;
      account.survivalScore = 0;
    }
    account.survivalScore = Math.max(account.survivalScore, score);
  }

  /** Daily XP window: todaysmaxxp = totalxp at the start of the UTC day + 1500 (§_-ZD§.as:455-463). */
  #rollDay(account: Account): void {
    const today = utcDay(this.now());
    if (account.day === today) return;
    account.day = today;
    account.dayStartXp = account.totalxp;
    account.updated++;
  }

  #secondsToReset(): number {
    const now = this.now();
    const midnight = Date.UTC(new Date(now).getUTCFullYear(), new Date(now).getUTCMonth(), new Date(now).getUTCDate() + 1);
    return Math.ceil((midnight - now) / 1000);
  }

  #energyIncome(account: Account): number {
    return Math.min(ENERGY_CAP, Math.floor((this.now() - account.energyCollectedAt) / 60_000));
  }

  // -- getplayercounthistory.php / weeksurvivalscores.txt ----------------------------

  #playerHistory(): string {
    this.sampleHistory();
    const pairs: Array<[string, string | number]> = [["cant", this.history.length]];
    this.history.forEach((players, i) => pairs.push([`players${i}`, players]));
    return encodeVars(pairs);
  }

  /**
   * This week's best survival scores. The client shows entries 1..cant-1
   * (ui/SurvivalScoreBox.as:88-106), so `cant` is count + 1, at most 13.
   * Empty when nobody scored this week (the page then serves the archived board).
   */
  #survivalScores(): string {
    const week = isoWeek(this.now());
    const best = [...this.accounts.values()]
      .filter((account) => account.survivalWeek === week && account.survivalScore > 0)
      .sort((a, b) => b.survivalScore - a.survivalScore)
      .slice(0, 12);
    if (best.length === 0) return "";
    const pairs: Array<[string, string | number]> = [];
    best.forEach((account, i) => pairs.push([`username${i + 1}`, account.name], [`score${i + 1}`, account.survivalScore]));
    pairs.push(["cant", best.length + 1]);
    return encodeVars(pairs);
  }

  // -- maps3.php (§_-9i§, §_-Hf§, §_-J0§) ----------------------------------------------

  #maps(params: Params): BackendResult {
    const user = this.accountById(int(params.userid));
    const authed = user !== undefined && user.pwhash === params.password;
    switch (int(params.task)) {
      case 1: {
        // Upload (§_-9i§.§_-Xz§, §_-9i§.as:202-299).
        if (!authed) return { body: "code=login_failed" };
        const now = this.now();
        const existing = params.mapid ? this.maps.get(int(params.mapid)) : undefined;
        const authorIds = (params.authoridlist ?? "").split("%").map(int).filter((id) => id > 0);
        if (!authorIds.includes(user.id)) authorIds.push(user.id);
        if (existing && existing.authorIds.includes(user.id)) {
          Object.assign(existing, {
            name: params.mapname ?? existing.name,
            description: params.description ?? existing.description,
            data: params.mapdata ?? existing.data,
            thumb: params.thumbdata ?? existing.thumb,
            authorIds,
            publicmap: params.publicmap ?? existing.publicmap,
            opensource: params.opensource ?? existing.opensource,
            modified: now,
          });
          return { body: "code=updatemap_success", changed: true, vault: true };
        }
        let id = randomId();
        while (this.maps.has(id)) id = randomId();
        this.maps.set(id, {
          id,
          name: params.mapname ?? "",
          description: params.description ?? "",
          data: params.mapdata ?? "",
          thumb: params.thumbdata ?? "",
          authorIds,
          publicmap: params.publicmap ?? "1",
          opensource: params.opensource ?? "0",
          favourites: [],
          created: now,
          modified: now,
        });
        return { body: encodeVars([["code", "newmap_success"], ["mapid", id]]), changed: true, vault: true };
      }
      case 2:
        return { body: this.#mapList(params) };
      case 3: {
        // Download (§_-Hf§.gotMap, §_-Hf§.as:417-444): every field is required.
        const map = this.maps.get(int(params.mapid));
        if (!map) return { body: "code=not_found" };
        return {
          body: encodeVars([
            ["data", map.data],
            ["mapid", map.id],
            ["mapname", map.name],
            ["description", map.description],
            ["authors", map.authorIds.map((id) => this.accountById(id)?.name ?? "?").join("%")],
            ["authorids", map.authorIds.join("%")],
            ["publicmap", map.publicmap],
          ]),
        };
      }
      case 4:
      case 5: {
        // /favourite and /unfavourite chat commands (§_-J0§.as:128-165, 252-296).
        const map = this.maps.get(int(params.mapid));
        if (!authed || !map) return { body: "code=failed" };
        map.favourites = map.favourites.filter((id) => id !== user.id);
        if (int(params.task) === 4) map.favourites.push(user.id);
        map.modified = Math.max(map.modified + 1, this.now());
        return { body: "code=success", changed: true, vault: true };
      }
      default:
        return { body: "code=failed" };
    }
  }

  /** Task 2 (§_-Hf§.§_-hD§ + gotList, §_-Hf§.as:318-393). */
  #mapList(params: Params): string {
    const userId = int(params.userid);
    const now = this.now();
    let maps = [...this.maps.values()];
    switch (params.searchtype) {
      case "author": // "My Levels"
        maps = maps.filter((map) => map.authorIds.includes(userId));
        break;
      case "favourites":
        maps = maps.filter((map) => map.favourites.includes(userId));
        break;
      default:
        // "featured" was curated by hand on the real site (protocol A6);
        // here it lists every public level, like "all".
        maps = maps.filter((map) => map.publicmap !== "0");
    }
    const search = (params.searchstring ?? "").trim().toLowerCase();
    if (search) {
      maps = maps.filter((map) =>
        params.searchfield === "author"
          ? map.authorIds.some((id) => (this.accountById(id)?.name ?? "").toLowerCase().includes(search))
          : safeUnescape(map.name).toLowerCase().includes(search),
      );
    }
    const sort = int(params.sorton);
    if (sort === 0) maps.sort((a, b) => b.created - a.created);
    else {
      // Emulator choice (protocol A6): "top week/month/all" by favourites.
      const window = sort === 1 ? 7 : sort === 2 ? 31 : Infinity;
      maps = maps.filter((map) => (now - map.created) / 86_400_000 <= window);
      maps.sort((a, b) => b.favourites.length - a.favourites.length || b.created - a.created);
    }
    const from = Math.max(0, int(params.startingfrom));
    const count = Math.min(50, Math.max(1, int(params.noresults) || 20));
    const page = maps.slice(from, from + count);
    const pairs: Array<[string, string | number]> = [["cant", page.length]];
    page.forEach((map, i) => {
      pairs.push(
        [`mapid${i}`, map.id],
        [`mapname${i}`, map.name],
        [`opensource${i}`, map.opensource],
        [`created${i}`, utcDay(map.created)],
        [`modified${i}`, utcDay(map.modified)],
        [`description${i}`, map.description],
        [`faves${i}`, map.favourites.length],
        [`authors${i}`, map.authorIds.map((id) => this.accountById(id)?.name ?? "?").join(", ")],
        // Must be present, "" is fine (§_-Hf§.as:289, §_-A6§.§_-Ku§).
        [`thumbdata${i}`, map.thumb],
      );
    });
    return encodeVars(pairs);
  }

  // -- clans.php (§_-7V§/*) ------------------------------------------------------------

  #clans(params: Params): BackendResult {
    const task = int(params.task);
    const user = this.accountById(int(params.userid));
    // Clan panels throw on anything but "success" and stay put (protocol R5).
    if (!user || user.pwhash !== params.userpassword) return { body: "code=login_failed" };
    const own = this.clanOf(user.id);
    const ownRank = own?.members.find((member) => member.userId === user.id)?.rank ?? -1;
    const target = this.clans.get(int(params.clanid));
    const rankIn = (clan: Clan | undefined) => (clan && clan === own ? ownRank : -1);
    const done = (clan?: Clan): BackendResult => {
      if (clan) clan.updated++;
      return { body: "code=success", changed: true, vault: true };
    };
    switch (task) {
      case 1: {
        // Create (§_-7V§/§_-Co§.as:103-164).
        const name = (params.clanname ?? "").trim();
        const tag = (params.clantag ?? "").trim();
        if (own) return { body: "code=already_in_a_clan" };
        if (!name || !tag) return { body: "code=data_incomplete" };
        const clans = [...this.clans.values()];
        if (clans.some((clan) => sameText(clan.name, name))) return { body: "code=name_taken" };
        if (clans.some((clan) => sameText(clan.tag, tag))) return { body: "code=tag_taken" };
        if (user.secondarycurrency < CLAN_COST) return { body: "code=insufficient_funds" };
        user.secondarycurrency -= CLAN_COST;
        user.clanRatio = 0;
        user.updated++;
        let id = randomId();
        while (this.clans.has(id)) id = randomId();
        const now = this.now();
        this.clans.set(id, {
          id,
          name,
          tag,
          bio: "",
          status: "",
          emblem: params.clanemblemdata ?? "",
          level: 0,
          xp: 0,
          members: [{ userId: user.id, rank: 2, contributed: 0 }],
          invites: [],
          applications: [],
          messages: [],
          nextMessageId: 1,
          created: now,
          updated: 1,
        });
        for (const clan of this.clans.values()) clan.applications = clan.applications.filter((entry) => entry.userId !== user.id);
        return {
          body: encodeVars([["code", "success"], ["newsecondarybalance", user.secondarycurrency]]),
          changed: true,
          vault: true,
        };
      }
      case 2: {
        // Ask for an invite (§_-7V§/§_-i§.askForInvite).
        if (!target || own === target) return { body: "code=failed" };
        target.applications = target.applications.filter((entry) => entry.userId !== user.id);
        target.applications.push({ userId: user.id, message: (params.requestinvitemessage ?? "").slice(0, 500) });
        return done(target);
      }
      case 3: {
        // Invite by name (§_-7V§/§_-Jw§) - also "accept application" (§_-7V§/§_-IN§).
        if (!target || rankIn(target) < 1) return { body: "code=insufficient_privileges" };
        const invitee = this.account(params.invitename);
        if (!invitee) return { body: "code=user_not_found" };
        if (target.members.some((member) => member.userId === invitee.id)) return { body: "code=already_in_that_clan" };
        const applied = target.applications.some((entry) => entry.userId === invitee.id);
        // Emulator choice (protocol A1): an applicant who isn't in a clan
        // joins right away; anyone else gets an invite to accept (task 4).
        if (applied && !this.clanOf(invitee.id) && target.members.length < MAX_CLAN_MEMBERS) {
          this.#join(target, invitee);
        } else if (!target.invites.includes(invitee.id)) {
          target.invites.push(invitee.id);
        }
        target.applications = target.applications.filter((entry) => entry.userId !== invitee.id);
        return done(target);
      }
      case 4:
      case 15: {
        // Accept / decline an invite (§_-7V§/§_-UT§.§_-DI§).
        if (!target || !target.invites.includes(user.id)) return { body: "code=no_invite" };
        if (task === 15) {
          target.invites = target.invites.filter((id) => id !== user.id);
          return done(target);
        }
        if (own) return { body: "code=already_in_clan" };
        if (target.members.length >= MAX_CLAN_MEMBERS) return { body: "code=clan_full" };
        this.#join(target, user);
        return done(target);
      }
      case 5: {
        // Leave (§_-7V§/§_-lv§) or kick (§_-7V§/§_-Ic§, newrank=0).
        const leaving = int(params.userleavingclanid);
        if (!target || rankIn(target) < 0) return { body: "code=insufficient_privileges" };
        if (leaving !== user.id) {
          const member = target.members.find((entry) => entry.userId === leaving);
          // Members can't kick; high command kicks members; founders kick members (§_-7V§/§_-Ic§.as:43-75).
          if (!member || member.rank !== 0 || ownRank < 1) return { body: "code=insufficient_privileges" };
        }
        this.#leave(target, leaving);
        return done(target);
      }
      case 6:
      case 7:
      case 8: {
        // Status / bio / emblem: high command and up (§_-7V§/§_-Ih§.as:106-125).
        if (!target || rankIn(target) < 1) return { body: "code=insufficient_privileges" };
        if (task === 6) target.status = (params.clanstatus ?? "").slice(0, 200);
        else if (task === 7) target.bio = (params.clanbio ?? "").slice(0, 2000);
        else target.emblem = params.clanemblemdata ?? "";
        return done(target);
      }
      case 9: {
        // Front page (§_-7V§/§_-i§.as:121-189).
        if (!target) return { body: "code=not_found" };
        const members = this.#members(target);
        return {
          body: encodeVars([
            ["code", "success"],
            ["clanname", target.name],
            ["tag", target.tag],
            ["level", target.level],
            ["membercount", members.length],
            ["emblemdata", target.emblem],
            ...members.flatMap(({ member, account }, i): Array<[string, string | number]> => [
              [`memberrank${i}`, member.rank],
              [`membername${i}`, account.name],
            ]),
            ["bio", target.bio],
          ]),
        };
      }
      case 11: {
        // Applications (§_-7V§/§_-ea§.as:92-176).
        if (!target || rankIn(target) < 1) return { body: "code=insufficient_privileges" };
        const entries = target.applications.flatMap((entry) => {
          const account = this.accountById(entry.userId);
          return account ? [{ entry, account }] : [];
        });
        return {
          body: encodeVars([
            ["code", "success"],
            ["cant", entries.length],
            ...entries.flatMap(({ entry, account }, i): Array<[string, string | number]> => [
              [`message${i}`, entry.message],
              [`userid${i}`, account.id],
              [`username${i}`, account.name],
              [`level${i}`, account.level],
            ]),
          ]),
        };
      }
      case 12: {
        // Promote / demote: founders only (§_-7V§/§_-Ic§.as:43-75).
        const member = target?.members.find((entry) => entry.userId === int(params.useridbeingmodified));
        if (!target || ownRank !== 2 || rankIn(target) !== 2 || !member || member.rank === 2) {
          return { body: "code=insufficient_privileges" };
        }
        member.rank = int(params.newrank) === 1 ? 1 : 0;
        return done(target);
      }
      case 14:
        return { body: this.#myClan(user, own, ownRank) };
      case 16: {
        // Decline an application (§_-7V§/§_-IN§.§_-hD§(false)).
        if (!target || rankIn(target) < 1) return { body: "code=insufficient_privileges" };
        target.applications = target.applications.filter((entry) => entry.userId !== int(params.useridofrequest));
        return done(target);
      }
      case 17: {
        // Member management (§_-7V§/§_-2I§.as:67-200).
        if (!target) return { body: "code=not_found" };
        const members = this.#members(target);
        return {
          body: encodeVars([
            ["code", "success"],
            ["membercount", members.length],
            ...members.flatMap(({ member, account }, i): Array<[string, string | number]> => [
              [`memberid${i}`, account.id],
              [`memberrank${i}`, member.rank],
              [`membername${i}`, account.name],
              [`memberratio${i}`, account.clanRatio],
              [`membercontributed${i}`, member.contributed],
            ]),
          ]),
        };
      }
      case 18:
        return { body: target && rankIn(target) >= 0 ? this.#wall(target) : "code=insufficient_privileges" };
      case 19: {
        // Post / reply on the wall (§_-7V§/§_-97§.as:294-335).
        if (!target || rankIn(target) < 0) return { body: "code=insufficient_privileges" };
        const text = (params.clanmessage ?? "").trim().slice(0, 1000);
        if (!text) return { body: "code=data_incomplete" };
        const replyTo = int(params.clanreplyid);
        target.messages.push({
          id: target.nextMessageId++,
          authorId: user.id,
          text,
          replyTo: target.messages.some((message) => message.id === replyTo) ? replyTo : 0,
          at: this.now(),
        });
        // Keep the newest; drop replies whose thread got trimmed.
        target.messages = target.messages.slice(-MAX_CLAN_MESSAGES);
        const ids = new Set(target.messages.map((message) => message.id));
        target.messages = target.messages.filter((message) => message.replyTo === 0 || ids.has(message.replyTo));
        return done(target);
      }
      case 20:
        return { body: encodeVars(this.#topClans(int(params.topclansstartingfrom), int(params.topclanscount) || 9)) };
      case 21: {
        // XP share (§_-7V§/§_-i1§.as:52-93).
        user.clanRatio = Math.min(1, Math.max(0, num(params.xpshareratio)));
        user.updated++;
        return done(own);
      }
      default:
        return { body: "code=failed" };
    }
  }

  #join(clan: Clan, account: Account): void {
    clan.members.push({ userId: account.id, rank: 0, contributed: 0 });
    clan.invites = clan.invites.filter((id) => id !== account.id);
    for (const other of this.clans.values()) {
      other.applications = other.applications.filter((entry) => entry.userId !== account.id);
    }
    account.clanRatio = 0;
    account.updated++;
  }

  #leave(clan: Clan, userId: number): void {
    const leaving = clan.members.find((member) => member.userId === userId);
    clan.members = clan.members.filter((member) => member.userId !== userId);
    const account = this.accountById(userId);
    if (account) {
      account.clanRatio = 0;
      account.updated++;
    }
    if (clan.members.length === 0) {
      this.clans.delete(clan.id);
      return;
    }
    // Emulator choice (protocol A9): a departing founder hands the clan to
    // the highest-ranked, longest-standing member.
    if (leaving?.rank === 2 && !clan.members.some((member) => member.rank === 2)) {
      const heir = [...clan.members].sort((a, b) => b.rank - a.rank)[0]!;
      heir.rank = 2;
    }
  }

  #members(clan: Clan): Array<{ member: ClanMember; account: Account }> {
    return clan.members
      .flatMap((member) => {
        const account = this.accountById(member.userId);
        return account ? [{ member, account }] : [];
      })
      .sort((a, b) => b.member.rank - a.member.rank);
  }

  /** Task 14 (§_-7V§/§_-UT§.as:221-319): own clan, pending invites, top clans. */
  #myClan(user: Account, own: Clan | undefined, ownRank: number): string {
    const pairs: Array<[string, string | number]> = [["code", "success"]];
    if (!own) pairs.push(["inclan", "no"]);
    else {
      pairs.push(
        ["inclan", "yes"],
        ["clanname", own.name],
        ["clantag", own.tag],
        ["clanid", own.id],
        ["clanbio", own.bio],
        ["clanstatus", own.status],
        ["clanourrank", ownRank],
        ["clanlevel", own.level],
        ["clanxp", own.xp],
        ["clanourxpratio", user.clanRatio],
        ["clanemblemdata", own.emblem],
      );
    }
    const invites = [...this.clans.values()].filter((clan) => clan.invites.includes(user.id));
    pairs.push(["invcount", invites.length]);
    invites.forEach((clan, i) => {
      pairs.push([`inviteclanname${i}`, clan.name], [`invitetag${i}`, clan.tag], [`inviteclanid${i}`, clan.id]);
    });
    pairs.push(...this.#topClans(0, 9));
    return encodeVars(pairs);
  }

  #topClans(from: number, count: number): Array<[string, string | number]> {
    const clans = [...this.clans.values()]
      .sort((a, b) => b.level - a.level || b.xp - a.xp || a.created - b.created)
      .slice(Math.max(0, from), Math.max(0, from) + Math.min(50, Math.max(1, count)));
    const pairs: Array<[string, string | number]> = [["topclancount", clans.length]];
    clans.forEach((clan, i) => {
      pairs.push(
        [`topclanid${i}`, clan.id],
        [`topclanname${i}`, clan.name],
        [`topclantag${i}`, clan.tag],
        [`topclanemblem${i}`, clan.emblem],
        [`topclanlevel${i}`, clan.level],
      );
    });
    return pairs;
  }

  /**
   * Task 18 (§_-7V§/§_-97§.as:213-292). A reply must come after its parent
   * ("source id not found!" otherwise), so: threads newest first, then
   * replies oldest first.
   */
  #wall(clan: Clan): string {
    const roots = clan.messages.filter((message) => message.replyTo === 0).sort((a, b) => b.at - a.at || b.id - a.id);
    const replies = clan.messages.filter((message) => message.replyTo !== 0).sort((a, b) => a.at - b.at || a.id - b.id);
    const ordered = [...roots, ...replies];
    const pairs: Array<[string, string | number]> = [["code", "success"], ["messagecount", ordered.length]];
    ordered.forEach((message, i) => {
      pairs.push(
        [`messageauthorname${i}`, this.accountById(message.authorId)?.name ?? "?"],
        [`messagetext${i}`, message.text],
        [`messageid${i}`, message.id],
        [`messagedatetime${i}`, dateTime(message.at)],
        [`messagereplyto${i}`, message.replyTo],
      );
    });
    pairs.push(["now", dateTime(this.now())]);
    return encodeVars(pairs);
  }
}

// -- helpers ---------------------------------------------------------------------------

const sameText = (a: string, b: string): boolean => a.trim().toLowerCase() === b.trim().toLowerCase();

function safeUnescape(value: string): string {
  try {
    return decodeURIComponent(value.replace(/%u([0-9a-f]{4})/gi, (_, hex: string) => String.fromCharCode(parseInt(hex, 16))));
  } catch {
    return value;
  }
}

const isNumber = (value: unknown): value is number => typeof value === "number" && Number.isFinite(value);
const isString = (value: unknown): value is string => typeof value === "string";

function sanitizeAccount(value: unknown): Account | null {
  const raw = value as Partial<Account> | null;
  if (!raw || !isString(raw.name) || !isString(raw.pwhash) || !isNumber(raw.id) || !isNumber(raw.updated)) return null;
  const base = newAccount(raw.id, raw.name, raw.pwhash, Date.now());
  for (const key of Object.keys(base) as Array<keyof Account>) {
    const field = raw[key];
    if (typeof field === typeof base[key] && (typeof field !== "number" || Number.isFinite(field))) {
      (base as unknown as Record<string, unknown>)[key] = field;
    }
  }
  return base;
}

function sanitizeMap(value: unknown): LevelMap | null {
  const raw = value as Partial<LevelMap> | null;
  if (!raw || !isNumber(raw.id) || !isString(raw.name) || !isString(raw.data) || !Array.isArray(raw.authorIds)) return null;
  return {
    id: raw.id,
    name: raw.name,
    description: isString(raw.description) ? raw.description : "",
    data: raw.data,
    thumb: isString(raw.thumb) ? raw.thumb : "",
    authorIds: raw.authorIds.filter(isNumber),
    publicmap: raw.publicmap === "0" ? "0" : "1",
    opensource: isString(raw.opensource) ? raw.opensource : "0",
    favourites: Array.isArray(raw.favourites) ? raw.favourites.filter(isNumber) : [],
    created: isNumber(raw.created) ? raw.created : 0,
    modified: isNumber(raw.modified) ? raw.modified : 0,
  };
}

function sanitizeClan(value: unknown): Clan | null {
  const raw = value as Partial<Clan> | null;
  if (!raw || !isNumber(raw.id) || !isString(raw.name) || !isString(raw.tag) || !Array.isArray(raw.members)) return null;
  const members = raw.members.filter(
    (member): member is ClanMember => !!member && isNumber(member.userId) && isNumber(member.rank) && isNumber(member.contributed),
  );
  return {
    id: raw.id,
    name: raw.name,
    tag: raw.tag,
    bio: isString(raw.bio) ? raw.bio : "",
    status: isString(raw.status) ? raw.status : "",
    emblem: isString(raw.emblem) ? raw.emblem : "",
    level: isNumber(raw.level) ? raw.level : 0,
    xp: isNumber(raw.xp) ? raw.xp : 0,
    members,
    invites: Array.isArray(raw.invites) ? raw.invites.filter(isNumber) : [],
    applications: Array.isArray(raw.applications)
      ? raw.applications.filter((entry) => !!entry && isNumber(entry.userId) && isString(entry.message))
      : [],
    messages: Array.isArray(raw.messages)
      ? raw.messages.filter(
          (message) => !!message && isNumber(message.id) && isNumber(message.authorId) && isString(message.text) && isNumber(message.replyTo) && isNumber(message.at),
        )
      : [],
    nextMessageId: isNumber(raw.nextMessageId) ? raw.nextMessageId : 1,
    created: isNumber(raw.created) ? raw.created : 0,
    updated: isNumber(raw.updated) ? raw.updated : 0,
  };
}
