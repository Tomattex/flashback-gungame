# Project Gungame (multiplayer.gg) - NetStream (RTMFP P2P) message catalogue

Derived only from the decompiled AS3 in `work/deob/scripts/` (FFDec 26.6.0, control-flow deobfuscated).
All `file:line` references are relative to that folder. In the readable copy
(`flashback/reference/gungame/scripts/`) every file has one extra header line, so add 1 to the line
number there. Obfuscated identifiers are quoted as they appear (e.g. `§_-hn§`); readable names come from
`flashback/reference/gungame/names-map.json` (the appendix lists every token used here). Behaviour that
belongs to the Flash Player's RTMFP implementation rather than to game code is marked **[runtime]**.

## 0. File aliases

| Alias | Deob file | Readable class |
|---|---|---|
| NE | `§_-hn§/NetworkEngine.as` | `network.NetworkEngine` |
| S2 | `§_-S2§.as` | `GameSession` - the NetStream **client object** (every handler below lives here) |
| eG | `§_-eG§.as` | `GunGameMain` (document class) |
| Mf | `§_-hn§/§_-Mf§.as` | `network.RoomBrowser` |
| LU | `§_-LU§_2.as` (class `§_-LU§`) | `GameWorld` |
| Nz | `§_-Nz§.as` | champion (player avatar) class, see appendix |
| 9M | `§_-V2§/§_-9M§.as` | game-controller base class (sandbox mode), see appendix |
| CTF / DM / TDM | `§_-V2§/GameControllerCTF.as`, `GameControllerDeathmatch.as`, `GameControllerTeamDeathmatch.as` | match game controllers |
| Uj | `§_-Uj§.as` | `BottomBar` (chat, jukebox controls, room toggles) |
| I9 | `§_-I9§.as` | `YouTubeJukeboxPlayer` |
| J0 | `§_-J0§.as` | `ChatCommands` ("/suicide", "/kick", ...) |
| aj | `§_-aj§.as` | ping manager, see appendix |
| 9i | `§_-9i§.as` | `SaveLevelWindow` |
| gj | `§_-Ok§/§_-gj§.as` | level-editor tool panel, see appendix |
| YJ | `§_-YJ§.as` | `PurchaseWindow` (in-match shop) |
| Kn | `§_-Kn§.as` | fixed-step physics clock, see appendix |

---

## 1. Transport model

### 1.1 Connection and streams

* One `NetConnection` to `rtmfp://pggpackets.multiplayer.gg/` (NE:32, NE:112) plus an empty developer
  key (NE:34). The rendezvous server is only used for peer introduction; all game data is
  peer-to-peer (`NetStream.DIRECT_CONNECTIONS`).
* `NetworkEngine.startConnection(hostPeerID)` (`§_-B7§`, NE:89-123). `null` means "be the host":
  `isHost` (`§_-am§`) = true and `maxPeerConnections = 98`; otherwise `maxPeerConnections = 1` (NE:113-120),
  so a client can only ever be subscribed to by the host. A 12000 ms `setInterval` (not a timeout; NE:64,
  NE:121) dispatches `"connectionTimeout"` until it is cleared.
* Every peer publishes one stream named **`"media"`** (`initSendStream`, `§_-SK§`, NE:229-253) and keeps
  it in `NetworkEngine.sendStream` (`§_-19§`). All 102 `.send()` call sites in the game go through
  this field, except one (S2:450).
* The host additionally publishes one **`"individual" + clientPeerID`** stream per joining client
  (`createIndividualSendStream`, `§_-2F§`, NE:255-263), stored in
  `individualSendStreams["individual" + farID]`. It is used for exactly one message (the full
  `connectedToHost` with the level bytes, S2:450) and closed right afterwards (S2:451 ->
  `closeIndividualSendStream`, `§_-Ny§`, NE:302-311).
* Receive streams (`recvStreams`, `§_-An§`) are `new NetStream(nc, farID).play("media" | "individual"+id)`
  with `client = _clientObject` (NE:284-300). `_clientObject` is the `GameSession` instance that
  constructed the engine (S2:77), so every message name is a public method of `GameSession`.

Resulting topology (a star, clients never exchange data directly):

| Stream | Published by | Subscribed by | Meaning of `sendStream.send(...)` |
|---|---|---|---|
| host `"media"` (`networkEngine.sendStream` on the host) | host | every client (NE:150-153 / NE:284-291) | **broadcast host -> all clients** |
| client `"media"` (`networkEngine.sendStream` on a client) | each client | only the host (onPeerConnect, NE:237-251; client `maxPeerConnections = 1`) | **client -> host** |
| `"individual" + id` (`individualSendStreams[...]`) | host | only client `id` (S2:611-617 -> NE:293-300) | **host -> one client** (handshake only) |

**[runtime]** `NetStream.send()` on a publishing stream does not invoke the handler on the sender, so
code that wants the host to act on its own message calls the handler directly before/after sending
(e.g. S2:821-822, J0:38-45, LU:809-810).

### 1.2 Conventions used by the handlers

* **Host relay**: client messages arrive only at the host. Handlers that must reach everybody end with
  `if (GameSession.localPlayerIndex == 0) networkEngine.sendStream.send(<same name>, <same args>)`
  (`localPlayerIndex` = `§_-MG§`; the host is always index 0, S2:267). Relayed messages:
  `recvChampionActions` (S2:692-695), `recvSignpostEdit` (S2:719-722), `recvLevelEdit` (S2:769-772),
  `recvSellItemMatch` (S2:1127-1130), `recvTeamChoice` (S2:1148-1151), `recvReadyChange` (S2:1163-1166),
  `recvMakeRich` (S2:1231-1234), `recvSuicide` (S2:1251-1254), `recvPlayerNameChange` (S2:1301-1304),
  `recvPlayerCurrentSetupChange` (S2:1319-1322), `recvLevelSaved` (S2:1339-1342).
* **Echo suppression**: the relay also reaches the original sender, so most relayed handlers skip the
  work when `param1 == localPlayerIndex` (e.g. S2:667, S2:765, S2:1056, S2:1122, S2:1144, S2:1160, S2:1323).
* **World gate**: almost every handler returns early while `isWorldReady` (`§_-hg§`) is false
  (set at S2:333 on the host and S2:462 on a joining client). Ungated handlers: `connectedToHost`,
  `hostRequestsUsername`, `recvPrivateStreamID`, `verifyName`, `denyConnection`, `recvSignpostEdit`,
  `recvKickPlayer`, `recvHostProcessChatMessage`, `recvSpawnRequest`, `recvItemBuyRequest`,
  `recvTeamChoice`, `recvFps`, `copyLog`, `recvMessageDoNothing`.
* **Player index**: `GameSession.players` (`§_-mn§`) is an Array of `PlayerData` indexed by slot; the host
  owns slot 0 and hands out the first free slot to joiners (`findFreePlayerIndex`, `§_-jv§`, S2:574-586).
