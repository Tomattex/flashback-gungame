/** RTMFP routing, backend and migration integration test for Project Gungame. */
import assert from 'node:assert/strict'

if (typeof globalThis.CloseEvent === 'undefined') {
  globalThis.CloseEvent = class CloseEvent extends Event {
    constructor(type, init = {}) {
      super(type)
      this.code = init.code ?? 0
      this.reason = init.reason ?? ''
      this.wasClean = init.wasClean ?? false
    }
  }
}

const { VirtualNetwork, BaseBridge, createSession, RtmfpRouter, peerIdOwner } = await import('../src/flashnet/index.ts')
const { gungame, RTMFP_ENDPOINT, BACKEND_ENDPOINT } = await import('../src/games/gungame/game.ts')
const { SK, CLAN_COST, GungameBackend, passwordHash } = await import('../src/games/gungame/backend.ts')
const { md5 } = await import('../src/games/tiny-tanks/md5.ts')
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms))

class HubBridge extends BaseBridge {
  constructor(id, hub) { super(id); this.hub = hub }
  send(peerId, data) {
    const target = this.hub.get(peerId)
    if (target) queueMicrotask(() => target._deliver(this.selfId, data))
  }
  _deliver(from, data) { this.received(from, data) }
  _join(id) { this.peerJoined(id) }
  _left(id) { this.peerLeft(id) }
  onClose() {}
}

const hub = new Map()
const joinHub = (id) => {
  const bridge = new HubBridge(id, hub)
  for (const other of hub.values()) { other._join(id); bridge._join(other.selfId) }
  hub.set(id, bridge)
  return bridge
}
const crashHub = (id) => {
  const bridge = hub.get(id)
  if (bridge) bridge.hub = new Map()
  hub.delete(id)
  for (const other of hub.values()) other._left(id)
}

const start = async (id) => {
  const net = new VirtualNetwork()
  const session = await createSession(gungame(), { net, bridge: joinHub(id), settleMs: 40, snapshotMs: 20, closeBridgeOnLeave: false })
  const router = new RtmfpRouter({ net, bridge: session.bridge, endpoint: RTMFP_ENDPOINT })
  return { id, net, session, router }
}
const stop = (page) => {
  page.router.dispose()
  page.session.leave()
  page.net.dispose()
}

const proxyFor = ({ session }, endpoint) => {
  const proxy = session.ruffleConfig().socketProxy.find(({ host, port }) => `${host}:${port}` === endpoint)
  assert.ok(proxy, `proxy for ${endpoint}`)
  return proxy.proxyUrl
}

// -- RTMFP: the shim's frame protocol (tools/gungame/shim/flashnet/rtmfp/NetConnection.as) --

const OP = { HELLO: 1, PUBLISH: 2, PLAY: 3, CLOSE_STREAM: 4, SEND: 5, PEER_RESPONSE: 6, CLOSE_PEER: 7 }
const EV = { 101: 'connected', 102: 'peer-connect', 103: 'play-start', 104: 'play-failed', 105: 'message', 106: 'peer-closed', 107: 'play-closed', 108: 'publish-start', 109: 'peer-accepted' }

