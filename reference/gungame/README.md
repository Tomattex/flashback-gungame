# Project Gungame - readable reference

A readable copy of the decompiled ActionScript 3 of **Project Gungame** (multiplayer.gg, by Chaz
Robinson), with the obfuscated identifiers (`§_-hn§`, `§_-SK§`, ...) replaced by descriptive names.

**For understanding only.** Nothing here is compiled, shipped or loaded by Flashback; the game still
runs from the original SWF. The readable names are our guesses, not the author's originals (those are
lost), and each one carries a confidence level in `names-map.json`.

| Path | What |
|---|---|
| `names-map.json` | obfuscated token -> `{ name, kind, where, evidence, confidence }` |
| `scripts/` | the readable copy (package directories and class files renamed too) |
| `../../tools/gungame/make-reference.mjs` | the generator |

## How it was generated

1. Decompile the SWF with **FFDec 26.6.0**, control-flow deobfuscation on and identifier renaming off
   (so the obfuscator's tokens stay stable and greppable):

   ```
   ffdec -config autoDeobfuscate=1,autoDeobfuscateIdentifiers=0 -export script <deob dir> <gungame.swf>
   ```

2. Apply the names:

   ```
   node tools/gungame/make-reference.mjs <deob dir>/scripts reference/gungame/names-map.json reference/gungame/scripts
   ```

The generator replaces whole `§...§` tokens only (the delimiters make tokens unambiguous, so no token
can match part of another), renames package directories and class files, and adds one header line to
every file: `// Readable reference copy - original obfuscated name: <package.Class>`. Line numbers in
`scripts/` are therefore the FFDec line numbers + 1. `[Embed(...)]` metadata lines are left untouched
because their paths name the assets FFDec exported. The untouched third-party trees `fl/`, `mx/` and
`com/google/` are skipped; `org/flintparticles/` is kept because the obfuscator renamed two of its
files. As a safety net the generator suffixes `_<token>` when two tokens would get the same name, when
a name equals a plain identifier already used in the same file, or when two output paths differ only by
case (Windows), and prints a warning for each. Re-running only deletes files listed in the previous
run's `.make-reference-manifest.json`.

Names quoted by FFDec only because they contain `-` (`§arm1-0§`, `§head-2§`, ... - bitmap symbols) are
original names, not obfuscation, and are left as they are.

## The obfuscator renames globally

The obfuscator maps each **original identifier string** to one token everywhere in the SWF, whatever
the class, package or kind of the identifier. Evidence:

* `NetworkEvent.§_-Fq§ = "hostDisconneced"` (sic) and `§_-O6§.§_-Fq§ = "hostDisconnected"`: two
  unrelated classes, one token, both obviously `HOST_DISCONNECTED`.
* `private static const §_-PP§ = registerClassAlias(...)` in 17 unrelated data classes.
* `boots/§_-RA§` is the free default boots class (`$group = "nulls"`, readable `TD_None`), and
  `TD_Moon` and `boots/§_-IY§` contain a stray empty method `§_-RA§()` - the constructor left behind
  when those classes were copy-pasted from it. Class name and method name share the token because they
  were the same string.
* Library code confirms it: `§_-jN§`/`§_-m9§` are both the game controller's timer start/stop and
  Flint's `FrameUpdater` private `startTimer`/`stopTimer`; `§_-U1§` is both `WeaponGroups.NULL` and
  as3corelib's `JSONTokenType.NULL`; `§_-42§` is the class name of both the game's particle event and
  Flint's `ParticleEvent` in another package; `§_-Iz§` is both the emblem shape table and Flint's
  `Particle.dictionary`.
* Identifiers that also occur as string literals were left alone everywhere (`connectionTimeout`,
  `hostDisconnected()`, `roomName`, every NetStream handler name such as `recvChampionActions`), which
  is why the network protocol survived obfuscation in readable form.

So `names-map.json` has **one entry per token**, and the generator applies it in every file. `kind`
records the dominant use; a few tokens are used as more than one kind.

<!-- stats -->
**Coverage.** 2878 distinct obfuscated tokens; 2878 named: 2392 high, 354 medium, 132 low confidence. By kind: 1319 field, 948 method, 398 class, 135 const, 43 package, 35 event. Low-confidence names are mostly members that are declared but never used (named `unused...`) and timeline instances never touched by code; treat them as labels, not facts. Third-party code the obfuscator renamed (Tweener 1.33.74, Flint particles, as3corelib MD5/JSON) was matched against the libraries, so many of those names are the real originals.
<!-- /stats -->

## Networking architecture

Full catalogue with `file:line` citations: `work/spec/netstream-messages.md` (outside this repo, next to
the deob export). Summary:

**Topology.** Peer-to-peer over **RTMFP**, introduced by multiplayer.gg's rendezvous server at
`rtmfp://pggpackets.multiplayer.gg/` (empty developer key). The player who creates a room **is the
server**: `GameSession` (`§_-S2§`) passes `null` to `NetworkEngine.startConnection` (`§_-B7§`), so the
engine runs in host mode (`isHost`, `maxPeerConnections = 98`). Clients connect only to the host
(`maxPeerConnections = 1`); they never talk to each other.

**Room directory (HTTP).** The host registers its RTMFP `nearID` as the room address with
`http://www.multiplayer.gg/gungame/scripts/updateroominfo.php` (task 0), sends a heartbeat with the
median ping every 25 s (task 1), updates player count / game mode (tasks 3 / 5) and removes the room
when leaving through the UI (task 2). `RoomBrowser` (`§_-Mf§`) lists rooms from `getrooms.php` and
checks room passwords client-side (`MD5(password + "blah")`). Accounts (`PlayerAccount`, `§_-ZD§`) use
`account6.php` and `sessionlog.php`; clans (`§_-7V§` -> `clans`) use `clans.php`; levels (`LevelVault`,
`SaveLevelWindow`) use `maps3.php`. Server responses are checked with `MD5(body + ChazTools.SK)`;
`ChazTools.SK` is declared as `"2s5v8igq"` but `BeamEvent.installSecretKey` (`events.§_-LA§.§_-WP§`,
called from the `RoomBrowser` constructor, which `GunGameMain` builds at startup) overwrites it via
Base64-obfuscated reflection with `"4202016k"`, so the latter is the key in effect at runtime.

**Streams.** Every peer publishes one NetStream called `"media"`; `NetworkEngine.sendStream`
(`§_-19§`) is that stream. On the host, `sendStream.send(...)` is a broadcast to every client; on a
client it reaches only the host. During a join the host also publishes `"individual" + clientPeerID`
for that one client, uses it for a single message (the full `connectedToHost` with the level as a
ByteArray) and closes it. Received messages are dispatched to the `GameSession` object (the
NetStream `client`), whose public `recvXxx` methods are the handlers. Arguments are AMF3, but every
payload class (`ChampionActionData`, `PlayerData`, ...) is `IExternalizable` with its own compact
binary layout; class references travel as qualified-name strings or `NetDataCodec` codes.

**Message flow.** Client actions go client -> host; the host applies them and re-broadcasts the same
message (`if (localPlayerIndex == 0) send(...)`), and receivers skip their own index. The host is
authoritative for damage (projectile, beam, splash, fall damage), block destruction/respawn, flags,
match start/end and purchases (`recvItemBuyRequest` -> `recvBuyItemComplete` / `recvBuyItemFailed`),
with host-side lag compensation (champions are rewound by the shooter's ping before hit tests).
Movement is client-authoritative: each player sends `recvChampionActions` (inputs + position +
velocity) whenever its inputs change or it fires, and receivers snap that champion to the reported
state. Level edits, signposts, team/ready changes, chat and name/loadout changes go through the host
relay. The host pings everybody every 5 s (`recvPing` / `recvPong`).

**Join handshake.** client plays host `"media"` -> host's `onPeerConnect` accepts if
`players < maxPlayers` (else the client gets "Connection refused. The room may be full.") -> host plays
the client's `"media"` -> `recvPrivateStreamID(id)` (host broadcast) -> client plays
`"individual"+id` -> `hostRequestsUsername(id)` -> client `verifyName(name, id, stats, liveKey,
machineKey, country)` -> host: `denyConnection(id)` if banned, else `connectedToHost(...)` on the
broadcast (other clients add the player) and on the individual stream (the joiner builds the world),
then closes the individual stream.

**Leaving.** When a client drops, the host's `NetworkEngine` turns the RTMFP close into
`PlayerDisconnectedEvent`; `GameSession` removes the player and broadcasts `handlePlayerLeft(index)`.
When the host drops, clients get `HostDisconnectedEvent`, and `GameSession` only shows a "Lost
connection to host" box. There is **no host migration and no automatic return to the menu**; the
session stays open, frozen, until the player leaves through the bottom bar's Main Menu button and joins
or creates another room. (Flashback's own host migration has to happen below the SWF, which never
learns that its host changed.)

## Where to start reading

| Readable | Token | Role |
|---|---|---|
| `GunGameMain` | `§_-eG§` | document class: menus, login, room browser, owns the `GameSession` |
| `GameSession` | `§_-S2§` | one room: NetStream client object (all `recvXxx` handlers), static `players`, `networkEngine`, `world`, `localPlayerIndex` |
| `network.NetworkEngine` | - | RTMFP connection, streams, room directory HTTP |
| `network.RoomBrowser` | `§_-hn§.§_-Mf§` | join/create room UI over `getrooms.php` |
| `network.PlayerAccount` | `§_-hn§.§_-ZD§` | login/register/save over `account6.php` |
| `GameWorld` | `§_-LU§` | the match scene: champions, projectiles, beams, blocks, editor, host-side damage |
| `Champion` | `§_-Nz§` | player avatar physics and `ChampionActionData` sending |
| `GameController` | `§_-V2§.§_-9M§` | sandbox mode and base of Deathmatch / Team Deathmatch / CTF / Survival |
| `BottomBar` | `§_-Uj§` | chat, YouTube jukebox controls, PVP/Edit/Terrain toggles |
| `ChatCommands` | `§_-J0§` | `/suicide`, `/kick`, `/editon`, `/changelevel`, ... |
| `LevelVault`, `SaveLevelWindow` | `§_-Hf§`, `§_-9i§` | level browser / saver over `maps3.php` |
| `TileRenderer` | `§_-VU§` | tileset renderer |
| `SoundManager` | `§_-PW§` | sound helper (also the "connecting" loop sound) |
| `StatTracker` | `§_-O§` | Google Analytics + `metrics.php` |
| `MusicManager` | `§_-jp§` | background music |