* **Serialization**: arguments are AMF3 **[runtime]**. Every typed payload is registered with
  `registerClassAlias` through the shared static `CLASS_ALIAS` const (`§_-PP§`) **and implements
  `IExternalizable`**, so its body on the wire is the class's own `writeExternal` byte layout, not AMF
  properties: `ChampionActionData`, `ChampionHitData`, `ChampionEnvironmentDamageData`, `AreaHitData`,
  `PlayerData`, `PlayerInputs`, `PlayerStats`, `PlayerUnlockData`, `JukeBoxData`,
  `GameControllerMatchData`, `LevelDataRaw`, `CompactBrickData`, `ChampionGraphicData`,
  `ChampionHitEffectDefinition`, `EmblemData`, `EmblemDataLayer`, `SomeObject`. `Class`-typed fields never
  travel as AMF: they are written as `getQualifiedClassName` strings (`writeUTF`; e.g. `PlayerData` weapons /
  jetpack / boots, `GameControllerMatchData` controller class, `AreaHitData.shooterWeaponType`,
  `ChampionEnvironmentDamageData` damage type) or as short codes from `NetDataCodec` (`§_-Zb§/§_-Q5§`:
  `projectileToProjectileCode`, `weaponToWeaponCode`, used by `ChampionHitData.writeExternal`,
  ChampionHitData.as:38-50). The hottest message is compact: `ChampionActionData.writeExternal`
  (ChampionActionData.as:97-130) writes a `short` bit field of 9 flags (`NetDataCodec.boolArrayToInt`),
  an optional swap-slot `boolean`, mouse x/y as `short`s (or `int`s when outside 0..65535 - note they are
  read back with the signed `readShort`, ChampionActionData.as:79-80, so 32768..65535 decode negative),
  aim `float` + fire id `short` only when `fireStart`, then x, y, vx, vy as `float`s, the jump timer as
  `int` and `crouching` as `boolean`: 27-38 bytes plus AMF framing. `Point` arguments arrive as plain
  objects (`recvDropFlagToPosition` rebuilds one, S2:968).

---

## 2. Message catalogue

Columns: **Senders** = every `.send()` call site (stream: `H*` host media broadcast, `C>H` client media
to host, `I` individual stream to one client; "any" = code path runs on host and clients, so it is `H*`
on the host and `C>H` on a client). **Runs on** = where the handler is actually reached in practice
(H = host, C = clients). All handlers are in S2.

### 2.1 Session / handshake

| Message (handler) | Args | Senders | Handler behaviour | Runs on |
|---|---|---|---|---|
| `recvPrivateStreamID` (S2:611) | `peerID:String` | NE:324 `H*` when the host's receive stream of a client's `"media"` reports `NetStream.Play.Start` | If `peerID == myPeerID` -> `listenToIndividualStream(peerID)` (NE:293-300) plays `"individual"+peerID` from the host. Others ignore. | C |
| `hostRequestsUsername` (S2:603) | `peerID` (64 chars cut from `info.description`, NE:335) | NE:335 `H*` when an individual publish stream reports `Play.Start` with description `"Started playing individual<id>"` | If it is me -> `sendVerifyName` (`§_-8y§`, S2:619-622). | C |
| `verifyName` (S2:624) | `userName:String, peerID:String, stats:PlayerStats, liveKey:String, machineKey:String, countryCode:String` | S2:621 `C>H` (`liveKey`/`machineKey` = `§_-V5§.§_-PJ§`/`§_-V5§.§_-CO§`, country = `GunGameMain.nearCountry`) | Host: reject if the name is in `bannedUserNames` (`§_-9D§`) or the machine key in `bannedMachineKeys` (`§_-Zj§`) -> `denyConnection`; otherwise `acceptVerifiedPlayer` (`§_-S1§`, S2:425-453) + `updateRoomPlayerCount` (`§_-do§`, NE:522-560). No check of `maxPlayers` here (that happened in onPeerConnect). | H |
| `denyConnection` (S2:653) | `peerID` | S2:644 `H*` | Target dispatches `"hostEnforcesBan"` -> `GunGameMain.onHostEnforcesBan` (`§_-jr§`, eG:706-713): room added to the browser's ban list, "You've been kicked from this room.", session destroyed, piano music. | C |
| `connectedToHost` (S2:455) | 17 args: `peerID, slot:Number, userName, stats:PlayerStats, players:Array<PlayerData>, countryCode, level:ByteArray\|null, championStates:Array, jukebox:JukeBoxData, editEnabled, pvpEnabled, terrainDamageEnabled, teams:Boolean, matchData:GameControllerMatchData, blockRespawnTime, blockDamageMultiplier, spriteSheetChampions:Boolean` | S2:449 `H*` with `level = null`; S2:450 `I` (only the joiner) with `level = ChazTools.levelDataRawToByteArray(world level)` | Joiner (peerID == me and level != null): `localPlayerIndex = slot`, `players = players`, builds `GameWorld` from the level bytes, `spawnMultipleChampions(championStates)`, applies jukebox state and the three room toggles, dispatches `"joinedRoomSuccessfully"` (S2:458-484). Joiner ignores the `H*` copy (level null). Other clients: create a `PlayerData` for the newcomer in `players[slot]` and print the join message (`BottomBar.showPlayerJoinedMessage`, S2:486-503). | C |
| `handlePlayerLeft` (S2:513) | `index:Number` | S2:509 `H*` (from `onPlayerDisconnected`, `§_-Ug§`) | `GameWorld.championLeft(index)` (LU:1603: drops a carried flag, removes the champion and its projectiles), "left" chat line, `players[index] = null`. The host runs it locally first (S2:508). | both |

### 2.2 Movement, shooting, damage

| Message (handler) | Args | Senders | Handler behaviour | Runs on |
|---|---|---|---|---|
| `recvChampionActions` (S2:661) | `index:Number, data:ChampionActionData` | Nz:1007 any (local champion only, Nz:937); S2:694 `H*` relay | For `index != me`: copy up/down/left/right and mouse x/y into `players[index].playerInputs`; `champion.recvActions(data)` (Nz `recvActions`: snap x/y, velocity, jump timer, reload, fire id, weapon swap, crouch); on `fireStart` set `firePressed` and, for non-continuous weapons, `GameWorld.fireFromActionData` (`§_-Cd§`, LU:648) spawns the shot with the sender's aim angle; clear `firePressed` on the fire-stop flag. Host relays. See 3.5. | both |
| `recvChampionHit` (S2:698) | `ChampionHitData` (`championHitID, projectileID, projectileType:Class, shooterID, shooterWeaponType:Class, beam, vector, position, shooterTeam`) | LU:809 `H*` (beam hit; the listener is only added on the host, LU:763-766); LU:1088 `H*` (projectile hit, inside `if (localPlayerIndex == 0)`, LU:1086) | `GameWorld.recvChampionHit` (LU:1120): explosion, sounds, hit-marker, hit effect / damage on the victim. Host applies it locally right after sending (LU:810, LU:1089). | C |
| `recvAreaHitData` (S2:1025) | `AreaHitData` (`championHitList[{id, vector, effectData}], shooterID, shooterWeaponType, shooterTeam`) | LU:1040 `H*` in `computeAreaHits` (`§_-3C§`), only called on the host (LU:826-830, LU:1065-1071) | `GameWorld.recvAreaHitData` (LU:1045): queue hit effects on each victim. | C |
| `recvChampionEnvironmentDamage` (S2:707) | `ChampionEnvironmentDamageData` (`championID, §_-eV§:Class damage type, amount:int`) | LU:594 `H*` in `onChampionEnvironmentDamage` (`§_-US§`); the events come from fall damage (Nz:800-804, `if (localPlayerIndex == 0)`) and falling out of the level (Nz:1228-1230, called only on the host, Nz:1068-1071) | `GameWorld.applyEnvironmentDamage` (`§_-9r§`, LU:629): apply damage, `die()` at <= 0 health. | C |
| `recvBlockDestroyed` (S2:1133) | `x:int, y:int` (tile) | LU:880 `H*` in `damageBlock` (`§_-1p§`) when block health reaches 0 on the host | `GameWorld.blockDestroyed` (LU:885). Clients clamp block health to 1 until this arrives (LU:872-876). On the host it also schedules `respawnBlockHost` after `blockRespawnTime` (LU:899-907). | C |
| `recvRespawnBlock` (S2:1357) | `x, y` | LU:949 `H*` in `respawnBlockHost` (LU:910; retried every 1000 ms while a champion occupies the cell, LU:952-958) | `GameWorld.respawnBlock` (LU:962). | C |
| `recvSuicide` (S2:1241) | `index` | J0:44 `C>H` ("/suicide"; the host calls the handler directly, J0:40); S2:1253 `H*` relay | `GameWorld.applySuicide` (`§_-G7§`) if the champion exists; host relays. | both |
| `recvRespawn` (S2:930) | `index, team, pixelX, pixelY` | 9M:692 `H*` (host spawns itself); 9M:768 `H*` (host answering a spawn request); 9M:783 `H*` (`respawnChampionOld`, host) | `GameWorld.recvRespawn` (LU:601): remove old champion, set team, `spawnChampion`, effects. | C |
| `recvSpawnRequest` (S2:957) | `index, team, tileX, tileY` | 9M:697 `C>H` (`spawnAtPoint` on a client); DM:50 `C>H` (initial spawn on a client); DM:253 `C>H` (`§_-PQ§` match start on a client); DM:272 (`respawnAfterReset`, no caller found) | `gameController.recvSpawnRequest` (9M:749): if the slot has no champion, spawn it and broadcast `recvRespawn` (9M:768). No world gate. | H |