/** A fake SWF NetConnection: speaks the shim's frames over the virtual socket. */
const swf = async (page) => {
  const ws = new WebSocket(proxyFor(page, RTMFP_ENDPOINT))
  ws.binaryType = 'arraybuffer'
  const events = []
  let buffer = new Uint8Array(0)
  ws.onmessage = (event) => {
    const chunk = new Uint8Array(event.data)
    const merged = new Uint8Array(buffer.length + chunk.length)
    merged.set(buffer)
    merged.set(chunk, buffer.length)
    buffer = merged
    while (buffer.length >= 4) {
      const length = new DataView(buffer.buffer, buffer.byteOffset).getUint32(0)
      if (buffer.length < 4 + length) break
      const frame = buffer.slice(4, 4 + length)
      buffer = buffer.slice(4 + length)
      const view = new DataView(frame.buffer)
      let pos = 1
      const u32 = () => ((pos += 4), view.getUint32(pos - 4))
      const utf = () => {
        const n = view.getUint16(pos)
        pos += 2 + n
        return new TextDecoder().decode(frame.subarray(pos - n, pos))
      }
      const type = EV[frame[0]]
      if (type === 'connected') events.push({ type, peerId: utf() })
      else if (type === 'peer-connect') events.push({ type, sid: u32(), subId: u32(), farID: utf() })
      else if (type === 'message') events.push({ type, sid: u32(), payload: new TextDecoder().decode(frame.subarray(pos)) })
      else if (type === 'peer-accepted') events.push({ type, sid: u32(), subId: u32() })
      else events.push({ type, id: u32() })
    }
  }
  await new Promise((resolve) => (ws.onopen = resolve))
  const send = (opcode, ...fields) => {
    const parts = [Uint8Array.of(opcode)]
    for (const field of fields) {
      if (typeof field === 'string') {
        const bytes = new TextEncoder().encode(field)
        parts.push(Uint8Array.of(bytes.length >> 8, bytes.length & 255), bytes)
      } else if (field instanceof Uint8Array) parts.push(field)
      else if (field === true || field === false) parts.push(Uint8Array.of(field ? 1 : 0))
      else {
        const bytes = new Uint8Array(4)
        new DataView(bytes.buffer).setUint32(0, field)
        parts.push(bytes)
      }
    }
    const length = parts.reduce((sum, part) => sum + part.length, 0)
    const out = new Uint8Array(4 + length)
    new DataView(out.buffer).setUint32(0, length)
    let offset = 4
    for (const part of parts) {
      out.set(part, offset)
      offset += part.length
    }
    ws.send(out.buffer)
  }
  const client = {
    events,
    send,
    message: (sid, text) => send(OP.SEND, sid, new TextEncoder().encode(text)),
    close: () => ws.close(),
    all: (type) => events.filter((event) => event.type === type),
    last: (type) => events.filter((event) => event.type === type).at(-1),
    count: (type) => events.filter((event) => event.type === type).length,
    connect: async () => {
      // NetworkEngine.§_-B7§: nc.connect("rtmfp://pggpackets.multiplayer.gg/")
      send(OP.HELLO, 'rtmfp://pggpackets.multiplayer.gg/')
      await sleep(40)
      client.peerId = client.last('connected').peerId
      // NetworkEngine.§_-SK§ on NetConnection.Connect.Success: publish "media"
      send(OP.PUBLISH, 1, 'media')
      await sleep(20)
      return client
    },
  }
  return client
}

/**
 * The join handshake as NetworkEngine drives it (stream ids are the shim's
 * per-connection counters):
 *  client: play(host, "media")                                   [§_-h2§]
 *  host:   onPeerConnect -> allowNewConnection -> play(client, "media"), accept
 *  client: onPeerConnect -> accept (host plays our "media")
 *  host:   Play.Start(farID=client) -> publish "individual<client>",
 *          media.send("recvPrivateStreamID", client)            [§_-3J§, §_-2F§]
 *  client: play(host, "individual<client>")       [listenToIndividualStream]
 *  host:   publisher Play.Start "Started playing individual<client>."
 *          -> media.send("hostRequestsUsername", client)
 */
