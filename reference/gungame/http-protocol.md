# Project Gungame (multiplayer.gg) - HTTP backend protocol

Derived only from the decompiled AS3 in `work/deob/scripts/` (FFDec, control-flow deobfuscated).
All `file:line` references are relative to that folder. Obfuscated identifiers are quoted as they appear
(`§_-xx§`). Where something is **runtime behaviour of the Flash Player / Ruffle** rather than game code,
it is marked **[runtime]**. Where something is a suggestion for an emulator rather than a fact from the
client, it is marked **[emulator suggestion]**. The server-side PHP is not available, so server semantics
are only inferred from what the client sends and reads; inferences are labelled.

Corrections to the brief's line hints (this export): `fetchlocationcache.php` is at `§_-eG§.as:766-797`
(not ~1096); `checkServerReponseHash` in the account class is at `§_-hn§/§_-ZD§.as:515-529` (not ~805);
in the room list it is `§_-hn§/§_-Mf§.as:180-194`.

> **Correction (applied to this copy).** `ChazTools.SK` is *declared* as `"2s5v8igq"` (`ChazTools.as:16`),
> but `events/§_-LA§.§_-WP§` (BeamEvent) overwrites it via reflection with Base64 `NDIwMjAxNms=` =
> `"4202016k"` (`events/§_-LA§.as:49-54`). It is called from the room browser's constructor
> (`§_-hn§/§_-Mf§.as:95`), which runs at startup (`§_-eG§.as:226`), before any signed request. So the
> effective key for response signatures *and* request `hashstring`s is `"4202016k"`; all formulas and
> example hashes below use it (recomputed). Verified in Ruffle: a getrooms.php response signed with it
> is accepted by the room list.

---

## 0. Constants

| Name | Value | Where |
|---|---|---|
| Script base URL | `http://www.multiplayer.gg/gungame/scripts/` | `NetworkEngine.§_-hi§`, `§_-hn§/NetworkEngine.as:30`. Only `updateroominfo.php`, `getrooms.php`, `getplayercounthistory.php` use the constant; every other caller hard-codes the full URL string (same host/path). |
| Response/request signing key | `ChazTools.SK` = `"4202016k"` at runtime (declared `"2s5v8igq"`, see the correction above) | `ChazTools.as:16`, overwritten by `events/§_-LA§.as:49-54`. An identical but unused copy is `§_-ZD§.SK` (`§_-hn§/§_-ZD§.as:25`); all hash code uses `ChazTools.SK`. |
| Base password | `NetworkEngine.basePasswordString = 77564898` (Number) | `§_-hn§/NetworkEngine.as:28`; sent as `basePasswordString=77564898` to `updateroominfo.php` (all tasks), `getrooms.php`, `fetchlocationcache.php`. |
| Game version | `§_-eG§.§_-Lw§ = 149` | `§_-eG§.as:78`; sent as `version` (getrooms) / `versionstring` (create room). |
| RTMFP server (not HTTP) | `rtmfp://pggpackets.multiplayer.gg/` | `§_-hn§/NetworkEngine.as:32`; room `address` values are the RTMFP `nearID` obtained from this server. |
| Room password salt | `"blah"` | `§_-hn§/NetworkEngine.as:392`, `§_-hn§/§_-Mf§.as:455` |

---

## 1. Transport fundamentals (applies to every endpoint)

### 1.1 Request encoding
* All requests use `flash.net.URLRequest` + `URLVariables` as `request.data`. For `GET` the variables are
  appended as query string; for `POST` they are sent as an `application/x-www-form-urlencoded` body
  **[runtime]**. No custom headers, no `contentType` override (grep for `requestHeaders`/`contentType` in
  game code finds nothing).
* `URLVariables.toString()` percent-encodes values as UTF-8 **[runtime]** (`System.useCodePage` is never set
  by game code; the only reference is in the GA library, `com/google/analytics/utils/Environment.as:110`).
* Numbers are serialised with AS3 `String(Number)` (`NaN` -> `"NaN"`, integers without decimals, fractions as
  e.g. `0.25`). Booleans as `"true"`/`"false"`. `null` as `"null"`.
* Key order inside `URLVariables.toString()` is not defined by game code; do not depend on parameter order.
* Many requests carry a cache-buster with a random number under various names: `anticache`, `ignore`,
  `ignorethis`, `randomshit`. They carry no meaning.
* Passwords are sent **in clear text** (GET query string for `account6.php` and `clans.php`, POST for
  `maps3.php`).