### 2.3 Level editing and level changes

| Message (handler) | Args | Senders | Handler behaviour | Runs on |
|---|---|---|---|---|
| `recvLevelEdit` (S2:759) | `index, layer:String ("block"\|"scenery"\|"spawn"\|"flag"\|"medium"), add:Boolean, x:int, y:int, id:int` | gj:394, 399, 417, 422, 440, 445, 463, 468, 486, 491 any (editor tool; the edit is applied locally first via `GameWorld.applyLevelEdit`, `§_-iq§`, LU:1238); S2:771 `H*` relay | For `index != me`: `GameWorld.applyLevelEdit(...)`; host relays. The host does **not** check edit permission (`canEdit`, edit toggle); that is only enforced by the sender's UI. | both |
| `recvSignpostEdit` (S2:716) | `x, y, text:String` | LU:551 any (`onSignpostEvent`, `§_-UG§`, END_EDIT); S2:721 `H*` relay | `GameWorld.setSignpostText` (`§_-ba§`); host relays. No world gate and no echo suppression (the sender re-applies its own text). | both |
| `recvLightingChanged` (S2:1345) | `lightingID:Number (0..2)` | LU:257 any (`onEditorLightingChanged`, `§_-dD§`) | `GameWorld.recvLightingChanged` (LU:274). **Not relayed**: a client's change only reaches the host. | both |
| `recvChangeLevel` (S2:1284) | `level:ByteArray` | S2:1459 `H*` (host picked a level in the `LevelVault` opened by "/changelevel", J0 -> `"openVault"`) | `GameWorld.changeLevel(ChazTools.byteArrayToLevelDataRaw(bytes))` (LU:1763). | C |
| `recvLevelSaved` (S2:1329) | `name, description, id:Number` | 9i:229 any (`SaveLevelWindow` after `maps3.php` returns `newmap_success`/`updatemap_success`); S2:1341 `H*` relay | `GameWorld.recvLevelSaved` (LU:1789). The host relay sends `this._levelDataRaw.name/...` of the **session**, which is `null` except while a custom level is being created (S2:73-76, S2:309), so the relay throws a null-reference error and client saves never reach other clients. | both |

### 2.4 Room settings and moderation (host -> clients)

| Message (handler) | Args | Senders | Handler behaviour | Runs on |
|---|---|---|---|---|
| `recvPvpToggle` (S2:843) | `pvpEnabled, teams` | S2:822 `H*` (bottom-bar PVP button: Off -> FFA -> Teams -> Off, S2:804-821) | Sets `GameWorld.pvpEnabled`/`teams`, bottom-bar label, `gameController.§_-Nk§()`. Host also posts the new mode to `updateroominfo.php` task 5 (S2:823). Also called locally from `connectedToHost` (S2:477). | C |
| `recvEditToggle` (S2:871) | `editEnabled` | S2:828 `H*` (Edit button) | Sets `GameWorld.editEnabled`, closes the editor for players without `canEdit == 1`, updates the Edit button. | C |
| `recvTerrainDamageToggle` (S2:903) | `enabled, blockRespawnTime = -1, blockDamageMultiplier = -1` | S2:834 `H*` (button); J0:173 `H*` ("/blockrespawntime <ms>"); J0:191 `H*` ("/blockdamagemultiplier <n>") | Sets `terrainDamageEnabled`, label, and the two numbers when != -1. | C |
| `recvChangeGameController` (S2:1197) | `matchData:GameControllerMatchData, Boolean` | S2:1429 `H*` (game-mode window, `onGameModeSelected`, `§_-IA§`); 9M:1132 `H*` (`returnToSandbox`, no caller found) | `GameWorld.changeGameController(matchData, flag)`. | C |
| `recvUserEditPriviliges` (sic) (S2:1257) | `index, level:int` (1 = may edit, 2 = may not) | J0:103 `H*` ("/editon name", "/editoff name") | Sets `players[index].canEdit`, closes the editor if revoked, system chat line. | C |
| `recvKickPlayer` (S2:751) | `index` | S2:748 `H*` (`onKickPlayer`, `§_-Vk§`, from a `KickButtonEvent`: scoreboard kick button S2:325 or "/kick name", J0:203-244) | Target dispatches `"beenKicked"` -> `GunGameMain.handleBeenKicked` (eG:715-735): room banned in the browser, session destroyed, "You have been kicked" box, main menu. The host also bans the name and machine key (S2:739-747). | C |

### 2.5 Match flow (game controllers)