const join = async (host, client, { clientPlaySid, hostPlaySid, individualSid, clientIndividualSid }) => {
  client.send(OP.PLAY, clientPlaySid, host.peerId, 'media')
  await sleep(40)
  const offer = host.all('peer-connect').find((event) => event.farID === client.peerId && event.sid === 1)
  assert.ok(offer, 'host offered the client as subscriber of "media"')
  host.send(OP.PLAY, hostPlaySid, client.peerId, 'media')
  host.send(OP.PEER_RESPONSE, offer.subId, true)
  await sleep(40)
  const back = client.all('peer-connect').find((event) => event.farID === host.peerId)
  assert.ok(back, 'client offered the host as subscriber of its "media"')
  client.send(OP.PEER_RESPONSE, back.subId, true)
  await sleep(40)
  assert.ok(client.all('play-start').some((event) => event.id === clientPlaySid), 'client plays host media')
  assert.ok(host.all('play-start').some((event) => event.id === hostPlaySid), 'host plays client media')
  host.send(OP.PUBLISH, individualSid, `individual${client.peerId}`)
  host.message(1, `recvPrivateStreamID:${client.peerId}`)
  await sleep(40)
  assert.equal(client.last('message').payload, `recvPrivateStreamID:${client.peerId}`)
  client.send(OP.PLAY, clientIndividualSid, host.peerId, `individual${client.peerId}`)
  await sleep(40)
  const individual = host.all('peer-connect').find((event) => event.sid === individualSid)
  assert.equal(individual.farID, client.peerId)
  host.send(OP.PEER_RESPONSE, individual.subId, true)
  await sleep(40)
  // The shim turns this into Play.Start "Started playing individual<farID>." on the publisher.
  assert.ok(host.all('peer-accepted').some((event) => event.sid === individualSid && event.subId === individual.subId))
  assert.ok(client.all('play-start').some((event) => event.id === clientIndividualSid))
}

const A = await start('aaa')
const B = await start('bbb')
const C = await start('ccc')
await sleep(80)

// -- backend over the virtual socket (scripts/*.php) -----------------------------------

const backend = async (page) => {
  const ws = new WebSocket(proxyFor(page, BACKEND_ENDPOINT))
  ws.binaryType = 'arraybuffer'
  let buffer = ''
  let nextId = 1
  const pending = new Map()
  const vaults = []
  ws.onmessage = (event) => {
    buffer += new TextDecoder().decode(new Uint8Array(event.data))
    let end
    while ((end = buffer.indexOf('\0')) !== -1) {
      const message = JSON.parse(buffer.slice(0, end))
      buffer = buffer.slice(end + 1)
      if (message.t === 'php') pending.get(message.id)?.(message.body)
      if (message.t === 'vault') vaults.push(message.vault)
    }
  }
  await new Promise((resolve) => (ws.onopen = resolve))
  const send = (message) => ws.send(new TextEncoder().encode(JSON.stringify(message) + '\0'))
  return {
    vaults,
    hello: (vault = {}) => send({ t: 'hello', vault }),
    php: (script, params) =>
      new Promise((resolve) => {
        const id = nextId++
        pending.set(id, resolve)
        send({ t: 'php', id, script, params })
      }),
  }
}

const vars = (body) => Object.fromEntries(new URLSearchParams(body))
/** checkServerReponseHash (§_-hn§/§_-Mf§.as:180-194): md5(body minus its last pair + key) == entirehash. */
const verified = (body) => {
  const pairs = body.split('&')
  assert.match(pairs.pop(), /^entirehash=[0-9a-f]{32}$/, `entirehash is the last pair: ${body}`)
  // The key BeamEvent.§_-WP§ writes into ChazTools.SK at startup (events/§_-LA§.as:49-54).
  assert.equal(md5(pairs.join('&') + '4202016k'), vars(body).entirehash, `signed response: ${body}`)
  return vars(body)
}
assert.equal(SK, '4202016k')
assert.equal(md5('The quick brown fox jumps over the lazy dog'), '9e107d9d372bb6826bd81d3542a419d6')

const pw = passwordHash('pw')
const pc = passwordHash('pc')
const stats = { xp: '50', level: '2', prestige: '0', currentsetup: '1,2,3,4,5,6,7,8,9,10,11,12,13,14', tempitems: 'AK47%Shotgun1%', primarycurrency: '1', minsplayed: '3', survivalscore: '120', totalxp: '50', hashstring: 'unchecked' }

