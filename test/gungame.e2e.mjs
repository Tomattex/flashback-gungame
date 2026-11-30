/**
 * Project Gungame end-to-end test: the real SWF in Ruffle, two (then three)
 * isolated browser contexts, multiplayer over Trystero.
 *
 *   npm run build && npm run test:e2e
 *
 * Covers: connect, list a room, join it, chat, movement and shooting, a
 * soak period that must stay free of console errors (phase 4 exit check),
 * and the room host leaving: the backend migrates to the remaining page,
 * which hosts a new room that a fresh player finds and joins.
 *
 * The UI is driven by stage coordinates (850x600, Ruffle scales 1:1).
 * Progress is observed through the page's `?debug` output: flashnet's
 * request log, the RTMFP router log, the backend log on the session host
 * and `window.gungameTraffic` (NetStream messages by handler name).
 * Pages run with `?lite` (low quality) on SwiftShader WebGL: the canvas renderer lacks
 * BitmapData.draw, which the game needs at startup.
 *
 * Env: E2E_URL (default: serve dist/ with `vite preview`), E2E_SOAK_MS
 * (default 300000 = 5 minutes), E2E_HEADED=1 to watch.
 *
 * Needs network access: Trystero signals over public MQTT brokers.
 */
import assert from 'node:assert/strict'
import { spawn } from 'node:child_process'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { chromium } from 'playwright'

const root = join(dirname(fileURLToPath(import.meta.url)), '..')
const SOAK_MS = Number(process.env.E2E_SOAK_MS ?? 300_000)
const room = `e2e-${Date.now().toString(36)}-${Math.random().toString(36).slice(2, 8)}`
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms))
const step = (text) => console.log(`[e2e ${new Date().toISOString().slice(11, 19)}] ${text}`)

/** Console output that is not a game/Ruffle error. */
const ALLOWED = [
  // Never archived (tools/gungame/assets-manifest.json): the room host's music stays silent.
  /ominous_piano_atmosphere80a\.mp3/,
  // Trystero tries several public MQTT brokers; one being down is not ours.
  /WebSocket connection to 'wss?:\/\/[^']*' failed/,
]

// -- server -------------------------------------------------------------------------

let server = null
let baseUrl = process.env.E2E_URL
if (!baseUrl) {
  server = spawn(process.execPath, [join(root, 'node_modules/vite/bin/vite.js'), 'preview', '--port', '4173', '--strictPort'], { cwd: root, stdio: 'pipe' })
  baseUrl = 'http://localhost:4173/'
  await waitFor('vite preview', async () => (await fetch(baseUrl).catch(() => null))?.ok, 30_000)
}
const gameUrl = new URL(`games/gungame/?lite&debug&room=${room}`, baseUrl).href

const browser = await chromium.launch({
  headless: !process.env.E2E_HEADED,
  // Headless Chromium only falls back to software WebGL with --enable-unsafe-swiftshader.
  args: ['--autoplay-policy=no-user-gesture-required', '--mute-audio', '--enable-unsafe-swiftshader'],
})

// -- helpers ------------------------------------------------------------------------

async function waitFor(what, predicate, timeout = 20_000, interval = 250) {
  const start = Date.now()
  for (;;) {
    const value = await predicate()
    if (value) return value
    if (Date.now() - start > timeout) throw new Error(`timed out after ${timeout} ms waiting for ${what}`)
    await sleep(interval)
  }
}

async function openPlayer(name) {
  // An explicit locale: on CI runners navigator.language is not a valid tag, and Ruffle's
  // player constructor (new Intl.Locale(navigator.language)) throws, leaving no load().
  const context = await browser.newContext({ viewport: { width: 850, height: 600 }, locale: 'en-US' })
  const page = await context.newPage()
  const player = { name, context, page, logs: [], errors: [] }
  players.push(player) // before any wait, so a failed load still gets its screenshot and logs
  const error = (text) => player.errors.push(text)
  page.on('console', (message) => {
    const text = message.text()
    player.logs.push(text)
    if (message.type() === 'error' || /%cERROR%c/.test(text)) error(text)
  })
  page.on('pageerror', (exception) => error(`pageerror: ${exception.message}`))
  page.on('requestfailed', (request) => player.logs.push(`[requestfailed] ${request.url()} ${request.failure()?.errorText ?? ''}`))
  await page.goto(gameUrl)
  await waitForLog(player, /Loaded SWF version/, 60_000)
  // Requested right after the login box is up (§_-eG§.as:235).
  await waitForLog(player, /http intercept POST \S*fetchlocationcache\.php/, 30_000)
  await sleep(2000)
  return player
}