| Message (handler) | Args | Senders | Handler behaviour | Runs on |
|---|---|---|---|---|
| `recvReadyChange` (S2:1154) | `index, ready:Boolean` | 9M:197 any (key F toggles own ready); S2:1165 `H*` relay | For `index != me`: set `players[index].ready`; host relays. | both |
| `recvTeamChoice` (S2:1142) | `index, team` | CTF:169, TDM:123 any (team picked); CTF:193, TDM:147 any ("change team" in the spawn box, team 0); S2:1150 `H*` relay | For `index != me`: set `players[index].team`; host relays. No world gate. | both |
| `recvCountdownStart` (S2:1170) | - | 9M:235 `H*` (enough players, `§_-Ki§`); 9M:280 `H*` (enough players ready, `§_-hQ§`) - both watchers only started on the host (9M:1112-1115, DM:38-42, CTF:43, TDM:43) | `gameController.§_-Sa§ = true`. Host then waits `§_-ES§` = 5000 ms (9M:39, 9M:236, 9M:281). | C |
| `recvCountdownComplete` (S2:1179) | - | CTF:226, DM:85, TDM:180 `H*` (`§_-4r§`, the 5000 ms timeout) | `gameController.recvCountdownComplete()` -> start of match (`§_-PQ§`). | C |
| `recvMatchStart` (S2:1188) | - | **none** | `gameController.§_-PQ§()`. Dead handler. | - |
| `recvGiveFlagToChampion` (S2:989) | `flagTeam, championID, championName` | 9M:362 `H*` (`FLAG_TOUCHED` listener, only added on the host, 9M:208-211) | `gameController.§_-n1§(...)` (attach flag). | C |
| `recvReturnFlag` (S2:980) | `flagTeam, championName\|null` | 9M:371 `H*` (own team touches its dropped flag); 9M:400 any (`§_-G3§`, drop-on-death/leave with no ground below) | `gameController.returnFlag(...)`. | C (and H when a client runs `§_-G3§`, see 3.3) |
| `recvDropFlagToPosition` (S2:962) | `flagTeam, {x, y}` | 9M:405 any (`§_-G3§`, LU:422 on death, LU:1607 on leave) | `gameController.§_-35§(flagTeam, new Point(x, y))`. | C (and H, see 3.3) |
| `recvCaptureComplete` (S2:971) | `flagTeam, championID` | 9M:385 `H*` (capture-zone listener, host only) | `gameController.captureComplete(...)`. | C |
| `recvMatchComplete` (S2:1206) | `winner:String` (player or "Blue Team"/"Red Team") | CTF:98, CTF:125, DM:77, DM:129, TDM:79, TDM:232 `H*` (all inside `localPlayerIndex == 0` branches) | `gameController.§_-8I§(winner)` (results screen). Host schedules `§_-Se§` after `§_-XU§` = 5000 ms (9M:41). | C |
| `recvResetAfterMatchComplete` (S2:1215) | - | 9M:1114 `H*` (`§_-Se§`) | `gameController.§_-Se§()`: clear ready flags, scores, timers; on the host it also restarts the player watcher. | C |

### 2.6 Economy and player data