assert.equal(A.session.isHost, true)
const phpA = await backend(A)
const phpB = await backend(B)
const phpC = await backend(C)
for (const client of [phpA, phpB, phpC]) client.hello()

// account6.php: register (task 2), login (task 1, signed), save (task 3), energy (task 4)
let reply = vars(await phpB.php('account6.php', { task: '2', username: 'Alice', email: 'a@example.com', password: pw, ...stats }))
assert.equal(reply.code, 'register_success')
assert.equal(reply.username, 'Alice')
const aliceId = Number(reply.userid)
assert.ok(aliceId > 0)
assert.equal(vars(await phpC.php('account6.php', { task: '2', username: 'alice', password: pw })).code, 'username_taken', 'names are case-insensitive')
assert.equal(vars(await phpC.php('account6.php', { task: '2', username: 'Bob (guest)', password: pw })).code, 'username_invalid')
assert.equal(vars(await phpC.php('account6.php', { task: '2', username: 'Carol', password: '' })).code, 'data_incomplete')
reply = vars(await phpC.php('account6.php', { task: '2', username: 'Carol', password: pc }))
const carolId = Number(reply.userid)

assert.equal(verified(await phpC.php('account6.php', { task: '1', usernameoremail: 'Nobody', password: pw })).code, 'username_not_found')
assert.equal(verified(await phpC.php('account6.php', { task: '1', usernameoremail: 'Alice', password: passwordHash('nope') })).code, 'password_incorrect')
let login = verified(await phpB.php('account6.php', { task: '1', usernameoremail: 'ALICE', password: pw }))
assert.equal(login.code, 'login_success')
assert.equal(Number(login.id), aliceId)
assert.equal(login.username, 'Alice')
assert.equal(login.level, '2')
assert.equal(login.currentsetup, stats.currentsetup)
assert.deepEqual([login.tc, login.ti0, login.ti1], ['2', 'AK47', 'Shotgun1'])
assert.equal(login.clanemblem, '', 'clanemblem is required even without a clan')
assert.equal(login.todaysmaxxp, '1550', 'daily XP window = totalxp at day start + 1500')
assert.ok(Number(login.secondstoreset) > 0 && Number(login.secondstoreset) <= 86400)

const save = (extra) => phpB.php('account6.php', { task: '3', userid: String(aliceId), password: pw, ...stats, xp: '80', secondarycurrency: '1500', survivalscore: '300', xpforclan: '0', ...extra })
assert.equal(vars(await save({ password: passwordHash('nope'), xp: '9999' })).code, 'password_incorrect')
assert.equal(vars(await save()).code, 'success')
login = verified(await phpB.php('account6.php', { task: '1', usernameoremail: 'Alice', password: pw }))
assert.deepEqual([login.xp, login.secondarycurrency], ['80', '1500'])
assert.equal(vars(await phpB.php('account6.php', { task: '4', userid: String(aliceId), username: 'Alice', password: pw })).code, 'success')