/** Index into player.logs to only consider what came after it. */
const mark = (player) => player.logs.length

async function waitForLog(player, pattern, timeout = 20_000, since = 0) {
  return waitFor(`${player.name}: ${pattern}`, () => player.logs.slice(since).find((line) => pattern.test(line)), timeout)
}

const traffic = (player) => player.page.evaluate(() => window.gungameTraffic)

async function waitForTraffic(player, what, read, timeout = 20_000) {
  return waitFor(`${player.name}: ${what}`, async () => read(await traffic(player)) > 0, timeout)
}

const click = async (player, x, y, pause = 600) => {
  await player.page.mouse.click(x, y)
  await sleep(pause)
}

async function guestLogin(player) {
  await click(player, 425, 120) // focus the player (sky above the login box)
  await click(player, 427, 297) // guest name field
  await player.page.keyboard.press('End')
  for (let i = 0; i < 16; i++) await player.page.keyboard.press('Backspace')
  await player.page.keyboard.type(player.name, { delay: 40 })
  await click(player, 497, 357, 2500) // Play!
}

/** Main menu "Join Game" / "Start Game"; both open the room browser, which loads getrooms.php. */
async function openRoomBrowser(player, button) {
  const y = button === 'join' ? 213 : 263
  for (let attempt = 0; attempt < 3; attempt++) {
    const since = mark(player)
    await click(player, 427, y)
    try {
      await waitForLog(player, /http intercept POST \S*getrooms\.php/, 6000, since)
      return
    } catch {}
  }
  throw new Error(`${player.name}: room browser did not open`)
}

async function createRoom(player) {
  await openRoomBrowser(player, 'start')
  const since = mark(player)
  await click(player, 652, 508) // Create
  const line = await waitForLog(player, /\[rtmfp\] connect [0-9a-f]{64}/, 20_000, since)
  await waitForLog(player, /http intercept POST \S*updateroominfo\.php/, 20_000, since)
  return line.match(/connect ([0-9a-f]{64})/)[1]
}

async function joinFirstRoom(player, hostPeerId) {
  await openRoomBrowser(player, 'join')
  const since = mark(player)
  await click(player, 622, 536, 2000) // Refresh: the list may predate the room
  await click(player, 200, 144) // first row
  await click(player, 747, 536) // Join
  const escaped = hostPeerId.replace(/[^0-9a-f]/g, '')
  await waitForLog(player, new RegExp(`\\[rtmfp\\] play [0-9a-f]{64} -> ${escaped} media`), 20_000, since)
  // NetworkEngine's handshake: the client plays "individual<own id>" after recvPrivateStreamID.
  await waitForLog(player, new RegExp(`\\[rtmfp\\] play [0-9a-f]{64} -> ${escaped} individual[0-9a-f]{64}`), 30_000, since)
  // The host sends connectedToHost twice (GameSession.as:451-452): on the broadcast stream
  // without the level, and on the individual stream with it, closing that stream right after.
  // Only the copy with the level gets the client past "Receiving game data...".
  await waitForTraffic(player, 'connectedToHost, both copies', (t) => Number(t.received.connectedToHost >= 2), 30_000)
}

async function chat(player, text) {
  await click(player, 425, 420) // game area (not spawned yet / harmless)
  await player.page.keyboard.press('Enter')
  await sleep(300)
  await player.page.keyboard.type(text, { delay: 30 })
  await player.page.keyboard.press('Enter')
}

async function spawnClient(player) {
  for (let attempt = 0; attempt < 4; attempt++) {
    await click(player, 473, 315, 1500) // Spawn
    if ((await traffic(player)).sent.recvSpawnRequest > 0) return
  }
  throw new Error(`${player.name}: spawn request never sent`)
}

async function check(name, fn) {
  try {
    await fn()
    step(`✔ ${name}`)
  } catch (error) {
    step(`✘ ${name}: ${error.message}`)
    throw error
  }
}

// -- the match ----------------------------------------------------------------------------