| Message (handler) | Args | Senders | Handler behaviour | Runs on |
|---|---|---|---|---|
| `recvItemBuyRequest` (S2:1034) | `index, className:String` (`getQualifiedClassName` of the item) | YJ:584 `C>H` (shop; the client has already applied the purchase locally); eG:819, eG:833 `C>H` (`§_-8A§`/`§_-lu§`, no caller found - debug) | Host: `canAffordItem` (`§_-Xe§`) -> `applyItemPurchase` (`§_-di§`) + `recvBuyItemComplete` `H*` (S2:1041), else `recvBuyItemFailed` `H*` (S2:1045). | H |
| `recvBuyItemComplete` (S2:1049) | `index, className` | S2:1041 `H*`; YJ:579 `H*` (host's own purchase); eG:814, eG:828 `H*` (debug, no caller) | For `index != me`: `applyItemPurchase`. | C |
| `recvBuyItemFailed` (S2:1072) | `index, className` | S2:1045 `H*` | Buyer only: put the default item back in the slot (`§_-3B§` "No Weapon", `§_-Tl§` "No Jetpack", `§_-RA§` default boots), refund, refresh the shop. | C |
| `recvSellItemMatch` (S2:1116) | `index, className` | YJ:726 any; S2:1129 `H*` relay | For `index != me`: `applyItemSale` (`§_-k8§`, refund `cost * §_-eG§.§_-4n§`); host relays. | both |
| `recvMakeRich` (S2:1224) | `index` | eG:847 `C>H` (`§_-GQ§`, no caller - debug); S2:1233 `H*` relay | `players[index].matchCurrency = 9999`; host relays. | both |
| `recvPlayerNameChange` (S2:1294) | `index, newName` | eG:962 `C>H` (a guest registered an account mid-game; the host calls the handler directly, eG:958); S2:1303 `H*` relay | Host relays; everyone renames `players[index]` and the champion label, system chat line. | both |
| `recvPlayerCurrentSetupChange` (S2:1313) | `index, setup:String` (`currentSetup.toString()`) | eG:1078, eG:1097 `C>H` (customisation windows closed with changes; host calls the handler directly, eG:1074, eG:1093); S2:1321 `H*` relay | Host relays; for `index != me`: `players[index].playerStats.currentSetup.fromString(setup)`. | both |

### 2.7 Chat and jukebox

| Message (handler) | Args | Senders | Handler behaviour | Runs on |
|---|---|---|---|---|
| `recvHostProcessChatMessage` (S2:775) | `index, text` | Uj:308 `C>H` (`sendChatMessage`, `§_-KA§`) | `BottomBar.hostProcessChatMessage` (`§_-Kg§`, Uj:361) - see 3.4. No world gate. | H |
| `recvChatMessageClient` (S2:780) | `index, text` | Uj:398 `H*` (plain message); Uj:389 `H*` (message contained a YouTube link: `text` = video title) | `BottomBar.displayChatMessage` (`§_-EN§`, Uj:402): append `<name> text`, chat sound, keep 20 lines. | C |
| `recvJukeBoxSong` (S2:998) | `videoID:String` | I9:135 `H*` (host `playVideoID`, `§_-Ck§`, inside `localPlayerIndex == 0`) | `BottomBar.recvJukeBoxSong` (Uj:645) -> jukebox `playVideoID`. | C |
| `recvStopSong` (S2:1007) | - | I9:100 `H*` (host `stopJukebox`, `§_-Mq§`) | `BottomBar.recvStopSong` (Uj:650). | C |
| `recvToggleLoop` (S2:1016) | `loop:Boolean` | Uj:596 any (loop button, `§_-6V§`) | `BottomBar.recvToggleLoop` (Uj:611). Not relayed. | both |

### 2.8 Diagnostics and debug

| Message (handler) | Args | Senders | Handler behaviour | Runs on |
|---|---|---|---|---|
| `recvPing` (S2:939) | `pings:Array (per slot), seq:Number` | aj:38 `H*` every 5000 ms (`§_-aj§.§_-E9§`, aj:8; started on the host in `roomCreated`, S2:332) | Ping manager `recvPing` (aj:41): store the host's ping table in `players[i].ping`, answer `recvPong(seq, localPlayerIndex)` (aj:52). | C |
| `recvPong` (S2:948) | `seq, index` | aj:52 `C>H` | Ping manager `recvPong` (aj:55): `players[index].ping = getTimer() - sentTimes[seq]` (the send-time array is never trimmed). | H |
| `recvFps` (S2:1237) | `index, fps` | eG:325 `C>H` in `§_-Lm§`, which is never subscribed to anything | Empty handler. Dead. | - |
| `copyLog` (S2:1511) | - | S2:252 (`sendCopyLog`, `§_-BS§`), driven by `startCopyLogSpam` (`§_-ZV§`, 50 ms interval, S2:245-248), never called | Empty handler. Dead. | - |
| `recvMessageDoNothing` (S2:255) | - | S2:261 (`sendDoNothingMessage`, `§_-Jm§`), never called | Empty handler. Dead. | - |

### 2.9 Consistency check

* **Sent but no handler: none.** Every one of the 45 distinct names sent by the 102 call sites exists as
  a public method of `GameSession`.
* **Handler but never sent: `recvMatchStart`** (S2:1188).
* **Senders that never run**: `recvFps` (eG:325, listener never added), `copyLog` (S2:252),
  `recvMessageDoNothing` (S2:261), the debug purchases/`recvMakeRich` in eG:809-849 (no callers),
  `returnToSandbox` (9M:1123) and `respawnAfterReset` (DM:272) (no callers).
* **Over-the-wire attack surface [observation]**: the client object is the whole `GameSession`, so any
  public method name can be invoked by a peer, including `destroy` (S2:1467) and `connectedToHost`. Only
  method names that survived obfuscation can be called by name; obfuscated ones (e.g. `§_-1i§`) only
  under their token name.
* `NetworkEvent` constants (`HOST_DISCONNECTED` = `"hostDisconneced"` (sic), `CONNECTED_TO_HOST`,
  `HOST_REFUSED_CONNECTION`, `CONNECTION_TIMEOUT`, `DATA_RECEIVED`; NE `NetworkEvent.as:8-16`) are never
  referenced; the engine dispatches plain string events instead (NE:129, NE:329, NE:342).

---

## 3. Flows

### 3.1 Join handshake (client B joins host A)

1. **Room discovery (HTTP).** The host registered its RTMFP `nearID` as the room address with
   `updateroominfo.php` task 0 (NE:142-145 -> NE:356-415) and refreshes it every 25000 ms (task 1,
   NE:378, NE:417-485). B's `RoomBrowser.getRoomList` (`§_-9o§`, Mf:139-178) reads `getrooms.php`; the
   password check is purely client-side (`MD5(password + "blah") == PasswordString`, Mf:453-464).
2. **B starts a session.** Join -> `JoinGameEvent(address)` (Mf:281/458) -> `GunGameMain` (eG:484-496)
   destroys any old session, shows the `ConnectingWindow`, and calls `startGameSession(address)`
   (eG:587-614) -> `new GameSession(address, ...)` -> `new NetworkEngine(this, ...)` (S2:77) and
   `startConnection(address)` (S2:90): `farPeerID = A`, client mode, connect to the rendezvous server,
   12 s timeout, start the "connecting" loop sound (`SoundManager.startConnectingLoop`, NE:122).
3. **B connected to the server** (`NetConnection.Connect.Success`, NE:136): `myPeerID = nearID`;
   publish B `"media"` (NE:139); play A `"media"` with the session as client (NE:150-153 -> NE:284-291).
4. **A accepts the subscription** (`onPeerConnect` on A's `"media"`, NE:237-251): if `allowNewConnection()`
   (non-null `players` < `maxPlayers`, NE:265-282) A plays B's `"media"` and returns true; otherwise returns
   false **[runtime]: B's play then fails** -> `NetStream.Play.Failed` -> B closes the connection and
   dispatches `"hostRefusedConnection"` (NE:338-345) -> `GameSession` re-dispatches `"connectionRefused"`
   (S2:569-572) -> "Connection refused. The room may be full." (eG:701-704 -> Mf:426-429).
5. **B sees `Play.Start` on A's media** (NE:316-331, farID set): remembers A in `playingPeerIDs` (`§_-Ll§`),
   clears the timeout, dispatches `"connectionEstablished"` -> "Connection established! Receiving game
   data..." (S2:564-567, eG:696-699, Mf:421-424).
6. **A sees `Play.Start` on B's media** (same handler, host branch, NE:321-325): remembers B, publishes
   `"individual"+B` (NE:323), broadcasts **`recvPrivateStreamID(B)`** on its media (NE:324).
7. **B** (`recvPrivateStreamID`, S2:611-617) recognises its own ID and plays `"individual"+B` from A
   (NE:293-300). (B gets another `Play.Start`/`"connectionEstablished"`, harmless.)
8. **A's individual stream reports `Play.Start`** with description `"Started playing individual<B>"`
   **[runtime]** (no farID on a publish stream) -> A broadcasts **`hostRequestsUsername(B)`** (NE:333-336).
9. **B** (S2:603-609) answers with **`verifyName(userName, B, playerStats, liveKey, machineKey, country)`**
   on its media, which only A plays (S2:619-622).
10. **A** (`verifyName`, S2:624-651): ban check -> **`denyConnection(B)`** (S2:644; B shows the "kicked"
    message and leaves, eG:706-713) or `acceptVerifiedPlayer` (S2:425-453):
    * new `PlayerData` in the first free slot: 300 start currency (`matchData.§_-j1§`), default weapons
      `[WD_P1, §_-3B§]`, `JetpackTutorial`, the free default boots `§_-RA§`, `canEdit = 0`, ping 150;
    * **`connectedToHost(...)`** broadcast on A's media **without** the level (S2:449) - existing
      clients add the newcomer;
    * the same **`connectedToHost(...)`** on `"individual"+B` **with** the level as a ByteArray (S2:450);
    * closes `"individual"+B` (S2:451), prints the join line (S2:452), posts the new player count
      (`updateroominfo.php` task 3, S2:649).
11. **B** (`connectedToHost`, S2:455-484) builds its `GameWorld`, takes over the host's `players` array,
    applies toggles/jukebox, dispatches `"joinedRoomSuccessfully"` (-> `GunGameMain.onJoinedRoomSuccessfully`,
    eG:660-667 hides the browser) and, five physics frames later, `"allfinished"` (S2:338-345 -> eG:616-638
    transition animation).

Host creation is the degenerate case: `startConnection(null)` -> on `Connect.Success` the host registers
the room (except for the "Tutorial" room, NE:142), dispatches `RoomCreatedEvent` (NE:147) ->
`GameSession.roomCreated` (S2:264-336) creates slot 0, the world and the ping manager.

### 3.2 `NetworkEngine.hostDisconnected()` on a client

* **Detection** (`onNetConnectionStatus`, `§_-hz§`, NE:155-180): every `NetStream.Connect.Closed` whose
  farID is still listed in `playingPeerIDs` just removes that entry; only a close for a farID that is no
  longer listed counts as a disconnect. A client lists the host twice (Play.Start on the `"media"` and on
  the `"individual"` receive stream). The host closes the individual stream right after the handshake
  (S2:451), which uses up one entry; when the host really goes away the close of the media stream uses
  up the second, and the next close event for the host (the host's subscription to the client's
  `"media"`) calls `hostDisconnected()` (NE:177). So detection relies on the Flash Player reporting both
  directions **[runtime]**; with a single close event the client would never notice.
* `hostDisconnected()` (NE:224-227) dispatches `HostDisconnectedEvent` (`§_-O6§`, type
  `"hostDisconnected"`) on the engine. The only listener is `GameSession.onHostDisconnected`
  (`§_-X7§`, registered at S2:80, body S2:524-538). `GunGameMain` does not listen for it.
* **UI/state change**: a `MessageBox`-style dialog (`§_-KX§`) "Lost Connection / Lost connection to host /
  Ok" tweens in. Pressing Ok (`onLostConnectionDialogClosed`, `§_-YH§`, S2:540-557) only fades out and
  removes the dialog.
* **Nothing else happens**: the `GameSession`, `GameWorld` and `NetworkEngine` stay alive, the local
  simulation keeps running (remote champions freeze because no more actions arrive), and sends go to a
  stream nobody plays. There is **no host migration** anywhere in the code (no re-election, no
  promotion of `localPlayerIndex`, no reconnect), and the client is **not** returned to the menu. The
  player has to use the bottom bar's "Main Menu" button (`"bottomMainMenuClicked"`, Uj:220 ->
  `GunGameMain.onBottomMainMenuClicked`, eG:644-652, which only shows the main menu); the dead session is
  destroyed when they next join or create a room (`destroyGameSession`, eG:486-489 / eG:505-508 ->
  eG:537-579 -> `GameSession.destroy`, S2:1467-1509).
* The room stays listed until the room server expires it: only a host that leaves through the UI removes
  it (`removeRoomFromDatabase`, `updateroominfo.php` task 2, S2:1477-1480 -> NE:597-624); a closed tab
  just stops the 25 s heartbeat.

### 3.3 A client leaves (host side)

1. The host sees `NetStream.Connect.Closed` for the client. The first close for that client was
   already used up at handshake time (the host closed `"individual"+id`, S2:451), so the next close
   reaches `onPeerDisconnected(farID)` (`§_-MS§`, NE:171-174 -> NE:186-218).
2. `onPeerDisconnected` finds the slot `i >= 1` with `players[i].peerID == farID`, dispatches
   `PlayerDisconnectedEvent(i)` (`§_-6r§`, type `"playerDisconnected"`, NE:194), and closes the
   receive stream and any leftover individual stream of that peer. Later close events for the same peer
   find nothing and are no-ops.
3. `GameSession.onPlayerDisconnected` (`§_-Ug§`, S2:506-511): `handlePlayerLeft(i)` locally (S2:513-522:
   `GameWorld.championLeft` drops a carried flag via `§_-G3§` - which itself sends
   `recvReturnFlag`/`recvDropFlagToPosition` - removes the champion and its projectiles; "left" chat line;
   `players[i] = null`), broadcasts **`handlePlayerLeft(i)`** (S2:509) so every client does the same, and
   posts the new player count (`updateRoomPlayerCount`, task 3, S2:510).
4. Side effect: clients also run `championLeft` -> `§_-G3§`, so each client sends its own
   `recvReturnFlag`/`recvDropFlagToPosition` to the host (9M:400, 9M:405), where the handlers apply them
   again (no relay).
5. Kicks use the same path: `recvKickPlayer` makes the target leave (eG:715-735); its disconnect then
   triggers steps 1-3 on the host. The kicked name/machine key stay in the host's ban lists (S2:739-747)
   for later `verifyName` calls.

### 3.4 Chat

1. Typing Enter -> `BottomBar.sendChatMessage` (`§_-KA§`, Uj:294-310). Lines starting with "/" go to
   `ChatCommands.command` (J0) and never reach the network as chat (commands may send their own
   messages, see 2.2/2.4).
2. Host: `hostProcessChatMessage(0, text)` directly (Uj:302-305). Client: **`recvHostProcessChatMessage(myIndex, text)`**
   to the host (Uj:308), with no local echo.
3. Host `hostProcessChatMessage` (`§_-Kg§`, Uj:361-400): `extractYouTubeID` (`§_-iy§`). Plain text ->
   show it locally (`displayChatMessage`) and broadcast **`recvChatMessageClient(index, text)`** (Uj:397-398).
   YouTube link -> fetch the video title from `googleapis.com/youtube/v3/videos` (Uj:392-394), show
   `<name> title (Play) (Cue)` only on the host, and broadcast `recvChatMessageClient(index, title)`
   (Uj:389). The host can then play it on the jukebox -> `recvJukeBoxSong`.
4. Clients: `recvChatMessageClient` -> `displayChatMessage` (S2:780-787, Uj:402-420). The original
   sender sees its own line only when the broadcast comes back.

### 3.5 Movement and shooting

* **Input**: the `§_-HR§` input controller (created per session with the local index, S2:283/S2:466)
  writes keyboard/mouse state into `players[me].playerInputs`.
* **Tick**: the champion's step function (`§_-65§` in Nz) runs on `ENTER_FRAME` (SWF `frameRate="35"`,
  eG:36) or, when the measured frame rate drops below 33, on the fixed-step clock `"timerFramePhysics"`
  (Kn:19 step = `Math.round(1000/35)` = 29 ms, Kn:49-61). The mode is re-evaluated every 3000 ms
  (Nz:156, Nz:1077-1088, Nz:263-280).
