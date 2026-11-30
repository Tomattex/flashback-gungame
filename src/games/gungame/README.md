# Project Gungame

Chaz Robinson's Project Gungame (multiplayer.gg, game version 149), with its
multiplayer working again: peer-hosted rooms over emulated RTMFP, guest
play and accounts, the room browser, the level vault and clans. The game is
the original SWF (`dumps/gungame/Project_GunGame.original.swf`, byte-identical
to the archived `www.multiplayer.gg/gungame/gungame1q_secure.swf`) with a
minimal patch.

## How it works

```
 Ruffle (Project_GunGame.swf, patched)            this page                         other pages
 ─────────────────────────────────────            ─────────                         ───────────
 NetworkEngine ── flashnet.rtmfp shim ── socket ─► RtmfpRouter ───── Trystero ─────► RtmfpRouter ─► their SWF
   (NetConnection/NetStream)                      (src/flashnet/rtmfp.ts)           (one WebRTC hop per message)
 URLLoader ── http://www.multiplayer.gg/... ────► fetch hook (main.ts)
                                                    ├─ remote/ assets (Wayback Machine)
                                                    ├─ fetchlocationcache, metrics, YouTube, GA: answered locally
                                                    └─ scripts/*.php ── socket ─► GungameBackend on the session host
                                                                                  (game.ts / backend.ts, migrates)
```

- **Rooms** are hosted by the creating player's SWF, as on the original
  servers: clients play the host's `media` stream, the host plays theirs and
  a per-client `individual<farID>` stream (`§_-hn§/NetworkEngine.as`).
  `tools/gungame/build.sh` injects the RTMFP shim and retargets the game's
  `NetConnection`/`NetStream` to it; nothing else in the SWF changes. The
  shim serializes `NetStream.send()` payloads itself because the game's are
  `IExternalizable` and Ruffle's AMF ignores `writeExternal/readExternal`.
- **The backend** (accounts, room list, level vault, clans) is a
  `GameServer` on the Flashback session host. Its state replicates to every
  page and survives the host leaving. Accounts, levels and clans also live in
  the owning browser's `localStorage` (`gungame.vault.v1`) and are re-offered
  to every new host. Passwords are hashed in the page that types them.
- **When a room host leaves**, the game shows "Lost connection to host"
  (`GameSession.onHostDisconnected`); it has no room migration. The backend
  keeps running on the next session host, so anyone can create the next room.
- Protocol details, with citations into the decompiled code:
  `reference/gungame/http-protocol.md` and `reference/gungame/netstream-messages.md`.

## Build

```
npm install
npm run dev                 # http://localhost:5173/games/gungame/
npm test                    # Node: backend protocol, RTMFP routing, migration
npm run build               # static site in dist/ (base "/" unless BASE_PATH is set)
```

Page parameters: `?room=<code>` (private session), `&debug` (request,
router and backend logs; `window.gungameTraffic` message counters),
`&lite` (Ruffle low quality, for slow machines; the canvas renderer cannot run the game, it lacks `BitmapData.draw`).

Rebuilding the patched SWF and the YouTube stand-in (only needed after
changing `tools/gungame/shim/` or `youtube-stub/`; the build is
reproducible, same input gives the same bytes):

```
FFDEC_HOME=/path/to/ffdec tools/gungame/build.sh
```

Needs Java (JDK, for `javac`), Node and an FFDec (JPEXS) distribution with
`ffdec.jar` and `lib/` (tested with 26.6.0). It works from Git Bash on
Windows too.

Re-downloading the recovered assets (Wayback Machine, sha256-checked):
`node tools/gungame/fetch-assets.mjs` (`--check` verifies offline).

The browser end-to-end test (`npm run build && npm run test:e2e`) runs the
real SWF in two/three headless Chromium contexts for about 8 minutes,
including a 5-minute soak. It is wired into `.github/workflows/tests.yml`
to run on GitHub Actions; running it locally is heavy.

## Deploying on a subdomain (HTTPS)

The site is static. Every `http://www.multiplayer.gg/...` request the game
makes is answered inside the page, so serving it over HTTPS causes no mixed
content.

**GitHub Pages** (`.github/workflows/deploy.yml`, runs on pushes to
`main`/`master`):

1. Push the repository to GitHub and set *Settings > Pages > Source* to
   "GitHub Actions".
2. Create `public/CNAME` containing only the subdomain, e.g.
   `gungame.example.com`. With that file the workflow builds with base `/`
   (or set the repository variable `BASE_PATH=/`).
3. At your DNS provider add `gungame  CNAME  <user>.github.io.` (for an
   organization: `<org>.github.io.`). Don't use a wildcard record.
4. In *Settings > Pages* enter the custom domain, wait for the DNS check and
   tick *Enforce HTTPS* (GitHub issues the certificate).

The gallery then lives at `https://gungame.example.com/` and the game at
`https://gungame.example.com/games/gungame/`.

**Other static hosts** (Cloudflare Pages, Netlify, any web server): build
command `npm run build`, output directory `dist`, base `/` (the default).
Point a CNAME for the subdomain at the host and enable its HTTPS.

## TURN

Players connect browser-to-browser with WebRTC. Trystero uses public STUN
servers, which is enough for most home networks, but two players behind
symmetric NATs (some mobile carriers, corporate or university networks)
cannot connect directly; they need a TURN relay. Symptoms: the other player
never appears in the session, or joining a listed room times out.

Configure one at build time - in GitHub Actions as repository variables
`TURN_URLS` (comma-separated, e.g. `turns:turn.example.com:443?transport=tcp`)
and `TURN_USERNAME`, and the secret `TURN_CREDENTIAL`; locally as
`VITE_TURN_URLS`, `VITE_TURN_USERNAME`, `VITE_TURN_CREDENTIAL`. The
credentials end up in the public JavaScript, so use a TURN service with
restricted or short-lived credentials, or your own coturn with quotas.

## Known limitations

- `ominous_piano_atmosphere80a.mp3` (the room host's in-room music) was never
  archived; it stays silent and its failed sound load is the one expected
  Ruffle error. Tileset and sprite URLs in the code are dead code.
- The YouTube jukebox cannot play (YouTube's AS3 player is retired): a
  stand-in answers its API and every video "ends" right away.
- No geo-IP: distances show 0 km and the flag comes from the browser locale.
- Login works with user names only (e-mail addresses are not stored).
- Rooms end with their host (as in the original game); the room list,
  accounts, levels and clans survive.
- Trust: the backend runs in one player's browser and room hosts are
  authoritative, as they always were; there is no cheat protection.
- Signalling depends on Trystero's public MQTT brokers.