// updateroominfo.php (NetworkEngine.as) + getrooms.php (signed)
const room = (task, address, extra = {}) => ({ taskstring: String(task), addressstring: address, basePasswordString: '77564898', ...extra })
const create = { roomnamestring: "Bob's game", passwordstring: md5('secret' + 'blah'), maxplayersstring: '8', versionstring: '149', pvpon: '1', editon: '1', gamemode: 'Sandbox', latitude: '0', longitude: '0', country: 'AR', userid: '0' }
await phpB.php('updateroominfo.php', room(0, 'roomB', create))
await phpB.php('updateroominfo.php', room(0, 'roomB', create)) // Ruffle runs the double load twice
await phpA.php('updateroominfo.php', room(0, 'roomA', { ...create, roomnamestring: 'A game!', passwordstring: '' }))
await phpA.php('updateroominfo.php', room(0, 'roomX', { ...create, roomnamestring: 'gone soon' }))
await phpA.php('updateroominfo.php', room(0, 'roomOld', { ...create, versionstring: '148' }))
await phpA.php('updateroominfo.php', room(2, 'roomX'))
await phpB.php('updateroominfo.php', room(3, 'roomB', { howmanyplayers: '3' }))
await phpB.php('updateroominfo.php', room(5, 'roomB', { pvpon: '0', editon: '1', gamemode: 'CTF' }))
await phpB.php('updateroominfo.php', room(1, 'roomB', { ping: '120' }))
await phpA.php('updateroominfo.php', room(1, 'tutorial-never-registered', { ping: '5' }))
let rooms = verified(await phpC.php('getrooms.php', { basePasswordString: '77564898', version: '149' }))
assert.equal(rooms.cant, '2', 'one entry per address, deleted and other-version rooms hidden')
const roomB = ['0', '1'].find((i) => rooms[`address${i}`] === 'roomB')
assert.equal(rooms[`roomname${roomB}`], "Bob's game")
assert.deepEqual([rooms[`players${roomB}`], rooms[`maxplayers${roomB}`], rooms[`pvp${roomB}`], rooms[`gamemode${roomB}`], rooms[`ping${roomB}`]], ['3', '8', '0', 'CTF', '120'])
// Joining checks MD5(typed + "blah") against password<i> (§_-hn§/§_-Mf§.as:453-464).
assert.equal(rooms[`password${roomB}`], md5('secretblah'))

// maps3.php: upload, update, list, search, download, favourite
reply = vars(await phpB.php('maps3.php', { task: '1', userid: String(aliceId), password: pw, mapname: 'My%20Map', description: 'A%20level', mapdata: 'abcd', thumbdata: '', authoridlist: String(aliceId), publicmap: '1', opensource: '0' }))
assert.equal(reply.code, 'newmap_success')
const mapId = reply.mapid
assert.equal(vars(await phpC.php('maps3.php', { task: '1', userid: String(carolId), password: pw, mapname: 'x', mapdata: 'ff' })).code, 'login_failed')
assert.equal(vars(await phpB.php('maps3.php', { task: '1', userid: String(aliceId), password: pw, mapid: mapId, mapname: 'My%20Map', mapdata: 'abcdef', authoridlist: String(aliceId), publicmap: '1' })).code, 'updatemap_success')
const list = vars(await phpC.php('maps3.php', { task: '2', sorton: '0', startingfrom: '0', noresults: '20', searchstring: '', searchfield: '', searchtype: 'featured', userid: String(carolId) }))
assert.equal(list.cant, '1')
assert.deepEqual([list.mapid0, list.mapname0, list.authors0, list.thumbdata0], [mapId, 'My%20Map', 'Alice', ''])
assert.equal(vars(await phpC.php('maps3.php', { task: '2', sorton: '0', searchstring: 'ali', searchfield: 'author', searchtype: 'all' })).cant, '1')
assert.equal(vars(await phpC.php('maps3.php', { task: '2', sorton: '0', searchstring: 'zzz', searchfield: 'name', searchtype: 'all' })).cant, '0')
const map = vars(await phpC.php('maps3.php', { task: '3', mapid: mapId }))
assert.deepEqual([map.data, map.mapname, map.authors, map.authorids, map.publicmap], ['abcdef', 'My%20Map', 'Alice', String(aliceId), '1'])
assert.equal(vars(await phpC.php('maps3.php', { task: '4', mapid: mapId, userid: String(carolId), password: pc })).code, 'success')
assert.equal(vars(await phpC.php('maps3.php', { task: '2', sorton: '3', searchtype: 'featured' })).faves0, '1')
assert.equal(vars(await phpC.php('maps3.php', { task: '2', sorton: '0', searchtype: 'favourites', userid: String(carolId) })).cant, '1')