* **Send gate** (`§_-gr§`, Nz:1130-1137): send **`recvChampionActions(myIndex, data)`** (Nz:963-1007) in a
  step when (a) the input set changed since the last send (up/down/left/right/fire/reload/swap,
  `PlayerInputs.§_-Pk§`, PlayerInputs.as:48-55) - except a bare fire-press with a non-continuous weapon,
  which is reported by (b) instead, or (b) a non-continuous weapon fired in this step, or (c) a
  continuous weapon is held and `getTimer() > §_-bh§ + 200` (`§_-aB§`, Nz:22). `§_-bh§` (Nz:112) is
  never assigned, so (c) is true on every step: **while a beam/continuous weapon is held, actions go out
  at the physics rate (~35/s)**. There is no periodic position heartbeat otherwise; a player who holds
  the same keys sends nothing.
* **Payload** (`ChampionActionData`): `upPressed/downPressed/leftPressed/rightPressed`, reload flag
  (`§_-3y§`), weapon-swap flag + slot (`§_-V7§`, `§_-ir§`), mouse x/y (`§_-R0§`, `§_-c7§`, int),
  `fireStart`, aim angle (`§_-BO§`), fire id (`§_-Eo§`), fire-stop (`§_-eb§`), `championX/Y`,
  `championX/YVelocity`, `championTimeSinceLastJump`, `crouching`. Each packet is authoritative for the
  sender's own position (receivers snap to it, Nz `recvActions`).
* **Path**: client -> host (`C>H`); the host applies it (S2:661-691) and relays it to everybody
  (S2:692-695); clients apply it except for their own index. Host's own actions go straight out `H*`.
* **Shots** are simulated on every peer: a non-continuous shot is spawned from `fireStart` + the aim
  angle (`GameWorld.fireFromActionData`, LU:648-653); continuous weapons follow `firePressed`. Spread
  uses a precomputed random table (`§_-7G§`) indexed per projectile so peers agree.
* **Hits are host-authoritative**: only the host listens for projectile/beam hits and computes splash and
  environment damage (LU:763-766, LU:1086-1090, LU:826-830, Nz:800, Nz:1068), then broadcasts
  `recvChampionHit` / `recvAreaHitData` / `recvChampionEnvironmentDamage` and applies them locally.
  Clients still run the collision visuals but never decide damage. Deaths follow from the health each
  peer computes from those messages (`die()` at <= 0).
* **Lag compensation (host only)**: before a beam or projectile collision test the host rewinds every
  champion to the history sample closest to `now - players[shooter].ping / §_-2B§` and restores it
  afterwards (beams/Beam.as:130-139, beams/Beam.as:231; projectiles/§_-4O§.as:296-305,
  projectiles/§_-4O§.as:335; `rewindPosition`/`restorePosition`, Nz:1373-1402). `§_-2B§` is 1
  (beams/Beam.as:16, projectiles/§_-4O§.as:17), so the full round-trip ping from the ping manager is used.
* **Blocks**: every peer subtracts block damage locally, but only the host lets a block reach 0
  (LU:872-881) and broadcasts `recvBlockDestroyed`; it respawns blocks after `blockRespawnTime`
  (default 5000 ms, LU:70; `/blockrespawntime`) with 1000 ms retries (LU:952-958) -> `recvRespawnBlock`.
* **Spawning**: client `recvSpawnRequest(index, team, tileX, tileY)` -> host spawns and broadcasts
  `recvRespawn(index, team, px, py)` (9M:669-699, 9M:749-770); the requesting client spawns its own
  champion only when the echo arrives.

### 3.6 Rates and timers

