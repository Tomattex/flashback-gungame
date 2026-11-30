/** RTMFP routing integration test for Project Gungame. */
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

const { VirtualNetwork, BaseBridge, RtmfpRouter, peerIdOwner } = await import('../src/flashnet/index.ts')
const { RTMFP_ENDPOINT } = await import('../src/games/gungame/game.ts')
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
  const bridge = joinHub(id)
  const router = new RtmfpRouter({ net, bridge, endpoint: RTMFP_ENDPOINT })
  return { id, net, bridge, router }
}
const stop = (page) => {
  page.router.dispose()
  page.net.dispose()
}

const proxyFor = ({ net }, endpoint) => {
  const proxy = net.ruffleConfig().socketProxy.find(({ host, port }) => `${host}:${port}` === endpoint)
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

for (const page of [B, C]) stop(page)