// clans.php
const clan = (client, id, password, task, extra = {}) => client.php('clans.php', { task: String(task), userid: String(id), userpassword: password, ignorethis: '1', ...extra }).then(vars)
assert.equal((await clan(phpC, carolId, pc, 1, { clanname: 'Rich', clantag: 'RCH', clanemblemdata: '' })).code, 'insufficient_funds', `a clan costs ${CLAN_COST} gold`)
assert.equal((await clan(phpC, carolId, pw, 14)).code, 'login_failed')
reply = await clan(phpB, aliceId, pw, 1, { clanname: 'Gunners', clantag: 'GUN', clanemblemdata: '0a0b' })
assert.deepEqual([reply.code, reply.newsecondarybalance], ['success', '500'])
assert.equal((await clan(phpB, aliceId, pw, 1, { clanname: 'Other', clantag: 'OTH' })).code, 'already_in_a_clan')
let mine = await clan(phpB, aliceId, pw, 14)
assert.deepEqual([mine.inclan, mine.clanname, mine.clantag, mine.clanourrank, mine.clanemblemdata, mine.topclancount], ['yes', 'Gunners', 'GUN', '2', '0a0b', '1'])
const clanId = mine.clanid
assert.equal((await clan(phpB, aliceId, pw, 3, { clanid: clanId, invitename: 'Nobody' })).code, 'user_not_found')
assert.equal((await clan(phpB, aliceId, pw, 3, { clanid: clanId, invitename: 'carol' })).code, 'success')
mine = await clan(phpC, carolId, pc, 14)
assert.deepEqual([mine.inclan, mine.invcount, mine.inviteclanid0, mine.inviteclanname0], ['no', '1', clanId, 'Gunners'])
assert.equal((await clan(phpC, carolId, pc, 4, { clanid: clanId })).code, 'success')
assert.equal((await clan(phpC, carolId, pc, 5, { clanid: clanId, userleavingclanid: String(aliceId) })).code, 'insufficient_privileges', 'members cannot kick')
assert.equal((await clan(phpB, aliceId, pw, 12, { clanid: clanId, useridbeingmodified: String(carolId), newrank: '1' })).code, 'success')
const members = await clan(phpC, carolId, pc, 17, { clanid: clanId })
assert.equal(members.membercount, '2')
assert.deepEqual([members.membername0, members.memberrank0, members.membername1, members.memberrank1], ['Alice', '2', 'Carol', '1'])
// Clan wall: a reply must come after its parent (§_-7V§/§_-97§.as:253-267).
assert.equal((await clan(phpB, aliceId, pw, 19, { clanid: clanId, clanreplyid: '0', clanmessage: 'first' })).code, 'success')
let wall = await clan(phpC, carolId, pc, 18, { clanid: clanId })
await clan(phpC, carolId, pc, 19, { clanid: clanId, clanreplyid: wall.messageid0, clanmessage: 'a reply' })
await clan(phpB, aliceId, pw, 19, { clanid: clanId, clanreplyid: '0', clanmessage: 'second' })
wall = await clan(phpC, carolId, pc, 18, { clanid: clanId })
assert.equal(wall.messagecount, '3')
const seen = new Set(['0'])
for (let i = 0; i < 3; i++) {
  assert.ok(seen.has(wall[`messagereplyto${i}`]), 'parent listed before its reply')
  seen.add(wall[`messageid${i}`])
  assert.match(wall[`messagedatetime${i}`], /^\d{4}-\d\d-\d\d \d\d:\d\d:\d\d$/)
}
assert.match(wall.now, /^\d{4}-\d\d-\d\d \d\d:\d\d:\d\d$/)
// Clan XP from account saves: level L needs ((L+1)*15)^2 (§_-7V§/§_-Ih§.as:96-99).
await save({ xpforclan: '1000' })
mine = await clan(phpB, aliceId, pw, 14)
assert.deepEqual([mine.clanlevel, mine.clanxp], ['1', String(1000 - 225)])
assert.equal((await clan(phpC, carolId, pc, 20, { topclansstartingfrom: '0', topclanscount: '9' })).topclanname0, 'Gunners')
login = verified(await phpB.php('account6.php', { task: '1', usernameoremail: 'Alice', password: pw }))
assert.deepEqual([login.clanname, login.clantag, login.clanid, login.clanemblem], ['Gunners', 'GUN', clanId, '0a0b'])