| What | Value | Where |
|---|---|---|
| SWF frame rate | 35 fps | eG:36 |
| Fixed physics step (fallback clock) | `Math.round(1000/35)` = 29 ms | Kn:19, Kn:49-61 |
| Physics mode re-check | 3000 ms (fixed step when fps < 33) | Nz:156, Nz:1077-1088 |
| `recvChampionActions` | on input change / shot; every step while a continuous weapon fires (dead 200 ms throttle) | Nz:937-1013, Nz:22, Nz:112 |
| Ping broadcast | 5000 ms (`recvPing`) | aj:8, aj:20-39 |
| Connection timeout | 12000 ms, repeating `setInterval` until cleared | NE:64, NE:121 |
| Room heartbeat (HTTP) | 25000 ms (`updateroominfo.php` task 1) | NE:378 |
| Match countdown | 5000 ms (`§_-ES§`) | 9M:39 |
| Reset after match complete | 5000 ms (`§_-XU§`) | 9M:41 |
| Block respawn | 5000 ms default, 1000 ms retry when occupied | LU:70, LU:899-907, LU:952-958 |
| "allfinished" after world creation | 5 physics-clock frames | S2:334, S2:338-345 |
| Debug `copyLog` spam (never started) | 50 ms | S2:245-253 |

---

## Appendix: tokens mentioned in this document

Generated from `flashback/reference/gungame/names-map.json` (see its `evidence` field for the reasoning).