### 1.2 Response decoding (`URLLoader.dataFormat`)
* `TEXT`: `loader.data` is the body string (UTF-8 decoded **[runtime]**).
* `VARIABLES`: the player decodes the body with `new URLVariables(body)` before `Event.COMPLETE` is
  dispatched **[runtime]**. Consequences:
  * A non-empty body that is not `name=value&name=value...` makes the decode throw
    `Error #2101` inside the player's loader code; `COMPLETE` is then not delivered **[runtime, Flash
    Player]**. Ruffle may be more lenient. Either way the game callback does not run usefully.
  * An empty body is runtime-dependent (Flash Player historically leaves `data` as `""` for an empty
    VARIABLES response, or throws #2101) **[runtime]**. Game code then reads e.g. `data.code` / `data.cant`
    on a `String`, which throws a `ReferenceError` (#1069) in the handler. **Never send an empty body.**
* Handlers that check a signature (`checkServerReponseHash`) load with `TEXT` and do their own
  `new URLVariables(text)` (`§_-hn§/§_-Mf§.as:184`, `§_-hn§/§_-ZD§.as:519`), so the same #2101 rule applies there,
  but as an uncaught error inside the game's handler.
* **[emulator suggestion]** Always reply `200 OK` with a non-empty, strictly url-encoded body, ASCII only
  (percent-encode everything that is not `[A-Za-z0-9-_.~]`), spaces as `%20` (do not rely on `+` being
  decoded to a space), no trailing newline, no BOM, no duplicate keys (duplicate keys become an Array
  in `URLVariables` **[runtime]**).

### 1.3 HTTP errors
No game code listens for `HTTPStatusEvent` or `SecurityErrorEvent` (grep: no `HTTP_STATUS`,
`SECURITY_ERROR`, `loadPolicyFile` outside libraries). A 4xx/5xx status or a refused connection surfaces
as `IOErrorEvent.IO_ERROR` (#2032) **[runtime]**. What then happens is per call site:
* **Immediate, unbounded retry** (`loader.load(request)` inside the IOError handler, no delay, no counter)
  for most endpoints - see section 16. A 404/500 or a dead port therefore produces a tight request loop.
* Empty handler (no retry) or no handler at all (unhandled `IOErrorEvent`: silent in the release player,
  an error dialog in the debugger player **[runtime]**) for the rest.

### 1.4 Cross-domain policy
Not handled in game code. If the SWF is not served from `www.multiplayer.gg`, the browser plugin needs
`http://www.multiplayer.gg/crossdomain.xml` for `URLLoader` data loads, and the same for
`https://www.googleapis.com` (YouTube titles) **[runtime]**. A standalone/trusted projector does not.
The only `Security` call in game code is `Security.allowDomain("www.youtube.com")` (`§_-I9§.as:37`).

### 1.5 MD5 implementation (`§_-iP§/MD5.as`)
* `MD5.hash(s)` = `writeUTFBytes(s)` into a `ByteArray` and hash those bytes (`§_-iP§/MD5.as:14-19`),
  i.e. **MD5 over the UTF-8 encoding** of the string, output **lowercase hex** (`§_-aZ§/§_-5n§.as:6,24-48`,
  little-endian word-to-hex as in as3corelib `IntUtil.toHex`).
* Round constants, shifts and padding (`§_-iP§/MD5.as:27-110,159-172`) are the standard RFC 1321 ones.
  A verbatim JS port was run against `crypto.createHash('md5')` for `""`, `"a"`, `"abc"`,
  `"message digest"`, the fox sentence, 55/56/64/200-byte strings, `"é"`, `"日本語"`: all identical.
  `MD5("")=d41d8cd98f00b204e9800998ecf8427e`, `MD5("é")=66ddcd97cfdeabb2f6fb8a999b4bc76f`
  (the latin-1 variant would be `3406877694691ddd1dfb0aca54681407`, which the client never produces).
* Quirks: none for valid strings. Lone UTF-16 surrogates would be emitted by `writeUTFBytes` as 3-byte
  sequences (CESU-like) **[runtime]**; irrelevant in practice. The server must hash the UTF-8 bytes of the
  *decoded* parameter values (PHP `$_GET/$_POST` values are already the UTF-8 strings).

### 1.6 Response signature (`checkServerReponseHash`)
Identical copies in `§_-hn§/§_-Mf§.as:180-194` and `§_-hn§/§_-ZD§.as:515-529`:
```
text   = loader.data                       // raw body, dataFormat TEXT
vars   = new URLVariables(text)            // throws #2101 if not url-encoded
parts  = text.split("&"); parts.pop()      // drops the LAST "&"-segment, whatever it is
signed = parts.join("&")
ok     = MD5.hash(signed + "4202016k") == vars.entirehash
if ok: loader.data = vars                  // handler then reads decoded fields
```
Rules for the server:
* `entirehash=<32 lowercase hex>` must be the **last** pair.
* The hash covers the **raw, still-percent-encoded** bytes of everything before `&entirehash=`, exactly
  as transmitted. No trailing `&`, newline or whitespace (a trailing `\n` would end up inside the
  decoded `entirehash` value and inside nothing else -> mismatch).
* Example: `cant=0&entirehash=942863382c804b3f85b91fd94763c31a` (= MD5(`"cant=0"+"4202016k"`)).

Signed endpoints: `getrooms.php` and `account6.php` task 1 (login) only. Nothing else is signed.

### 1.7 Request signatures (`hashstring`)
Only `account6.php` task 2 (register) and task 3 (save) send a `hashstring`; formulas in 5.2 / 5.3.

---

## 2. When requests happen (startup and main flows)

Startup, `§_-eG§.§_-86§` (`§_-eG§.as:189-278`), in order:
1. `statTracker = new §_-O§(this)` (`§_-eG§.as:207`) -> Google Analytics tracker created and event
   "Game Loaded" sent (`§_-O§.as:30-31`) -> GIF request to google-analytics.com.
2. Login box shown (`§_-eG§.as:224` -> `§_-D5§` 341-448).
3. `fetchlocationcache.php` (`§_-eG§.as:235` -> `§_-V9§` 766-797).
4. Main menu `new §_-5E§(this)` (`§_-eG§.as:244`): its timeline children `§_-l4§:ui.§_-ef§` and
   `§_-iN§:ui.SurvivalScoreBox` (`§_-bS§/§_-5E§.as:20,22`) fire `getplayercounthistory.php`
   (`ui/§_-ef§.as:29-33`) and `weeksurvivalscores.txt` (`ui/SurvivalScoreBox.as:65-69`).
5. `trackMilestone("Login screen")` (`§_-eG§.as:260`) -> `metrics.php` only on Newgrounds (section 9).
6. `new §_-jp§()` (`§_-eG§.as:264`) -> background MP3 (section 14.1).

Later:
* Login button -> `account6.php` task 1. Guest -> no HTTP (`§_-eG§.as:346-368`).
* Join/Create menu -> `getrooms.php` (`§_-eG§.as:471-476`, `895-905`). Refresh button too.
* Create game -> RTMFP connect; on `NetConnection.Connect.Success` -> `updateroominfo.php` task 0
  (`§_-hn§/NetworkEngine.as:132-145`), then task 1 every 25 s.
* Each game join/create constructs the HUD/chat `§_-Uj§` (`§_-S2§.as:93-98`), which constructs the YouTube
  player `§_-I9§` -> request to `http://www.youtube.com/apiplayer?version=3` (`§_-Uj§.as:104`, `§_-I9§.as:38`).
* Logged in: `account6.php` task 3 every 2 minutes if minutes-played changed, plus after every XP gain,
  purchase and character customisation (section 5.3).
* Level vault -> `maps3.php` tasks 2/3; Save level -> task 1; chat `/favourite` `/unfavourite` -> 4/5.
* Clan button (logged-in only, `§_-eG§.as:1240-1258`) -> `clans.php`.

---

## 3. `updateroominfo.php` (room registry, written by the host)

All six senders are in `§_-hn§/NetworkEngine.as`. Common properties:
* Method `POST`, `dataFormat = VARIABLES`.
* Constructed as `loader = new URLLoader(request)` followed later by `loader.load(request)` (double load,
  section 17).
* IOError handler re-loads the same request forever (section 16).
* No response field is ever read. COMPLETE listeners are either absent or empty, except task 0 whose
  COMPLETE starts the heartbeat.
* Every request carries `addressstring` = `NetworkEngine.§_-3l§` = the host's RTMFP `nearID`
  (`§_-hn§/NetworkEngine.as:137`), and `basePasswordString=77564898`.
* `taskstring` selects the operation.

| taskstring | Meaning | Function / lines | Callers |
|---|---|---|---|
| 0 | create/register room | `§_-Wc§` 356-415 | `§_-hz§` on RTMFP connect success, host only, skipped if room name is `"Tutorial"` (139-145) |
| 1 | heartbeat + median ping | `continueRoomDatabase` 417-485 | `setInterval(continueRoomDatabase,25000)` in task 0's COMPLETE handler (376-379) |
| 2 | delete room | `§_-3f§` 597-624 | `§_-S2§.destroy` if host (`§_-S2§.as:1477-1480`) |
| 3 | player count | `§_-do§` 522-560 | player left (`§_-S2§.as:507-511`), player accepted (`§_-S2§.as:648-650`) |
| 4 | hidden / password / max players | `§_-VX§` 487-520 | **never called** (private, no reference anywhere: dead code) |
| 5 | pvp / edit / game mode | `§_-7e§` 562-595 | pvp toggle (`§_-S2§.as:823`), edit toggle (829), game-mode change `§_-IA§` (1431) |

### 3.1 Task 0 - create (`§_-Wc§`, `NetworkEngine.as:356-415`)
Called as `§_-Wc§(roomName, nearID, password, maxPlayers, 149, §_-eG§.nearLatitude, §_-eG§.nearLongitude, §_-eG§.nearCountry, 0)` (line 144).

| Param | Value |
|---|---|
| `roomnamestring` | room name; `""` replaced by `"A game!"`, `&` replaced by `"and"` (383-388). Before that the create handler already removed `<` and `>` and replaced `&` by `+` (`§_-eG§.as:511-513`). Default shown in UI: `<username>'s game` (`§_-hn§/§_-Mf§.as:257-260`). Rendered later as **HTML** in the room list cell (`§_-hn§/§_-FM§.as:87`). |
| `addressstring` | host RTMFP nearID (64-hex-char peer id) |
| `passwordstring` | `MD5(password + "blah")` lowercase hex, or `""` if no password (390-397). The create handler refuses to create when the password contains `&` (`§_-eG§.as:501-504`). |
| `maxplayersstring` | Number from the text field (`§_-hn§/§_-me§.as:15`, `§_-hn§/§_-Mf§.as:383/387`); +/- buttons clamp to 1..99 (`§_-hn§/§_-Mf§.as:622-631`) but typed values are not clamped (`restrict="0-9"`, line 265); empty -> `0`. |
| `versionstring` | `149` |
| `taskstring` | `0` |
| `pvpon` | `1` (constant at creation) |
| `editon` | `1` (constant) |
| `gamemode` | `"Sandbox"` (constant) |
| `latitude`, `longitude` | host's numbers from `fetchlocationcache.php`; `NaN` if that never completed |
| `country` | host's country string from `fetchlocationcache.php`; `"null"` if missing |
| `userid` | `0` (constant; not the account id) |
| `basePasswordString` | `77564898` |

Response: ignored, but `Event.COMPLETE` starts the 25 s heartbeat interval (376-379). Without a
successful COMPLETE no heartbeats are ever sent.
The room is usable regardless of the HTTP result: "room created" is driven by RTMFP
(`§_-hn§/NetworkEngine.as:146-147`), not by this response.

### 3.2 Task 1 - heartbeat (`continueRoomDatabase`, 417-485)
| Param | Value |
|---|---|
| `addressstring` | host nearID |
| `basePasswordString` | 77564898 |
| `taskstring` | 1 |
| `ping` | median ping of connected peers (slots >= 1 of `§_-S2§.§_-mn§`): 2 peers -> rounded mean; >2 -> element `floor(n/2)` of the numerically sorted list, rounded; 1 -> that ping; 0 -> 0 (440-465) |
| `ignore` | random 1..10000 |
Interval: 25 000 ms; cleared only in `destroy()` (675). No COMPLETE listener attached (the `onComplete`
closure at 433-435 is never registered).

### 3.3 Task 2 - delete (`§_-3f§`, 597-624)
Params: `addressstring`, `basePasswordString`, `taskstring=2`, `ignore` = `getTimer() * (1..1000 random)`.
Response ignored. Sent from `§_-S2§.destroy` whenever this client was host, **including the tutorial**,
which never registered (task 0 is skipped for `"Tutorial"`, line 142).

### 3.4 Task 3 - player count (`§_-do§`, 522-560)
Params: `randomshit` (string), `addressstring`, `howmanyplayers` = number of non-null slots in
`§_-S2§.§_-mn§` whose `userName != "serverhost"` (533-542; includes the host itself unless it is a
dedicated server named `serverhost`), `basePasswordString`, `taskstring=3`.

### 3.5 Task 4 - dead code (`§_-VX§`, 487-520)
Would send `addressstring`, `basePasswordString`, `hiddenstring` (Boolean -> `"true"/"false"`),
`passwordstring` (passed as-is, not hashed here), `maxplayersstring`, `taskstring=4`, `ignore`. Never
called, so the server never sees it from this client.

### 3.6 Task 5 - game settings (`§_-7e§`, 562-595)
Params: `randomshit`, `addressstring`, `basePasswordString`, `pvpon` = `Number(pvp)` (0/1),
`editon` = `Number(edit)` (0/1), `gamemode` = `§_-j4§.§_-Ww§`, `taskstring=5`.
`§_-Ww§` is `""` initially (`§_-LU§_2.as:58`) and becomes the controller's `$tinyDescription` when a game
controller is installed (`§_-LU§_2.as:1697-1705`). Possible values: `"Sandbox"` (`§_-V2§/§_-9M§.as:35`),
`"Deathmatch"` (`§_-V2§/GameControllerDeathmatch.as:24`), `"Team DM"`
(`§_-V2§/GameControllerTeamDeathmatch.as:23`), `"CTF"` (`§_-V2§/GameControllerCTF.as:23`), `"Survival"`
(`§_-V2§/GameControllerSurvival.as:25`), `"Tutorial"` (`§_-V2§/§_-Es§.as:11`), `"Deathmatchnew"`
(`§_-V2§/§_-QW§.as:20`), or `""`.

### 3.7 Minimal valid response (all tasks)
`result=ok` (any non-empty url-encoded body; nothing is read). Status must be 200.

### 3.8 Realistic stateful behaviour [emulator suggestion]
* Key rooms by `addressstring`. Task 0 upserts (the double load can deliver it twice). Store name,
  hashed password, max players, version, lat/long/country, pvp=1, edit=1, gamemode=Sandbox,
  players=1, ping=0, last_seen=now, and an auto-increment `id`.
* Task 1: if the address exists, update `ping` and `last_seen`; **if it does not exist, do nothing**
  (a leaked interval or a deleted room can still heartbeat; see 17). Expire rooms whose `last_seen`
  is older than ~2-3 heartbeat periods (the client heartbeats every 25 s).
* Task 2: delete; unknown address -> no-op. Task 3: set players. Task 5: set pvp/edit/gamemode.
* Validate `basePasswordString == 77564898` if desired; always answer 200.

---

## 4. `getrooms.php` (room list)

* Caller: `§_-Mf§.§_-9o§` (`§_-hn§/§_-Mf§.as:139-178`), invoked by `§_-SY§` refresh (290-295) and by
  `§_-eG§.§_-gR§` (`§_-eG§.as:471-476`) when opening Join/Create (`§_-eG§.as:895-905`) or after cancelling a
  join (`§_-eG§.as:519-529`).
* Method `POST`, `dataFormat = TEXT`, **signed response** (1.6). IOError -> infinite retry (148-151).

Request params: `basePasswordString=77564898`, `ignorethis` (random 1..100000), `version=149`.

### 4.1 Response fields (`gotRoomList`, 501-599)
All values are strings from `URLVariables`; `<i>` is `0..cant-1`.

| Field | Use |
|---|---|
| `cant` | number of rooms. `cant == 0` -> "no games found" (555-559); loop `i < cant` (564). |
| `id<i>` | stored as `id` (572); copied on click into an unused field (`§_-P9§`, 324). |
| `roomname<i>` | **required for every i** (`.toLowerCase()` at 574 throws on undefined). Displayed as HTML; wrapped in red `<font>` if `address<i>` is in the local ban list (566-569). |
| `players<i>`, `maxplayers<i>` | shown as `players/maxplayers`; used by "hide full" filter `Number(players) < Number(maxplayers)` (218). |
| `latitude<i>`, `longitude<i>` | haversine distance from own location, km, rounded (`getLatLngDistance` 601-614, radius 6372.797). Shown as `"<n>km"`; `NaN` if any input missing. |
| `address<i>` | host RTMFP nearID. On row click stored as join target (322); passed via `§_-Pi§("joinGame", address)` (281/458) -> `§_-eG§.§_-fV§` (484-496) -> `new §_-S2§(address)` -> `NetworkEngine.§_-B7§(address)` (`§_-S2§.as:84-91`) -> `§_-5m§` = far peer id (`NetworkEngine.as:89-95`) -> `new NetStream(nc, §_-5m§).play("media")` (`NetworkEngine.as:284-291`). Also compared with own nearID/far id to mark "already connected" (527-537, 590) and with the ban list (506-518). |
| `password<i>` | `""` -> column "No", else "Yes" (581). Kept as `PasswordString` (582). Join: if empty, join directly (279-282); otherwise a password box opens and the typed text is accepted iff `MD5(typed + "blah") == password<i>` (453-464), else "Password incorrect!". So the server must echo back exactly the `passwordstring` received at create. |
| `version<i>` | stored, never used by the client (no client-side version filter). |
| `playerid<i>` | stored, never used. |
| `pvp<i>`, `gamemode<i>` | `getPvpFormat` (538-553): gamemode `""` -> "PVP" green if pvp=="1" else red; gamemode non-empty -> gamemode text green if pvp=="1", else red "Off". |
| `edit<i>` | `"0"` -> red "Edit", else green (587). |
| `ping<i>` | colour-coded ms (`§_-LL§` 475-499; 0 shows `---`); also `pingDist = (ping==0 ? 235 : ping) + distance/6000*100` (519-526, 589), the default sort key (66). |
| `country<i>` | displayed as `"iso:" + country` (591); the cell renderer shows flag class `<cc>_gif` if the text is exactly 6 chars (`§_-hn§/§_-FM§.as:68-84`), i.e. a 2-letter ISO code, case-insensitive. |
| `entirehash` | signature, last pair. |

Failure UI: hash mismatch -> `"Security failed"` in the list area (154-162). No other error codes.

### 4.2 Minimal valid responses
```
cant=0&entirehash=942863382c804b3f85b91fd94763c31a
```
One room (hash verified with the ported MD5):
```
cant=1&id0=17&roomname0=Alice%27s%20game&players0=2&maxplayers0=8&address0=1f3a5c7e9b2d4f6a8c0e1b3d5f7a9c2e4b6d8f0a1c3e5b7d9f2a4c6e8b0d1f3a&password0=&version0=149&playerid0=0&pvp0=1&gamemode0=Sandbox&edit0=1&ping0=85&latitude0=51.5&longitude0=-0.12&country0=GB&entirehash=2be13f93663087621d169b92c5366955
```
Password-protected room with password `secret`: `password0=07e6deb600c2f99b3dbf1d6292a3de62`
(= MD5("secretblah")).

### 4.3 Realistic stateful behaviour [emulator suggestion]
Return the live rooms of section 3.8 (optionally only those with `version == 149`, since the client
sends its version and does not filter itself), with the stored fields, signed.

---

## 5. `account6.php` (accounts and persistent stats)

All four senders are in `§_-hn§/§_-ZD§.as` (the account object `§_-eG§.localPlayerAccount`). URL hard-coded
`http://www.multiplayer.gg/gungame/scripts/account6.php`. Method `GET` for all. IOError -> infinite
retry for all (89-92, 153-156, 248-251, 365-368).

### 5.0 Client player model (`PlayerStats.as`)
Numeric fields are stored obfuscated in `§_-Hy§` (Base64 of `String(Number)`, `§_-Hy§.as:10-24`), strings in
`§_-K0§` (`§_-K0§.as:10-24`); setters coerce: a missing response field becomes `NaN` (numbers).

| Property | Backing / default (`PlayerStats.as`) | Wire name(s) |
|---|---|---|
| `level` | `§_-UC§` = 1 (18) | `level` |
| `xp` (xp inside current level; reset to 0 on level-up, `§_-TQ§` 311-327) | `§_-ND§` = 0 (20) | `xp` |
| `prestige` | `§_-JN§` = 0 (22) | `prestige` |
| `primaryCurrency` ("unlock points"; +1 per level-up, `§_-F4§`=1, 16/317) | `§_-J§` = 0 (24) | `primarycurrency` |
| `secondaryCurrency` ("gold"; +round(xp/10) per XP award, `§_-ZD§.§_-g4§`=10, `§_-LU§_2.as:265-268`, `§_-V2§/§_-9M§.as:1147-1151`) | `§_-jI§` = 0 (26) | `secondarycurrency` |
| `currentSetup` (`ChampionGraphicData`) | all zeros (28) | `currentsetup` = 14 comma-separated numbers: `legsID,torsoID,§_-b9§,§_-H5§,headID,legsHSL[0..2],torsoHSL[0..2],headHSL[0..2]` (`ChampionGraphicData.as:42-62`); default `0,0,0,0,0,0,0,0,0,0,0,0,0,0` |
| `userID` | `§_-NI§` = -1 (30) | `userid` (requests), `id` (login resp.), `userid` (register resp.) |
| `§_-K9§` minutes played (+1/min while active; inactive after 4 min without a click, `§_-kf§.as:12-14,28-57`) | `§_-H6§` = 0 (32) | `minsplayed` |
| `unlocks` (`PlayerUnlockData`) list of item names | empty list (34) | `tempitems` = each item + `"%"` (`PlayerUnlockData.as:95-105`), e.g. `AK47%Shotgun1%`; login returns `tc` + `ti<i>`. Known item names (`$dbName`): AK47 BasicBoots BloodSucker Crossbow DoomLauncher Flakcannon GrenadeLauncher JetpackAtomic JetpackFast JetpackNoob JetpackStandard JetpackTutorial KineticBoots LG MoonBoots P1 P2 P3 P4 P5 Phaser PlasmaRifle Railgun RocketLauncher1 RocketLauncher2 ShockRifle Shotgun1 Shotgun2 UMP |
| `currentSurvivalScore` (best survival score this session; set in `§_-V2§/GameControllerSurvival.as:61-64`; **not** loaded at login) | `§_-3M§` = 0 (36) | `survivalscore` |
| `§_-Wg§` energy income (+1 per 60 ticks of `§_-DY§`, cap `§_-ZD§.§_-mt§`=500, `§_-ZD§.as:339-356`; guests start at 400, 332-337) | `§_-mb§` = 0 (38) | `energyincome` (login resp.) |
| `§_-V3§` energy bank | `§_-gn§` = 0 (40) | `energybank` (login resp.) |
| `clanName`, `clanTag` | `""` (42, 44) | `clanname`, `clantag` (login resp., `phpUnescape`d) |
| `clanID` | 0 (46) | `clanid` |
| `totalXp` (all XP ever counted for the daily limit) | 0 (48) | `totalxp` |
| `todaysMaxXp` | 1500 (50) | `todaysmaxxp` |
| `limitResetTime` (ms, `getTimer` scale) | 99999999999 (52) | derived from `secondstoreset` |
| `§_-BL§` XP for clan, pending since last save | 0 (54) | `xpforclan` (delta) |
| `xpClanRatio` share of XP going to clan, 0..1 | 0 (56) | `clanratio` (login resp.), `xpshareratio` (clans task 21) |
| `xpClanContribution` | 0 (58) | `clancontribution` |
| `§_-iT§` emblem string (hex, see 13.0) | `""` (62) | `clanemblem` |

XP flow: `checkXPWithinDailyLimit(x)` caps `totalXp` at `todaysMaxXp` (288-300); `delegateXP(x)` gives
`round((1-ratio)*x)` to the player and `round(ratio*x)` to both `§_-BL§` and `xpClanContribution` (302-309).
Daily reset: when `getTimer() > limitResetTime`, `limitResetTime += 86400000` and
`todaysMaxXp = totalXp + 1500` (`§_-ZD§.as:455-463`, `§_-M5§=1500` line 61).
`PlayerData.as` is the per-peer RTMFP struct (peerID, ping, liveKey, machineKey, playerStats...) and is not
part of the HTTP protocol.

### 5.1 Task 1 - login (`login`, `§_-ZD§.as:143-233`)
Caller: login box -> `handleLoginPressed` (`§_-eG§.as:369-380`). `dataFormat = TEXT`, **signed response**.

Request: `task=1`, `anticache`, `usernameoremail` (as typed), `password` (as typed, clear text).

Response (read only after the hash check passes, 165-212). All responses, **including failures, must be
signed**, otherwise the UI shows "Security failed".

| Field | Effect (line) |
|---|---|
| `code` | passed to the UI callback (212) |
| `id` | `userID` (172) |
| `username` | canonical user name (173). **Required**: `undefined` -> `writeUTFBytes(null)` throws inside `§_-K0§` (`§_-Wy§/Base64.as:18-22`), the callback never runs and the login button stays disabled. |
| `xp`, `level`, `prestige`, `primarycurrency`, `secondarycurrency` | (174-178) |
| `currentsetup` | `fromString` (179); empty/missing keeps the default |
| `minsplayed` | (180) |
| `energybank`, `energyincome` | (181-182) |
| `clanid` | `Number()` (183) |
| `clanname`, `clantag` | `ChazTools.phpUnescape` (184-185) - send `""` for no clan |
| `clanemblem` | (186) **Required** (may be `""`): a missing value reaches `databaseStringToEmblemData(null)` via the setter (`PlayerStats.as:269-276`) -> TypeError, login stalls. |
| `clancontribution` | `Number()` (187) |
| `sessionid` | `Number()` (188); only used by the dead sessionlog code |
| `secondstoreset` | `limitResetTime = getTimer() + (secondstoreset + 60) * 1000` (189-190) |
| `totalxp`, `todaysmaxxp`, `clanratio` | (191-193) |
| `tc`, `ti<i>` | unlocked items, `i < tc` (195-208) |
| `entirehash` | signature, last |
On success the client also starts the 60 s save timer (171) and the daily-limit check (210).

Codes and UI (`§_-eG§.as:381-410`):
| code | UI |
|---|---|
| `login_success` | login box closes, main menu shows |
| `username_not_found` | "Username not found!", button re-enabled |
| `password_incorrect` | "Password incorrect!" |
| `data_incomplete` | "Data incomplete!" |
| (client-side) `hash_failed` | "Security failed" |
| anything else | nothing; the login button stays disabled (`§_-b7§.as:117-124,136-144`) |

Minimal responses (verified):
```
code=password_incorrect&entirehash=c6717662c8b73f1ed90151eb280dc2a3
```
```
code=login_success&id=42&username=Alice&xp=120&level=3&prestige=0&primarycurrency=2&secondarycurrency=15&currentsetup=0%2C0%2C0%2C0%2C0%2C0%2C0%2C0%2C0%2C0%2C0%2C0%2C0%2C0&minsplayed=37&energybank=0&energyincome=0&clanid=0&clanname=&clantag=&clanemblem=&clancontribution=0&sessionid=1&secondstoreset=3600&totalxp=520&todaysmaxxp=2020&clanratio=0&tc=1&ti0=AK47&entirehash=699322e0ff0157244a2f5ca8f9a8858b
```

### 5.2 Task 2 - register (`§_-N5§`, `§_-ZD§.as:235-320`)
Caller: `handleRegisterStart` (`§_-eG§.as:936-943`); RegisterBox only dispatches if username and password are
non-empty and both password fields match (`RegisterBox.as:53-66`). Throws locally if already logged in (275-278).
`dataFormat = VARIABLES`, **not signed**.

Request: `task=2`, `username`, `email`, `password`, `randomshit` (random float), and the guest-session
stats so progress carries over: `xp`, `level`, `prestige`, `currentsetup`, `tempitems`, `primarycurrency`,
`minsplayed`, `survivalscore`, `totalxp`, `hashstring`. (No `secondarycurrency`.) If the anti-multi-instance
flag `§_-V5§.§_-QZ§` is set (`§_-Zb§/§_-V5§.as:65-87`, also set when killing a player with a known local
liveKey, `§_-V2§/§_-9M§.as:340-345`), fresh default stats are sent instead (302-315).

```
hashstring = MD5( username + password + xp + level + prestige + currentsetup + tempitems
                  + primarycurrency + minsplayed + survivalscore + totalxp + "4202016k" )   // 300 / 314
```
(all values as their wire strings). Example: `Alice`/`pw` with default stats:
MD5(`"Alicepw010" + "0,0,0,0,0,0,0,0,0,0,0,0,0,0" + "" + "0000" + "4202016k"`) = `358cfb70ee2c29c4b33e167949656f9d`.

Response fields: `code`; on `register_success`: `userid` (`Number`, 260), `secondstoreset` (261), `username`
(262, **required** for the same reason as login). Credentials are saved locally if "remember" (263-269).

Codes (`§_-eG§.as:945-986`):
| code | UI |
|---|---|
| `register_success` | window closes, menus refresh, GA "Account Created", name change broadcast to the room |
| `data_incomplete` | "Data incomplete" |
| `username_invalid` | "Username invalid, please choose another" |
| `username_taken` | "Username taken, please choose another" |
| `hash_failed` | "Security failed" (server-generated here) |
| `ip_found` | "Your IP has already registered, please wait 24 hours" |
| other | stays at "Registering..." |

Minimal: `code=register_success&userid=42&username=Alice&secondstoreset=3600`.
Note: register does not set `totalxp`/`todaysmaxxp`/clan fields; they keep the guest values.

### 5.3 Task 3 - save stats (`§_-A9§`, `§_-ZD§.as:82-141`)
Skipped if not logged in, if `userID` is falsy, or if `§_-V5§.§_-QZ§` (97-112); throws if the password is unknown
(105-108). `dataFormat = VARIABLES`; response not read (93-96).

Triggers: 60 s timer `§_-FS§` saves when `§_-Z5§` (never set: `queueSave` has no caller) or on every 2nd
tick if minutes-played changed since the last save (322-330) -> effectively every 2 minutes while active;
plus after each XP award (`§_-LU§_2.as:270`, `§_-V2§/§_-9M§.as:1155`), each unlock purchase
(`§_-CZ§.as:55`, `§_-fX§_3.as:55`, `§_-YJ§.as:527`) and each customisation change (`§_-eG§.as:1069,1088`).

Request: `task=3`, `anticache`, `userid`, `password`, `xp`, `level`, `prestige`, `currentsetup`, `tempitems`,
`permitems=""` (always empty), `primarycurrency`, `secondarycurrency`, `minsplayed`, `survivalscore`,
`totalxp`, `xpforclan`, `hashstring`.

```
hashstring = MD5( userid + password + xp + level + prestige + currentsetup + tempitems + ""(permitems)
                  + primarycurrency + secondarycurrency + minsplayed + survivalscore + totalxp
                  + xpforclan + "4202016k" )                                                   // 134
```
`xpforclan` is a **delta**: the client resets `§_-BL§` to 0 right after building the request (135); the
value in both the parameter and the hash is the pre-reset value. All other fields are absolute.
Example: userid 42, pw `pw`, xp 120, level 3, prestige 0, default setup, tempitems `AK47%`, pc 2, sc 15,
mins 37, survival 0, totalxp 520, xpforclan 0 -> `1a191a389d63bed67ed919079b5c2575`.

Minimal response: `code=success`.
Stateful [emulator suggestion]: verify hash (optional), store absolute fields, keep `survivalscore` as a
weekly best (the client never loads it back), add `xpforclan` to the user's clan XP and to the member's
contribution. Because of the unbounded IOError retry, a failed request is re-sent verbatim; applying
`xpforclan` twice is only possible if the first attempt reached the server and still produced an IO error.

### 5.4 Task 4 - collect energy (`§_-hv§`, `§_-ZD§.as:358-397`)
Caller: energy collector button `§_-bS§/§_-Rs§.as:105-108`. Locally moves income into the bank first
(376-378); sends only if logged in. `dataFormat = VARIABLES`.
Request: `task=4`, `anticache`, `username`, `password`, `userid`.
Response: `code` compared with `"success"` but no action either way (369-375). Minimal: `code=success`.
Stateful [emulator suggestion]: `energybank += energyincome; energyincome = 0`. Server-side accrual of
income is not visible in the client; mirroring the client (+1/min, cap 500) is a guess.

---

## 6. `sessionlog.php` - dead code
Both senders are private and have no callers (grep for `§_-Mt§` / `§_-jo§` only finds the definitions).
For completeness:
* `§_-jo§` (`§_-ZD§.as:426-453`): GET, VARIABLES, `task=newsession`, `anticache`, `level=1`; would read
  `sessionid`. IOError -> infinite retry.
* `§_-Mt§` (`§_-ZD§.as:399-424`): GET, default (TEXT) format, `task=continuesession`, `anticache`,
  `sessionid`; sends only if minutes-played changed. IOError -> infinite retry.
Minimal response if ever needed: `sessionid=1`.

---

## 7. `fetchlocationcache.php` (geo-IP of the client)
* Caller: `§_-eG§.§_-V9§` (`§_-eG§.as:766-797`), once at startup (235).
* URL hard-coded `http://www.multiplayer.gg/gungame/scripts/fetchlocationcache.php`, `POST`,
  `dataFormat = VARIABLES` (set twice, 785/793). IOError -> infinite retry (774-777).
* Request: `ignorethis` (random 1..100000), `basePasswordString=77564898`.
* Response (780-782): `longitude`, `latitude` (coerced to Number into `§_-eG§.nearLongitude/nearLatitude`,
  `§_-eG§.as:50-52`), `country` (String, `§_-eG§.nearCountry`, 54). No signature, no code.
* Uses: sent with room creation (3.1); distance column in the room list (4.1); `countryCode` of the local
  player (`§_-S2§.as:281`) and sent to the host over RTMFP in `verifyName` (`§_-S2§.as:621`) -> flag icon,
  which expects a 2-letter ISO code.
* Minimal: `latitude=51.5&longitude=-0.12&country=GB`.
* Stateful [emulator suggestion]: geo-IP lookup of the requester, or fixed values.

---

## 8. `getplayercounthistory.php` (online-players graph on the main menu)
* Caller: `ui/§_-ef§.§_-46§` (`ui/§_-ef§.as:84-109`), on construction (29-33) and when the main menu is shown
  if the last load is older than 30 min (`§_-bS§/§_-5E§.as:215-218`).
* `POST`, `VARIABLES`, IOError handler **empty** (95-97, no retry), no signature.
* Request: `ignorethis` (random).
* Response (`gotPlayerCountData` 35-52): `cant`, `players<i>` for `i < cant`. The graph is 96 px wide;
  sample `i` is drawn at x = `96 - i` (`§_-kk§` 54-82), so `players0` is the right-most (newest)
  sample and at most 96 samples are drawn. Y scale = max rounded up to a multiple of 10, shown as label.
  The changelog says "Graph of number of players online over the last 48 hours" (`§_-8J§.as:230`), which
  together with 96 samples suggests 30-minute buckets (inference).
* Minimal: `cant=0` (draws nothing, label "0").
* Stateful [emulator suggestion]: record sum of `players` over live rooms every 30 min; return newest first.

---

## 9. `metrics.php` (milestone logging, Newgrounds only)
* Caller: `§_-O§.trackMilestone` (`§_-O§.as:129-152`). Sends only when `§_-Rz§` is true, i.e.
  `§_-eG§.domain == "uploads.ungrounded.net"` (`§_-O§.as:43-50`). `domain` = host part of the FlashVar
  `customLoaderInfo` (or of `loader.vars.customLoaderInfo` of a parent preloader), default
  `"http://no_loader"` -> `"no_loader"` (`§_-eG§.as:280-305`). So with a plain embed this endpoint is
  **never called**.
* `POST`, `VARIABLES`, **no IOError listener**, no COMPLETE listener.
* Request: `anticache`, `time` = `getTimer()` ms since start, `sessionid` = random 0..100000 fixed per
  tracker instance (136-139), `message` = milestone text (call sites: `§_-eG§.as:260,363,495`,
  `§_-bS§/§_-5E§.as:318-373`, `§_-LU§_2.as:181,242,486-543`, `§_-S2§.as:317,480`, `§_-Uj§.as:221`,
  `§_-V2§/§_-9M§.as:1159,1163`).
* Minimal: `result=ok`.

---

## 10. `weeksurvivalscores.txt` (weekly survival leaderboard)
* Caller: `ui/SurvivalScoreBox.§_-Ve§` (`ui/SurvivalScoreBox.as:71-86`) on construction (65-69) and when the
  menu box is toggled/shown if more than 60 s passed since the menu was built (`§_-bS§/§_-5E§.as:18,120,
  180-183,219-222`).
* Static file URL `http://www.multiplayer.gg/gungame/scripts/weeksurvivalscores.txt`, method GET (default),
  `dataFormat = VARIABLES`, IOError -> **infinite retry** (76-79). Not signed.
* Content (`§_-4h§` 88-106): clears 12 rows, then for `i = 1; i < cant; i++` sets
  `name<i>.text = username<i>`, `score<i>.text = score<i>`. So rows shown are indices **1 .. cant-1**
  (index 0 is never read); `cant` must be <= 13 (there are only `name1..name12`, a 13th would throw);
  every `username<i>`/`score<i>` with `1 <= i < cant` must exist (assigning `undefined` to `TextField.text`
  throws **[runtime]**). Whether the original server wrote `cant = count + 1` or the client has an
  off-by-one is unknown (ambiguity A5).
* Minimal: `cant=0` (or `cant=1`). Example with two entries:
  `cant=3&username1=Alice&score1=900&username2=Bob&score2=450`.
* Stateful [emulator suggestion]: generate from the best `survivalscore` values received via account6 task 3
  during the current week.

---

## 11. `track.php` (external link)
`navigateToURL(new URLRequest("http://www.multiplayer.gg/gungame/track.php"), "_blank")` in
`§_-JR§.as:225-228` and `§_-kj§.as:190-193` (character windows), wired to `blockbutton` only when
`§_-eG§.domain != "www.multiplayer.gg"` (`§_-JR§.as:86-96`, `§_-kj§.as:75-80`). Opens a browser window;
the game never reads anything. Any page (or a redirect) is fine.

---

## 12. `maps3.php` (level vault)

URL hard-coded `http://www.multiplayer.gg/gungame/scripts/maps3.php`. All `POST`, `dataFormat = VARIABLES`,
no signatures.

### 12.0 Level data encoding
* `mapdata` / response `data` = lowercase hex (2 chars per byte) of `zlib`-compressed
  (`ByteArray.compress()` default algorithm **[runtime]**) AMF3 `writeObject(LevelDataRaw)`
  (`§_-9i§.as:255-268`; same scheme as `ChazTools.levelDataRawToByteArray` 323-329 minus the hex step).
* `LevelDataRaw` (`§_-Xl§/LevelDataRaw.as`) is `IExternalizable` with alias `"LevelDataRaw"` (12); current
  writer version `writeShort(7)` (194) followed by name, description, author id/name arrays, id, public
  flag, lightingID, then the level geometry. The emulator can treat the blob as opaque.
* Before serialising, bricks with health < 100 are temporarily set to 100 (`§_-9i§.as:233-246`).
* Decoding (`§_-Hf§.gotMap` 417-444): hex -> bytes -> `uncompress()` -> `readObject()`; then `id`,
  `name`, `description`, `authorNameArray`, `authorIDArray`, public flag are **overwritten** from the
  response fields, not taken from the blob.
* Thumbnail `thumbdata` = hex of a PNG (`§_-Md§/§_-LH§` writes an IHDR chunk, `§_-Md§/§_-LH§.as:31`; same
  encoder saves `.png` in `§_-eG§.as:1281-1283`) produced by `§_-A6§.§_-YK§` (`§_-A6§.as:50-160`); `""` when
  the level bounds give an invalid bitmap (88-95). Displayed via `Loader.loadBytes` (`§_-A6§.as:22-48`).
* Text fields `mapname` / `description` are passed through AS3 `escape()` before sending
  (`§_-9i§.as:283,287`) and through `unescape()` after receiving (`§_-Hf§.as:360,364,432-433`).

### 12.1 Task 1 - save/upload level (`§_-9i§.§_-Xz§`, `§_-9i§.as:202-299`)
Dialog opened only if logged in and the user is an author of the level (`§_-Ok§/§_-gj§.as:536-551`).
IOError handler empty (215-217): no retry, dialog stays open.

| Param | Value |
|---|---|
| `task` | 1 |
| `anticache` | random |
| `authoridlist` | `authorIDArray.join("%")` (282); a new level gets the saver as the only author (100-104) |
| `mapname` | `escape(name)` |
| `opensource` | 0 (constant) |
| `mapdata` | hex blob (12.0) |
| `thumbdata` | hex PNG or `""` |
| `description` | `escape(description)` |
| `userid` | account id |
| `mapid` | only if "overwrite" is selected and the level already has an id (289-292) |
| `password` | account password, clear text |
| `publicmap` | `"0"`/`"1"` |

Response: `code`; `newmap_success` (+ `mapid`, stored as the level id) or `updatemap_success` -> level
name/description updated locally and broadcast to peers (`recvLevelSaved`) (221-230). Any response closes
the dialog (231). No error UI.
Minimal: `code=newmap_success&mapid=1`.

### 12.2 Task 2 - list/search (`§_-Hf§.§_-hD§`, `§_-Hf§.as:318-351`)
Called on opening the vault (`§_-Hf§.as:124`), on every filter/sort/search change (193-205, 221-257) and
when the list is scrolled to the bottom (`§_-LD§`/`§_-Vd§` 458-471, `startingfrom += 20`). **No IOError
listener.**

| Param | Value |
|---|---|
| `task` | 2 |
| `anticache` | random |
| `sorton` | 0 newest, 1 top week, 2 top month, 3 top all-time (button names, 221-236) |
| `startingfrom` | offset (0, 20, 40...) |
| `noresults` | 20 |
| `searchstring` | text, `""` if none |
| `searchfield` | `"name"` or `"author"` if `searchstring != ""`, else `""` (338-345) |
| `searchtype` | `"featured"` (default, 75), `"author"` (= "My Levels"), `"all"`, `"favourites"` (177-192) |
| `userid` | account id (-1 for guests) |

Response (`gotList` 353-393): `cant`; per row `mapid<i>`, `mapname<i>` (unescaped), `opensource<i>`,
`created<i>`, `modified<i>`, `description<i>` (unescaped, shown in tooltip), `faves<i>` (column), `authors<i>`
(column, plain text), `thumbdata<i>`. `thumbdata<i>` **must be present** (may be `""`): the roll-over test is
`!= ""` (289) and `undefined` would reach `split` in `§_-A6§.§_-Ku§` -> TypeError. Rows accumulate across
pages until the filter changes (`displayLoading` resets, 446-451).
Minimal: `cant=0`. One row:
`cant=1&mapid0=1&mapname0=My%2520Map&opensource0=0&created0=2014-01-01&modified0=2014-01-01&description0=&faves0=0&authors0=Alice&thumbdata0=`
(`My%2520Map` decodes to `My%20Map`, then `unescape` gives `My Map`; sending `My%20Map` also works for text
without `%`.)

### 12.3 Task 3 - download (`§_-Hf§.§_-66§`, `§_-Hf§.as:395-415`)
"Load" button with a selected row (264-270). **No IOError listener.**
Request: `task=3`, `anticache`, `mapid`.
Response (`gotMap` 417-444): `data` (hex blob), `mapid`, `mapname` (escaped), `description` (escaped),
`authors` (author names joined by `%`), `authorids` (ids joined by `%`), `publicmap` (`0`/`1`).
The `%` separators must arrive *after* URL decoding, i.e. be sent as `%25`: `authors=Alice%25Bob`.
All fields required (`.split` on undefined throws). An invalid blob makes `uncompress`/`readObject` throw
(uncaught; nothing loads).
Minimal: `data=<hex>&mapid=1&mapname=My%2520Map&description=&authors=Alice&authorids=42&publicmap=1`.
Result is dispatched as `§_-UN§` and either loaded into the running game (`§_-S2§.as:1455-1460`) or chosen
as the level for a new room (`§_-hn§/§_-Mf§.as:124-129`).

### 12.4 Task 4 / 5 - favourite / unfavourite (`§_-J0§.§_-Wx§` 252-273 / `§_-J0§.§_-49§` 275-296)
Chat commands `/favourite`|`/favorite`, `/unfavourite`|`/unfavorite` (`§_-J0§.as:128-165`); require
login and a saved level (`id != 0`). Success text is shown before any response. **No IOError listener.**
Request: `task=4|5`, `anticache`, `mapid`, `userid`, `password`. Response ignored. Minimal: `code=success`.

### 12.5 Not present
No rating, no delete, no report task exists in client code.

### 12.6 Realistic stateful behaviour [emulator suggestion]
Table `maps(id, name_escaped, description_escaped, data_hex, thumb_hex, author_ids, public, opensource,
created, modified)`, `favourites(user_id, map_id)`. Task 1: authenticate `userid/password`; with `mapid`
update if the user is in the author list, else insert. Task 2: filter by `searchtype` (`author`: maps where
`userid` is an author; `favourites`: user's favourites; `all`: public maps; `featured`: curated set - unknown
criteria), search by name/author, sort (`0` by created desc; `1..3` by favourites within week/month/all -
inferred from button names), page with `startingfrom/noresults`. Accept large POST bodies (hex doubles
size).

---

## 13. `clans.php`

All requests: URL hard-coded `http://www.multiplayer.gg/gungame/scripts/clans.php`, method `GET`,
`dataFormat = VARIABLES`, no signatures, IOError -> **infinite retry** in every sender. Common params:
`ignorethis` (random 1..100000), `task`, `userid`, `userpassword` (clear text). The clan UI is only
reachable when logged in (`§_-eG§.as:1240-1258`). Many handlers `throw new Error(...)` when
`code != "success"`; that error is uncaught, so the panel simply stays in its pre-response state.

### 13.0 String and blob encoding
* `ChazTools.phpUnescape(s)` (`ChazTools.as:534-540`): `unescape(s)`, then literal `\r` (backslash r) -> CR,
  literal `\'` -> `'`, then **all remaining backslashes are deleted**. Applied to: login `clanname/clantag`;
  task 14 `clanbio, clanstatus, clanname, clantag` (but the labels `myclanname/myclantag` show the raw
  value, `§_-7V§/§_-UT§.as:253-254`); task 9 `clanname, tag, bio`; top clans `topclanname, topclantag`;
  messages `messagetext`. Applications use `unescape` + the `\r`/`\'` replacements without removing other
  backslashes (`§_-7V§/§_-ea§.as:124-125`). Changelog: "Fixed bug causing \ symbols to appear in clan names
  and tags" (`§_-8J§.as:138`) - i.e. the original server returned PHP-slashed strings.
  [emulator suggestion] Return plain text url-encoded once; for exact round-tripping of `%` send
  `urlencode(escape(v))`. Backslashes cannot survive `phpUnescape`.
* `ChazTools.anythingToDatabaseString(x)` (365-382): hex of zlib-compressed AMF3 `writeObject(x)` - used for
  `clanemblemdata` (EmblemData, alias `"EmblemData"`, `§_-R8§/EmblemData.as:11`).
* `ChazTools.databaseStringToEmblemData(s)` (384-401): `""` or `","` -> empty `EmblemData`; otherwise
  hex -> uncompress -> readObject. `null`/`undefined` -> TypeError. **`""` is always a safe emblem value.**
* Date strings (`§_-Zb§/§_-Rv§.as:56-69`): must be exactly 10 (`YYYY-MM-DD`) or 19
  (`YYYY-MM-DD HH:MM:SS`) chars; the first two `-` are replaced by `/` and `Date.parse` is used (local
  time). Any other length returns `null` and the news feed then throws (`§_-Rv§.§_-8R§` on null).
* Ranks: 0 = member, 1 = high command, 2 = founder (`§_-7V§/§_-Ih§.as:126-136`, `§_-7V§/§_-i§.as:153-164`).
* Client-side clan facts: max 50 members ("clan_full" text, `§_-7V§/§_-UT§.as:415`); clan XP bar shows
  `clanxp + "/" + ((clanlevel+1)*15)^2` (`§_-7V§/§_-Ih§.as:96-99,149`).

### 13.1 Task table
| task | Purpose | Sender (file:lines) | Extra request params | Response read | Codes / UI |
|---|---|---|---|---|---|
| 1 | create clan | `§_-7V§/§_-Co§.§_-er§` 103-164 (button requires non-empty name and tag, 90-96) | `clanname`, `clantag`, `clanemblemdata` | `code`, `newsecondarybalance` (sets gold, 142) | `insufficient_funds` "You don't have enough gold"; `already_in_a_clan` "You must leave your current clan first"; `name_taken`; `tag_taken`; `success` -> window closes, task 14 reload (`§_-7V§/§_-I2§.as:61-65`); other -> throw |
| 2 | request invite (apply) | `§_-7V§/§_-i§.askForInvite` 191-232 | `clanid`, `requestinvitemessage` | `code` | `success` no-op; other -> throw. Button already reads "Request sent!" (97-103) |
| 3 | invite user by name | `§_-7V§/§_-Jw§.§_-hD§` 38-91 | `invitename`, `clanid` | `code` | `user_not_found` "No player found under that name!"; `success` "<name> has been sent an invite to join!"; `already_in_that_clan`; `insufficient_privileges`; other -> label stays "Sending invite..." |
| 3 | accept an application | `§_-7V§/§_-IN§.§_-hD§(true)` 49-98 | `invitename` = applicant's username, `clanid` | `code` | `success` -> applications reload; other -> throw (see ambiguity A1) |
| 4 | accept invite | `§_-7V§/§_-UT§.§_-DI§(id,true)` 391-446 | `clanid` | `code` | `success` -> task 14 reload; `already_in_clan` "You must leave your current clan first"; `clan_full` "This clan is full! ... 50 members."; other -> nothing |
| 15 | decline invite | same, `accept=false` | `clanid` | `code` | same as task 4 |
| 5 | leave clan | `§_-7V§/§_-lv§.leaveClan` 37-77 (user must type `leave`, 28-35) | `userleavingclanid` = own userid, `clanid` | `code` | `success` -> `quitClan` -> local clan state cleared, `xpClanRatio=0`, task 14 reload (`§_-7V§/§_-I2§.as:82-93`); other -> throw |
| 5 | kick member | `§_-7V§/§_-Ic§.changeMemberRank(false,true)` 99-154 | `userleavingclanid` = member id, `clanid`, `newrank=0` | `code` | `success` -> members reload; other -> throw |
| 6 | set clan status | `§_-7V§/§_-Oa§.§_-hD§` 42-87 | `clanid`, `clanstatus` | `code` | `success` -> label shown, status updated; other -> throw |
| 7 | set clan bio | `§_-7V§/§_-jt§.§_-hD§` 43-85 | `clanid`, `clanbio` | `code` | as task 6 |
| 8 | set clan emblem | `§_-7V§/§_-Ih§.§_-6O§` 247-283 (after emblem editor save, 192-198) | `clanid`, `clanemblemdata` | `code` | other than `success` -> throw |
| 9 | clan front page | `§_-7V§/§_-i§.§_-hD§` 121-189 | `clanid` | `code`, `clanname`, `tag`, `level`, `membercount`, `emblemdata` (always decoded: must be present, may be `""`), `memberrank<i>`, `membername<i>`, `bio` | non-success -> throw (page stays blank) |
| 11 | list applications | `§_-7V§/§_-ea§.§_-e7§` 92-176 | `clanid` | `code`, `cant`, `message<i>`, `userid<i>`, `username<i>`, `level<i>` | non-success -> throw, and the panel's array stays `null` so the next `update()` throws (`§_-dh§` 80-90) |
| 12 | promote / demote | `§_-7V§/§_-Ic§.changeMemberRank` | `useridbeingmodified`, `clanid`, `newrank` (1 promote, 0 demote) | `code` | `success` -> members reload; other -> throw |
| 14 | my clan + invites + top clans | `§_-7V§/§_-UT§.getData` 209-338 (on open and refresh) | (none) | see 13.2 | non-success -> throw |
| 16 | decline application | `§_-7V§/§_-IN§.§_-hD§(false)` | `useridofrequest`, `clanid` | `code` | as task 3-accept |
| 17 | member management list | `§_-7V§/§_-2I§.§_-ms§` 67-200 | `clanid` | `code`, `membercount`, `memberid<i>`, `memberrank<i>`, `membername<i>`, `memberratio<i>` (0..1, shown `*100 + "%"`), `membercontributed<i>` (shown `+ "xp"`) | non-success -> throw |
| 18 | clan wall messages | `§_-7V§/§_-97§.getMessages` 213-292 | `clanid` | `code`, `messagecount`, `messageauthorname<i>`, `messagetext<i>` (phpUnescape), `messageid<i>`, `messagedatetime<i>`, `messagereplyto<i>` (`"0"` = top level), `now` | non-success -> throw; a reply whose parent id has not appeared **earlier in the list** -> throw "source id not found!" (253-267) |
| 19 | post message / reply | `§_-7V§/§_-97§.§_-J5§` 294-335 | `clanid`, `clanreplyid` (0 or parent `messageid`), `clanmessage` | `code` | `success` -> reload (task 18); other -> throw |
| 20 | top clans page | `§_-7V§/§_-UT§.§_-im§` 171-207 (next/prev, step 9) | `topclansstartingfrom`, `topclanscount=9` | `topclancount`, `topclanid<i>`, `topclanname<i>`, `topclantag<i>`, `topclanemblem<i>` (must be present, `""` ok), `topclanlevel<i>` | no code check |
| 21 | set own XP share | `§_-7V§/§_-i1§.§_-hD§` 52-93 | `xpshareratio` (percent/100, 0..1; no `clanid`) | `code` | `success` -> local `xpClanRatio` set; other -> throw |

Tasks 10 and 13 are not sent by this client.

UI permissions (client-side only): actions behind `§_-I2§.§_-6Y§ > 0` (rank >= 1) are review applications,
invite, bio, emblem, status (`§_-7V§/§_-Ih§.as:106-125`). In the member list (`§_-7V§/§_-Ic§.as:43-75`)
founders can promote members, demote high command and kick members; high command can only kick members;
members see no buttons. The server should enforce the same.

### 13.2 Task 14 response (`§_-7V§/§_-UT§.as:221-319`)
* `code` (must be `success`).
* `inclan`: `"no"` -> "Not in a clan", local clan fields reset (232-250); any other value -> in clan:
  `clanname`, `clantag`, `clanid`, `clanbio`, `clanstatus`, `clanourrank`, `clanlevel`, `clanxp`,
  `clanourxpratio`, `clanemblemdata` (**required** when in clan; `""` ok) (252-277). These also overwrite
  `playerStats.clanName/clanTag/clanID/xpClanRatio`.
* `invcount`, `inviteclanname<i>`, `invitetag<i>`, `inviteclanid<i>` (279-316).
* Top clans block identical to task 20 (`topclancount` ...), rendered at 317-318.
Minimal (not in clan): `code=success&inclan=no&invcount=0&topclancount=0`.
Minimal (in clan): `code=success&inclan=yes&clanid=3&clanname=Foo&clantag=FOO&clanbio=&clanstatus=&clanourrank=2&clanlevel=0&clanxp=0&clanourxpratio=0&clanemblemdata=&invcount=0&topclancount=0`.

### 13.3 Other minimal responses
* Action tasks (1 needs `newsecondarybalance`): `code=success` / `code=success&newsecondarybalance=0`.
* Task 9: `code=success&clanname=Foo&tag=FOO&level=0&membercount=1&emblemdata=&memberrank0=2&membername0=Alice&bio=`.
* Task 11: `code=success&cant=0`. Task 17: `code=success&membercount=0`.
* Task 18: `code=success&messagecount=0&now=2014-01-01%2000%3A00%3A00` (`now` must be a valid date only when
  there are messages, but always sending it is safest).
* Task 20: `topclancount=0`.

### 13.4 Realistic stateful behaviour [emulator suggestion]
Tables: `clans(id, name, tag, bio, status, emblem_hex, level, xp)`, `members(clan_id, user_id, rank,
xp_ratio, contributed)`, `invites(clan_id, user_id)`, `applications(clan_id, user_id, message)`,
`messages(id, clan_id, author, text, reply_to, datetime)`.
* Task 1: reject if in a clan / name or tag taken / not enough gold (cost not in client), deduct gold from
  the stored `secondarycurrency`, return the new balance; creator becomes founder (rank 2).
* Tasks 3/4/15/2/16/11 manage invites/applications; 4 joins (max 50). 5 removes (founder leaving: unknown
  policy). 12 changes rank. 6/7/8 update fields. 21 updates the caller's ratio (also return it as
  `clanratio` at login and `clanourxpratio` in task 14).
* Clan XP: add `xpforclan` from account6 task 3 to `clans.xp` and to the member's `contributed`; level the
  clan using the client's display formula `((level+1)*15)^2` (whether XP resets per level is ambiguity A2).
* Task 18 ordering: emit top-level messages first in display order, and each reply after its parent
  (the client inserts each reply directly after its parent, so later replies appear above earlier ones
  unless the server orders replies newest-first or oldest-first accordingly).

---

## 14. Other remote resources (non-script)

### 14.1 Music MP3s (`§_-jp§.as`)
`Sound.load` of `http://www.multiplayer.gg/gungame/Ambient_Ocean64a.mp3` (41-44, at startup),
`.../meditari80a.mp3` (69-72), `.../ominous_piano_atmosphere80a.mp3` (82-85). No IOError listener:
404 -> unhandled IOErrorEvent, no retry, silence.

### 14.2 Sprite sheet (dev console only)
`§_-eG§.§_-Jr§` (`§_-eG§.as:1289-1316`) loads `http://www.multiplayer.gg/sprites/<path>` via `Loader`
without an error listener; only reachable from the reflective debug console `§_-8l§` (debugger player
only, `§_-eG§.as:744-764`).

### 14.3 Tileset GIFs - dead code
`§_-VU§.as:49` base `http://www.multiplayer.gg/gungame/graphics/tilesets/`; `§_-ZL§` (595-612) has no caller.

### 14.4 YouTube API player
* `§_-I9§` constructor (`§_-I9§.as:31-40`): `Security.allowDomain("www.youtube.com")`;
  `Loader.load("http://www.youtube.com/apiplayer?version=3")`; only `Event.INIT` is listened (39).
  Created for every game session by `§_-Uj§` (`§_-Uj§.as:104`; `§_-S2§.as:93-98`).
* **No IOError listener**: a 404, connection failure or empty/non-SWF body gives an unhandled
  `IOErrorEvent` (#2035/#2036, or #2124 for unknown content) **[runtime]**; no retry. `§_-4M§` (player
  object) stays `null`. A non-SWF image would load as `Bitmap`; `onReady` would never fire.
* Effects when the player is missing (all uncaught TypeErrors, game continues):
  * Host clicking a "Play" jukebox link (`§_-Uj§.as:429-447`) -> `§_-Ck§` (`§_-I9§.as:110-138`) first fades the
    background music to 0 (`§_-eG§.§_-Ai§.§_-hA§()`, `§_-jp§.as:103-125`), then throws on `cueVideoById` -> the
    menu/ambient music stays muted, nothing is broadcast.
  * Stop button / `recvStopSong` -> `stopVideo` on null (`§_-I9§.as:93-102`, `§_-Uj§.as:624-627,650-653`).
  * Dragging the jukebox volume slider -> `volume` getter/setter on null (`§_-Uj§.as:629-643`; slider wired
    for everyone, line 111).
  * `recvJukeBoxSong` from the host (`§_-Uj§.as:645-648`) and the join-state setter `set §_-4o§`
    (`§_-Uj§.as:552-571`, only if the host's current song id is non-empty) -> TypeError. In an
    all-emulated world the host can never get a song id (`§_-TU§` is set after the failing call), so this
    does not occur.
  * The 1 s timer `§_-DU§` (`§_-Uj§.as:481-488`) is null-safe (`§_-I9§.as:169-185`).
* The YouTube player API used: events `onReady`, `onStateChange` (`data` "0" ended, "-1" unstarted);
  methods `setVolume`, `getVolume`, `cueVideoById(id, time)`, `playVideo`, `stopVideo`, `getCurrentTime`,
  `getDuration`, `destroy` (`§_-I9§.as:42-53,95,123-126,140-205,213`). A stub SWF implementing these could be
  served if jukebox support is wanted.

### 14.5 YouTube Data API v3 (titles)
API key `§_-Uj§.§_-1f§ = "AIzaSyDMjbubuacj-yczho7gu36xreJamsDP6vQ"` (`§_-Uj§.as:28`).
URL `https://www.googleapis.com/youtube/v3/videos?part=snippet&id=<11-char id>&key=<key>`, GET, TEXT;
parsed with as3corelib-style JSON (`§_-lZ§/§_-1P§.decode`, throws `JSONParseError`), reads
`items[0].snippet.title`.

| Call site | IOError | On failure / bad body |
|---|---|---|
| `§_-I9§.§_-Ck§` (`§_-I9§.as:130-132`) title of the playing song | none (unhandled) | no title event; parse errors uncaught |
| `§_-Uj§.§_-RR§` (`§_-Uj§.as:321-359`) level theme `§_-aR§` (skipped if `"null"`), called from `§_-LU§_2.as:94,1773` | empty handler (327-329) | "Level theme:" line not shown; parse errors uncaught |
| `§_-Uj§.§_-Kg§` (`§_-Uj§.as:361-400`) host processing a chat message that matches `watch?v=<11 chars>` (`§_-iy§` 156-165) | none (unhandled) | **the chat message is silently dropped** (display and relay happen only in the COMPLETE handler, 371-390) |

Minimal body: `{"items":[{"snippet":{"title":"Some title"}}]}`. Emulating requires HTTPS interception
for `www.googleapis.com` (and a policy file in the browser plugin) - risk R6.

### 14.6 Google Analytics (`com/google/analytics/*`)
* Created in `§_-O§` constructor: `new GATracker(display, "UA-47882935-3", "AS3")` (`§_-O§.as:30`) ->
  **AS3 mode**, not Bridge: `GATracker._factory` switches on mode (`com/google/analytics/GATracker.as:352-357`)
  -> `_trackerFactory` (374-384). `autobuild = true` (32).
* Events: "Game Loaded" (`§_-O§.as:31`), "Account Created" (96), "NUST"/"NUP" only for new Newgrounds
  users (99-117, `newUser` true only when `domain == "uploads.ungrounded.net"`, 33-42), "LevelUp" (121),
  "ItemUnlocked" (126). `trackEvent` -> `_sendXEvent` (`com/google/analytics/v4/Tracker.as:117-160,277-293`)
  -> `GIFRequest.send` with token-bucket rate limiting (`GIFRequest.as:82-181`; `bucketCapacity=10`,
  `tokenRate=0.2`, `trackingLimitPerSession=500`, `Configuration.as:48,66,80`).
* Transport: `Loader.load` (image) of `http://www.google-analytics.com/__utm.gif?...utmac=UA-47882935-3...`
  (`Configuration.as:52`; `https://ssl.google-analytics.com/__utm.gif` if the SWF URL is https,
  `Configuration.as:22`, `GIFRequest.as:152-177`), `GIFRequest.sendRequest` 224-243.
* Failure: `IOErrorEvent` is listened by `onIOError` (54-80), which only logs; `Loader.load` is in
  try/catch. A 404, an empty body or a non-image 200 (-> #2124 IOError **[runtime]**) are harmless; no retry.
* ExternalInterface use in AS3 mode: `HTMLDOM.cacheProperties` (`com/google/analytics/external/HTMLDOM.as:96-116`)
  and `AdSenseGlobals` call JS through `JavascriptProxy` (`JavascriptProxy.as:177-217`), only when
  `ExternalInterface.available` and `Capabilities.playerType != "External"` (219-232), all wrapped in
  try/catch. Bridge mode code (`v4/Bridge.as`) is unused.

---

## 15. ExternalInterface and navigateToURL in game code
* `ExternalInterface`: **none** in game code (only `com/google/analytics/external/JavascriptProxy.as`).
* `navigateToURL`: only the two `track.php` calls (`§_-JR§.as:227`, `§_-kj§.as:192`), section 11.
* `sendToURL`, `URLStream`, `Socket`, `XMLSocket`: none. `Loader.loadBytes` only for local thumbnails
  (`§_-A6§.as:47`).

---

## 16. Infinite retry loops (`load()` inside the IOError handler)
No delay and no retry limit in any of them. **The emulator must never answer these with a connection
error or a non-2xx status.**

| Endpoint | Handler (file:lines) |
|---|---|
| updateroominfo.php task 0 | `§_-hn§/NetworkEngine.as:372-375` |
| updateroominfo.php task 1 | `§_-hn§/NetworkEngine.as:429-432` |
| updateroominfo.php task 4 (dead) | `§_-hn§/NetworkEngine.as:497-500` |
| updateroominfo.php task 3 | `§_-hn§/NetworkEngine.as:529-532` |
| updateroominfo.php task 5 | `§_-hn§/NetworkEngine.as:572-575` |
| updateroominfo.php task 2 | `§_-hn§/NetworkEngine.as:604-607` |
| getrooms.php | `§_-hn§/§_-Mf§.as:148-151` |
| account6.php task 3 (save) | `§_-hn§/§_-ZD§.as:89-92` |
| account6.php task 1 (login) | `§_-hn§/§_-ZD§.as:153-156` |
| account6.php task 2 (register) | `§_-hn§/§_-ZD§.as:248-251` |
| account6.php task 4 (energy) | `§_-hn§/§_-ZD§.as:365-368` |
| sessionlog.php continuesession (dead) | `§_-hn§/§_-ZD§.as:405-408` |
| sessionlog.php newsession (dead) | `§_-hn§/§_-ZD§.as:432-435` |
| fetchlocationcache.php | `§_-eG§.as:774-777` |
| weeksurvivalscores.txt | `ui/SurvivalScoreBox.as:76-79` |
| clans.php task 20 | `§_-7V§/§_-UT§.as:181-184` |
| clans.php task 14 | `§_-7V§/§_-UT§.as:217-220` |
| clans.php task 4/15 | `§_-7V§/§_-UT§.as:401-404` |
| clans.php task 1 | `§_-7V§/§_-Co§.as:113-116` |
| clans.php task 9 | `§_-7V§/§_-i§.as:130-133` |
| clans.php task 2 | `§_-7V§/§_-i§.as:201-204` |
| clans.php task 8 | `§_-7V§/§_-Ih§.as:255-258` |
| clans.php task 17 | `§_-7V§/§_-2I§.as:75-78` |
| clans.php task 18 | `§_-7V§/§_-97§.as:221-224` |
| clans.php task 19 | `§_-7V§/§_-97§.as:304-307` |
| clans.php task 11 | `§_-7V§/§_-ea§.as:100-103` |
| clans.php task 21 | `§_-7V§/§_-i1§.as:61-64` |
| clans.php task 5/12 | `§_-7V§/§_-Ic§.as:109-112` |
| clans.php task 3/16 | `§_-7V§/§_-IN§.as:58-61` |
| clans.php task 7 | `§_-7V§/§_-jt§.as:52-55` |
| clans.php task 3 | `§_-7V§/§_-Jw§.as:47-50` |
| clans.php task 5 (leave) | `§_-7V§/§_-lv§.as:45-48` |
| clans.php task 6 | `§_-7V§/§_-Oa§.as:51-54` |

Not retried: getplayercounthistory.php (empty handler `ui/§_-ef§.as:95-97`), maps3.php task 1 (empty
handler `§_-9i§.as:215-217`), googleapis level theme (empty handler `§_-Uj§.as:327-329`), GA (logging
handler). No handler at all: maps3.php tasks 2-5, metrics.php, googleapis in `§_-I9§`/`§_-Kg§`, YouTube
apiplayer Loader, MP3 `Sound` loads, sprite Loader.

---

## 17. Double-load pattern (`new URLLoader(request)` then `loader.load(request)`)
Only in `updateroominfo.php` senders, all six (identical in the old export, `export/.../NetworkEngine.as:459,530,565,604,639,669`):

| Task | Constructor | Explicit load |
|---|---|---|
| 0 create | `NetworkEngine.as:410` | 413 |
| 1 heartbeat | 481 | 483 |
| 4 (dead) | 516 | 518 |
| 3 player count | 555 | 558 |
| 5 settings | 590 | 593 |
| 2 delete | 620 | 622 |

`URLLoader(request)` starts a load immediately; the second `load()` on the same object starts another
**[runtime]**. In Flash Player the second call supersedes the first (the first transfer is closed
client-side but may already have reached the server); in other runtimes both may complete. Server
implications: expect 1-2 identical requests per call and make every task idempotent per
`addressstring`. If a runtime delivers COMPLETE twice for task 0, `setInterval(continueRoomDatabase,25000)`
runs twice and only the last id is cleared on `destroy()` (`NetworkEngine.as:376-379,675`); the leaked
interval keeps sending task 1 with the old address (`§_-3l§` is not cleared in `destroy`) - hence
"ignore heartbeats for unknown/deleted addresses" in 3.8.

---

## 18. Open ambiguities
* **A1** clans task 3 is used both to invite by name and to accept an application (`invitename` =
  applicant's username, `§_-7V§/§_-IN§.as:80-84`). Options: (a) server adds the user directly when a
  pending application exists; (b) it only creates an invite which the applicant must accept with task 4.
* **A2** Clan levelling: the client only displays `clanxp/((level+1)*15)^2`. Options: cumulative XP with
  thresholds `((L+1)*15)^2`, or XP reset to 0 at each level-up.
* **A3** Clan creation cost (gold) is not in the client; only `insufficient_funds` and `newsecondarybalance`.
* **A4** `getplayercounthistory.php` sample interval: 96 samples drawn; changelog says 48 hours -> 30 min
  (inference). Orientation (index 0 = newest) is from the drawing code.
* **A5** `weeksurvivalscores.txt`: entries 1..cant-1 are shown; whether `cant` = count+1 by design is unknown.
  Also unknown whether the file is per calendar week or rolling 7 days.
* **A6** maps3 task 2: meaning of `featured`, and the ranking metric for `sorton` 1-3 (favourites are the
  only popularity field returned: `faves<i>`); visibility of `publicmap=0` levels in `all`/search.
* **A7** Energy income accrual rule on the server; client mirrors +1/min capped at 500.
* **A8** Daily XP limit: client expects `todaysmaxxp` = cap for today's `totalxp` (client itself uses
  `totalXp + 1500` at reset) and `secondstoreset` = seconds until the server reset; exact server rule unknown.
* **A9** Founder leaving the clan (task 5 with own id while rank 2): no client-side handling.
* **A10** `URLVariables` decoding of `+` and of empty bodies, and the exact double-load semantics, are
  runtime details not determinable from game code.
* **A11** `sessionid` from login has no live consumer (sessionlog code is dead).

---

## 19. Emulation risk checklist
* **R1** Unbounded tight retry loops (section 16): always return 200 with a valid body on those URLs,
  including `weeksurvivalscores.txt` and `fetchlocationcache.php`, which run at startup.
* **R2** Signed responses (getrooms, login, including login error codes): hash over the raw bytes before
  `&entirehash=`, `entirehash` last, no trailing newline/`&`, ASCII/percent-encoded only.
* **R3** VARIABLES responses must be non-empty and strictly url-encoded, otherwise #2101/#1069 and the
  handler never acts (e.g. register stuck at "Registering...").
* **R4** Required fields that crash handlers when missing: login `username`, `clanemblem`; register
  `username`; getrooms `roomname<i>`; maps3 list `thumbdata<i>`, download `authors`/`authorids`/`data`;
  clans 9 `emblemdata`, 14 `clanemblemdata` (when in clan), top clan `topclanemblem<i>`; clan wall date
  formats; survival `cant <= 13`.
* **R5** Clan panels `throw` on any non-`success` code; keep error codes to the listed ones.
* **R6** HTTPS `www.googleapis.com` and `www.youtube.com/apiplayer` are external; without them the
  jukebox breaks (uncaught TypeErrors, background music muted after "Play") and chat messages containing a
  YouTube link vanish.
* **R7** Duplicate `updateroominfo.php` requests (double load) and heartbeats/deletes for unknown
  addresses (tutorial, leaked intervals): treat as idempotent no-ops.
* **R8** Clear-text passwords in GET query strings (`account6.php`, `clans.php`); avoid logging URLs.
* **R9** Large POST bodies for `maps3.php` task 1 (hex-encoded AMF3+zlib level and PNG thumbnail).
* **R10** Cross-domain policy files are needed when the SWF is not served from `www.multiplayer.gg`
  (browser plugin), including for `www.googleapis.com` if emulated.
* **R11** Joining a listed room needs a working RTMFP rendezvous at `rtmfp://pggpackets.multiplayer.gg/`;
  `address<i>` must be the host's real `nearID` from that server.