// Weekly survival board (cant = entries + 1, ui/SurvivalScoreBox.as:88-106) and the player graph.
assert.deepEqual(vars(await phpC.php('weeksurvivalscores.txt', {})), { username1: 'Alice', score1: '300', cant: '2' })
assert.ok(Number(vars(await phpC.php('getplayercounthistory.php', {})).cant) >= 1)

// The browser that registered/logged in keeps Alice; others don't.
await sleep(300)
const aliceVault = phpB.vaults.at(-1)
assert.ok(aliceVault?.accounts.some((account) => account.name === 'Alice'), 'owner gets its vault exported')
assert.ok(aliceVault.maps.some((entry) => String(entry.id) === mapId) && aliceVault.clans.some((entry) => String(entry.id) === clanId))
assert.ok(!aliceVault.accounts.some((account) => account.name === 'Carol'))
assert.ok(!phpC.vaults.at(-1)?.accounts.some((account) => account.name === 'Alice'))

console.log('✔ gungame: accounts (signed), rooms, level vault, clans, boards, vaults')

const host = await (await swf(A)).connect()
const alice = await (await swf(B)).connect()
const carol = await (await swf(C)).connect()
assert.match(host.peerId, /^[0-9a-f]{64}$/, 'Cirrus-style 64 hex char peer IDs (NetworkEngine reads substr(26, 64))')
assert.equal(peerIdOwner(host.peerId), 'aaa')
assert.equal(host.last('publish-start').id, 1)

await join(host, alice, { clientPlaySid: 2, hostPlaySid: 2, individualSid: 3, clientIndividualSid: 3 })
await join(host, carol, { clientPlaySid: 2, hostPlaySid: 4, individualSid: 5, clientIndividualSid: 3 })

// Media is a broadcast to every subscriber; individual streams reach one client.
const before = { alice: alice.count('message'), carol: carol.count('message') }
host.message(1, 'recvChatMessageClient:hello all')
host.message(3, 'recvKickPlayer:alice only')
await sleep(40)
assert.equal(alice.count('message'), before.alice + 2)
assert.equal(carol.count('message'), before.carol + 1)
assert.deepEqual(carol.last('message'), { type: 'message', sid: 2, payload: 'recvChatMessageClient:hello all' })
assert.deepEqual(alice.last('message'), { type: 'message', sid: 3, payload: 'recvKickPlayer:alice only' })

// Client -> host goes over the client's own "media", which only the host plays.
alice.message(1, 'recvChampionActions:alice moves')
carol.message(1, 'recvHostProcessChatMessage:hi')
await sleep(40)
const hostMessages = host.all('message').map((event) => `${event.sid}:${event.payload}`)
assert.ok(hostMessages.includes('2:recvChampionActions:alice moves'))
assert.ok(hostMessages.includes('4:recvHostProcessChatMessage:hi'))
assert.ok(!carol.all('message').some((event) => event.payload.includes('alice moves')), 'clients never see each other directly')

// A full room: onPeerConnect returns false (allowNewConnection) -> NetStream.Play.Failed
// on the client, which NetworkEngine turns into "hostRefusedConnection".
const D = await start('ddd')
await sleep(80)
const late = await (await swf(D)).connect()
late.send(OP.PLAY, 2, host.peerId, 'media')
await sleep(40)
host.send(OP.PEER_RESPONSE, host.last('peer-connect').subId, false)
await sleep(40)
assert.equal(late.last('play-failed').id, 2)
late.close()
stop(D)