| Token | Readable name | Kind | Confidence | Defined at |
|---|---|---|---|---|
| `§_-19§` | `sendStream` | field | high | §_-hn§/NetworkEngine.as:42 |
| `§_-1i§` | `onRoomSettingButton` | method | high | §_-S2§.as:794 |
| `§_-1p§` | `damageBlock` | method | high | §_-LU§_2.as:852 |
| `§_-2B§` | `lagCompensationDivisor` | field | medium | beams/Beam.as:16, projectiles/§_-4O§.as:17 |
| `§_-2F§` | `createIndividualSendStream` | method | high | §_-hn§/NetworkEngine.as:255 |
| `§_-35§` | `dropFlagToPosition` | method | high | §_-V2§/§_-9M§.as:410 |
| `§_-3B§` | `WD_NoWeapon` | class | high | weapons/§_-3B§.as:7, weapons/§_-3B§.as:72 |
| `§_-3C§` | `computeAreaHits` | method | high | §_-LU§_2.as:989 |
| `§_-3y§` | `reloadTriggered` | field | high | ChampionActionData.as:22 |
| `§_-4O§` | `Projectile` | class | high | projectiles/§_-4O§.as:14, projectiles/§_-4O§.as:99 |
| `§_-4n§` | `sellRefundRatio` | field | high | §_-eG§.as:74 |
| `§_-4r§` | `onCountdownFinished` | method | high | §_-V2§/GameControllerCTF.as:224, §_-V2§/GameControllerDeathmatch.as:83, §_-V2§/GameControllerTeamDeathmatch.as:178 ... (+1 more) |
| `§_-65§` | `stepFrame` | method | medium | projectiles/§_-4O§.as:190, weapons/Weapon.as:87, §_-AH§.as:154 ... (+5 more) |
| `§_-6V§` | `onJukeboxLoopClicked` | method | high | §_-Uj§.as:585 |
| `§_-6r§` | `PlayerDisconnectedEvent` | event | high | §_-hn§/§_-6r§.as:5, §_-hn§/§_-6r§.as:12 |
| `§_-7G§` | `PrecomputedRandomTable` | class | medium | §_-7G§.as:3, §_-7G§.as:27 |
| `§_-8A§` | `debugBuyFlakCannon` | method | medium | §_-eG§.as:809 |
| `§_-8I§` | `completeMatch` | method | high | §_-V2§/§_-9M§.as:1095 |
| `§_-8y§` | `sendVerifyName` | method | high | §_-S2§.as:619 |
| `§_-9D§` | `bannedUserNames` | field | high | §_-S2§.as:54 |
| `§_-9M§` | `GameController` | class | medium | §_-V2§/§_-9M§.as:20, §_-V2§/§_-9M§.as:123 |
| `§_-9i§` | `SaveLevelWindow` | class | high | §_-9i§.as:21, §_-9i§.as:68 |
| `§_-9o§` | `getRoomList` | method | high | §_-hn§/§_-Mf§.as:139 |
| `§_-9r§` | `applyEnvironmentDamage` | method | high | §_-LU§_2.as:629 |
| `§_-An§` | `recvStreams` | field | high | §_-hn§/NetworkEngine.as:44 |
| `§_-B7§` | `startConnection` | method | high | §_-hn§/NetworkEngine.as:89 |
| `§_-BO§` | `aimAngle` | field | high | ChampionActionData.as:34, events/§_-bt§.as:10 |
| `§_-BS§` | `sendCopyLog` | method | high | §_-S2§.as:250 |
| `§_-CO§` | `localMachineKey` | field | high | §_-Zb§/§_-V5§.as:9 |
| `§_-Cd§` | `fireFromActionData` | method | high | §_-LU§_2.as:648 |
| `§_-Ck§` | `playVideoID` | method | medium | JukeBoxData.as:15, §_-I9§.as:110 |
| `§_-E9§` | `pingIntervalMs` | field | high | §_-aj§.as:8 |
| `§_-EN§` | `displayChatMessage` | method | high | §_-Uj§.as:402 |
| `§_-ES§` | `countdownDurationMs` | field | high | §_-V2§/§_-9M§.as:39 |
| `§_-Eo§` | `shotFireID` | field | high | ChampionActionData.as:36 |
| `§_-G3§` | `dropCarriedFlag` | method | high | §_-V2§/§_-9M§.as:391 |
| `§_-G7§` | `applySuicide` | method | high | §_-LU§_2.as:569 |
| `§_-GQ§` | `debugMakePlayerRich` | method | high | §_-eG§.as:837 |
| `§_-HR§` | `LocalInputController` | class | high | §_-HR§.as:7 |
| `§_-I9§` | `YouTubeJukeboxPlayer` | class | high | §_-I9§.as:12, §_-I9§.as:31 |
| `§_-IA§` | `onGameModeSelected` | method | high | §_-S2§.as:1396 |
| `§_-J0§` | `ChatCommands` | class | high | §_-J0§.as:12, §_-J0§.as:17 |
| `§_-Jm§` | `sendDoNothingMessage` | method | high | §_-S2§.as:259 |
| `§_-KA§` | `sendChatMessage` | method | high | §_-Uj§.as:294 |
| `§_-KX§` | `MessageBox` | class | high | §_-bc§/§_-KX§.as:9 |
| `§_-Kg§` | `hostProcessChatMessage` | method | high | §_-Uj§.as:361 |
| `§_-Ki§` | `onWatchEnoughPlayersFrame` | method | high | §_-V2§/§_-9M§.as:228 |
| `§_-Kn§` | `PhysicsTicker` | class | high | §_-Kn§.as:8 |
| `§_-LU§` | `GameWorld` | class | medium | §_-LU§_2.as:23, §_-LU§_2.as:84 |
| `§_-Ll§` | `playingPeerIDs` | field | high | §_-hn§/NetworkEngine.as:68 |
| `§_-Lm§` | `onFpsMeasured` | method | medium | §_-eG§.as:315 |
| `§_-MG§` | `localPlayerIndex` | field | high | §_-S2§.as:28 |
| `§_-MS§` | `onPeerDisconnected` | method | high | §_-hn§/NetworkEngine.as:186 |
| `§_-Mf§` | `RoomBrowser` | class | high | §_-hn§/§_-Mf§.as:25, §_-hn§/§_-Mf§.as:74 |
| `§_-Mq§` | `stopJukebox` | method | high | §_-I9§.as:93 |
| `§_-Nk§` | `refreshTeamSelection` | method | medium | §_-V2§/§_-9M§.as:566 |
| `§_-Ny§` | `closeIndividualSendStream` | method | high | §_-hn§/NetworkEngine.as:302 |
| `§_-Nz§` | `Champion` | class | high | §_-Nz§.as:15, §_-Nz§.as:174 |
| `§_-O6§` | `HostDisconnectedEvent` | event | high | §_-hn§/§_-O6§.as:5, §_-hn§/§_-O6§.as:10 |
| `§_-Ok§` | `editor` | package | high | §_-Ok§/IconObject.as:1, §_-Ok§/§_-3z§.as:1, §_-Ok§/§_-7d§.as:1, ... |
| `§_-PJ§` | `localLiveKey` | field | high | §_-Zb§/§_-V5§.as:11 |
| `§_-PP§` | `CLASS_ALIAS_REGISTERED` | const | high | AreaHitData.as:13, ChampionActionData.as:12, ChampionEnvironmentDamageData.as:13, ... |
| `§_-PQ§` | `startMatch` | method | high | §_-V2§/GameControllerCTF.as:325, §_-V2§/GameControllerDeathmatch.as:224, §_-V2§/GameControllerTeamDeathmatch.as:309 ... (+1 more) |
| `§_-Pk§` | `equalsInputs` | method | high | PlayerInputs.as:48 |
| `§_-Q5§` | `NetDataCodec` | class | medium | §_-Zb§/§_-Q5§.as:8 |
| `§_-R0§` | `aimMouseX` | field | high | ChampionActionData.as:28 |
| `§_-RA§` | `TD_None` | class | medium | boots/TD_Moon.as:31, boots/§_-IY§.as:31, boots/§_-RA§.as:3 ... (+1 more) |
| `§_-S1§` | `acceptVerifiedPlayer` | method | high | §_-S2§.as:425 |
| `§_-S2§` | `GameSession` | class | high | §_-S2§.as:19, §_-S2§.as:58 |
| `§_-SK§` | `initSendStream` | method | high | §_-hn§/NetworkEngine.as:229 |
| `§_-Sa§` | `countdownRunning` | field | medium | §_-V2§/§_-9M§.as:981 |
| `§_-Se§` | `resetAfterMatchComplete` | method | high | §_-V2§/§_-9M§.as:1102 |
| `§_-Tl§` | `JetpackNone` | class | high | §_-Tl§.as:5, §_-Tl§.as:32 |
| `§_-UG§` | `onSignpostEvent` | method | high | §_-LU§_2.as:474 |
| `§_-US§` | `onChampionEnvironmentDamage` | method | high | §_-LU§_2.as:574 |
| `§_-Ug§` | `onPlayerDisconnected` | method | high | §_-S2§.as:506 |
| `§_-Uj§` | `BottomBar` | class | high | §_-Uj§.as:25, §_-Uj§.as:86 |
| `§_-V2§` | `gamemodes` | package | high | §_-V2§/GameControllerCTF.as:1, §_-V2§/GameControllerDeathmatch.as:1, §_-V2§/GameControllerMatchData.as:1 ... (+7 more) |
| `§_-V5§` | `LiveInstanceChecker` | class | medium | §_-Zb§/§_-V5§.as:6 |
| `§_-V7§` | `weaponSwapped` | field | high | ChampionActionData.as:24 |
| `§_-Vk§` | `onKickPlayer` | method | high | §_-S2§.as:737 |
| `§_-X7§` | `onHostDisconnected` | method | high | §_-S2§.as:524 |
| `§_-XU§` | `matchEndResetDelayMs` | field | high | §_-V2§/§_-9M§.as:41 |
| `§_-Xe§` | `canAffordItem` | method | high | §_-S2§.as:1062 |
| `§_-YH§` | `onLostConnectionDialogClosed` | method | high | §_-S2§.as:540 |
| `§_-YJ§` | `PurchaseWindow` | class | high | §_-YJ§.as:18, §_-YJ§.as:69 |
| `§_-ZV§` | `startCopyLogSpam` | method | medium | §_-S2§.as:245 |
| `§_-Zb§` | `gameutils` | package | medium | §_-Zb§/§_-Q5§.as:1, §_-Zb§/§_-Rv§.as:1, §_-Zb§/§_-V5§.as:1, ... |
| `§_-Zj§` | `bannedMachineKeys` | field | high | §_-S2§.as:52 |
| `§_-aB§` | `CONTINUOUS_FIRE_RESEND_MS` | const | medium | §_-Nz§.as:22 |
| `§_-aj§` | `PingManager` | class | high | §_-aj§.as:5 |
| `§_-am§` | `isHost` | field | high | §_-hn§/NetworkEngine.as:52 |
| `§_-ba§` | `setSignpostText` | method | high | §_-LU§_2.as:555 |
| `§_-bh§` | `lastContinuousSendTime` | field | medium | §_-Nz§.as:112 |
| `§_-c7§` | `aimMouseY` | field | high | ChampionActionData.as:30 |
| `§_-dD§` | `onEditorLightingChanged` | method | high | §_-LU§_2.as:248 |
| `§_-di§` | `applyItemPurchase` | method | high | §_-S2§.as:124 |
| `§_-do§` | `updateRoomPlayerCount` | method | high | §_-hn§/NetworkEngine.as:522 |
| `§_-eG§` | `GunGameMain` | class | high | §_-eG§.as:37, §_-eG§.as:156 |
| `§_-eV§` | `damageSourceClass` | field | high | ChampionEnvironmentDamageData.as:17 |
| `§_-eb§` | `fireReleased` | field | high | ChampionActionData.as:38 |
| `§_-gj§` | `LevelEditorHud` | class | high | §_-Ok§/§_-gj§.as:16, §_-Ok§/§_-gj§.as:69 |
| `§_-gr§` | `shouldSendActions` | method | high | §_-Nz§.as:1130 |
| `§_-hQ§` | `onWatchReadyPlayersFrame` | method | high | §_-V2§/§_-9M§.as:256 |
| `§_-hg§` | `isWorldReady` | field | high | §_-S2§.as:46 |
| `§_-hn§` | `network` | package | high | §_-hn§/NetworkEngine.as:1, §_-hn§/NetworkEvent.as:1, §_-hn§/§_-6r§.as:1, ... |
| `§_-hz§` | `onNetConnectionStatus` | method | high | §_-hn§/NetworkEngine.as:132 |
| `§_-iq§` | `applyLevelEdit` | method | high | §_-LU§_2.as:1238 |
| `§_-ir§` | `newWeaponSlot` | field | high | ChampionActionData.as:26 |
| `§_-iy§` | `extractYouTubeID` | method | high | §_-Uj§.as:156 |
| `§_-j1§` | `startingMatchCurrency` | field | high | events/§_-So§.as:14, §_-V2§/GameControllerMatchData.as:33 |
| `§_-jr§` | `onHostEnforcesBan` | method | high | §_-eG§.as:706 |
| `§_-jv§` | `findFreePlayerIndex` | method | high | §_-S2§.as:574 |
| `§_-k8§` | `applyItemSale` | method | high | §_-S2§.as:165 |
| `§_-lu§` | `debugBuyDoomLauncher` | method | medium | §_-eG§.as:823 |
| `§_-mn§` | `players` | field | high | §_-S2§.as:22 |
| `§_-n1§` | `giveFlagToChampion` | method | high | §_-V2§/§_-9M§.as:453 |