const players = []
try {
  step(`room ${room} at ${gameUrl}`)
  const alice = await openPlayer('Alice')
  const bob = await openPlayer('Bob')

  let alicePeer
  await check('connect: guest login and room creation (RTMFP connect + updateroominfo)', async () => {
    await guestLogin(alice)
    alicePeer = await createRoom(alice)
  })

  await check('list & join: the room shows up in the other context and the handshake completes', async () => {
    await guestLogin(bob)
    await joinFirstRoom(bob, alicePeer)
  })

  await check('chat: client -> host (recvHostProcessChatMessage) -> clients (recvChatMessageClient)', async () => {
    await chat(bob, 'hello from e2e')
    await waitForTraffic(alice, 'chat at the host', (t) => t.received.recvHostProcessChatMessage)
    await waitForTraffic(bob, 'chat broadcast', (t) => t.received.recvChatMessageClient)
  })

  await check('spawn: both champions in the world', async () => {
    await click(alice, 473, 315, 1500)
    await spawnClient(bob)
    await waitForTraffic(alice, 'spawn request at the host', (t) => t.received.recvSpawnRequest)
  })

  await check('shooting: a client shot reaches the host (ChampionActionData.fireStart)', async () => {
    await bob.page.mouse.move(425, 200)
    await bob.page.mouse.down()
    await sleep(700)
    await bob.page.mouse.up()
    await waitForTraffic(alice, 'shot at the host', (t) => t.shots.received)
  })

  await check('movement: client movement reaches the host and host movement the client', async () => {
    await bob.page.keyboard.down('KeyD')
    await sleep(400)
    await bob.page.keyboard.up('KeyD')
    await waitForTraffic(alice, 'client movement at the host', (t) => t.moves.received)
    await alice.page.keyboard.down('KeyA')
    await sleep(400)
    await alice.page.keyboard.up('KeyA')
    await waitForTraffic(bob, 'host movement at the client', (t) => t.moves.received)
  })

  await check(`soak: ${Math.round(SOAK_MS / 1000)} s of play without console errors`, async () => {
    const until = Date.now() + SOAK_MS
    let round = 0
    while (Date.now() < until) {
      round++
      for (const player of [alice, bob]) {
        await click(player, 473, 315, 300) // respawn if dead, otherwise a shot
        await player.page.keyboard.down(round % 2 ? 'KeyA' : 'KeyD')
        await sleep(250)
        await player.page.keyboard.up(round % 2 ? 'KeyA' : 'KeyD')
      }
      if (round % 4 === 0) await chat(bob, `still here ${round}`)
      await sleep(Math.min(15_000, Math.max(0, until - Date.now())))
    }
    const counts = await traffic(alice)
    assert.ok(counts.received.recvChampionActions > 0, 'traffic kept flowing')
  })

  await check('host leaves: the backend migrates and the remaining player hosts a new room', async () => {
    const since = mark(bob)
    await alice.context.close()
    players.splice(players.indexOf(alice), 1)
    await waitForLog(bob, /\[gungame\] backend host: \S+ \(us\)/, 60_000, since)
    // The game itself has no room migration: "Lost connection to host" (GameSession.as:525).
    await click(bob, 797, 27, 3000) // HUD "Main Menu"
    const bobPeer = await createRoom(bob)
    await waitForLog(bob, /\[gungame\] \S+ updateroominfo\.php 0 ->/, 20_000, since)

    const carol = await openPlayer('Carol')
    await guestLogin(carol)
    await joinFirstRoom(carol, bobPeer)
  })

  await check('no console errors (apart from the documented ones)', async () => {
    const unexpected = []
    for (const player of [...players, alice]) {
      for (const text of player.errors) {
        if (ALLOWED.some((pattern) => pattern.test(text))) step(`  allowed (${player.name}): ${text.slice(0, 160)}`)
        else unexpected.push(`${player.name}: ${text}`)
      }
    }
    assert.deepEqual(unexpected, [], `unexpected console errors:\n${unexpected.join('\n')}`)
  })
} catch (error) {
  for (const player of players) {
    await player.page.screenshot({ path: join(root, `e2e-${player.name}.png`) }).catch(() => {})
    console.log(`--- last log lines of ${player.name} ---\n${player.logs.slice(-40).join('\n')}`)
    console.log(`--- errors of ${player.name} ---\n${player.errors.slice(-20).join('\n')}`)
    const state = await player.page.evaluate(() => ({
      RufflePlayer: typeof window.RufflePlayer,
      players: document.querySelectorAll('ruffle-player, ruffle-object, ruffle-embed').length,
    })).catch((error) => error.message)
    console.log(`--- page state of ${player.name}: ${JSON.stringify(state)}`)
  }
  console.error(error)
  process.exitCode = 1
} finally {
  await browser.close()
  server?.kill()
}

if (!process.exitCode) console.log('✔ gungame e2e: connect, list, join, chat, movement/shooting, soak, host replacement')