// Alice quits (NetworkEngine.destroy -> nc.close()). The host sees one
// NetStream.Connect.Closed per stream shared with her: her two subscriptions
// (media, individual) and its own play of her media. §_-hz§ swallows the
// first per farID (it was pushed once on Play.Start) and reports the player
// gone (§_-MS§) on the next.
const closedBefore = host.count('peer-closed') + host.count('play-closed')
alice.close()
await sleep(60)
assert.equal(host.count('peer-closed') + host.count('play-closed') - closedBefore, 3)
assert.equal(host.last('play-closed').id, 2)
assert.equal(carol.count('play-closed'), 0, 'other clients are unaffected')

// The host's page dies: the client gets Connect.Closed for both of its plays
// and for the host's subscription -> hostDisconnected() on the second one.
crashHub('aaa')
await sleep(60)
assert.deepEqual(carol.all('play-closed').map((event) => event.id).sort(), [2, 3])
assert.equal(carol.count('peer-closed'), 1)
stop(A)

console.log('✔ gungame: RTMFP media/individual streams, refusal, leave & host loss')

// -- migration: the backend host's page (A) died ------------------------------------------

await sleep(300)
assert.equal(B.session.isHost, true)
assert.equal(verified(await phpB.php('account6.php', { task: '1', usernameoremail: 'Alice', password: pw })).code, 'login_success', 'accounts survive')
rooms = verified(await phpC.php('getrooms.php', { version: '149' }))
assert.deepEqual([rooms.cant, rooms.address0, rooms.players0], ['1', 'roomB', '3'], "the departed host's room is gone, the others keep their state")
assert.equal(vars(await phpC.php('maps3.php', { task: '2', sorton: '0', searchtype: 'all' })).cant, '1', 'level vault survives')
assert.equal((await clan(phpC, carolId, pc, 9, { clanid: clanId })).membercount, '2', 'clans survive')
// A room host keeps heartbeating against the new backend.
await phpB.php('updateroominfo.php', room(1, 'roomB', { ping: '90' }))
assert.equal(verified(await phpC.php('getrooms.php', { version: '149' })).ping0, '90')

// A split-brain winner without the state is healed by the browsers' vaults.
const fresh = new GungameBackend()
assert.equal(fresh.importVault(aliceVault), true)
assert.equal(verified(fresh.handle('account6.php', { task: '1', usernameoremail: 'Alice', password: pw }, 'x').body).clanname, 'Gunners')
assert.equal(fresh.importVault({ accounts: [{ ...aliceVault.accounts[0], pwhash: 'impostor', updated: 999 }] }), false, 'an account with another password is not overwritten')

console.log('✔ gungame: backend migration & vault healing')

for (const page of [B, C]) stop(page)

// -- traffic counters (?debug): handler names and ChampionActionData flags -------------------

const { createTraffic, recordMessage } = await import('../src/games/gungame/traffic.ts')
const shimMessage = (name, id, flags) => {
  const text = (value) => {
    const bytes = new TextEncoder().encode(value)
    return [0, 0, bytes.length >> 8, bytes.length & 255, ...bytes]
  }
  const body = [7, 0, 0, 0, 3, 6, ...text(name), 4, 0, 0, 0, id, 9, ...text('ChampionActionData'), flags >> 8, flags & 255, 0, 0]
  return Uint8Array.from(body)
}
const traffic = createTraffic()
// boolArrayToInt([up, down, left, right, reload, swap, bigAim, fireStart, fireReleased]) = 0b1 000100010
assert.equal(recordMessage(traffic, shimMessage('recvChampionActions', 1, 0b1000100010), 'received'), 'recvChampionActions')
recordMessage(traffic, shimMessage('recvChampionActions', 1, 0b1000000000), 'received')
recordMessage(traffic, shimMessage('recvHostProcessChatMessage', 2, 0), 'sent')
assert.equal(recordMessage(traffic, Uint8Array.of(1, 2, 3), 'sent'), null)
assert.deepEqual(traffic, { sent: { recvHostProcessChatMessage: 1 }, received: { recvChampionActions: 2 }, moves: { sent: 0, received: 1 }, shots: { sent: 0, received: 1 } })
console.log('✔ gungame: traffic counters')
