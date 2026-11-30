/**
 * Counts the game's NetStream messages by handler name - a diagnostics/test
 * aid (`?debug` exposes it as `window.gungameTraffic`).
 *
 * Payloads use the shim's MessageBytes layout
 * (tools/gungame/shim/flashnet/rtmfp/MessageBytes.as): an Array (tag 7,
 * u32 length) whose first element is the handler name (tag 6, u32 length,
 * UTF-8). For recvChampionActions(championID, ChampionActionData) the
 * action's first field is a short of packed flags
 * (NetDataCodec.boolArrayToInt over up, down, left, right, reload, swap,
 * bigAim, fireStart, fireReleased - first flag = highest bit,
 * ChampionActionData.writeExternal), which tells movement and shots apart.
 */

const TAG_INT = 4;
const TAG_NUMBER = 5;
const TAG_STRING = 6;
const TAG_ARRAY = 7;
const TAG_EXTERNALIZABLE = 9;
const FLAG_LEFT = 1 << 6;
const FLAG_RIGHT = 1 << 5;
const FLAG_FIRE_START = 1 << 1;

export interface Traffic {
  sent: Record<string, number>;
  received: Record<string, number>;
  /** recvChampionActions with left/right held, and with a shot fired. */
  moves: { sent: number; received: number };
  shots: { sent: number; received: number };
}

export function createTraffic(): Traffic {
  return { sent: {}, received: {}, moves: { sent: 0, received: 0 }, shots: { sent: 0, received: 0 } };
}

export function recordMessage(traffic: Traffic, payload: Uint8Array, direction: "sent" | "received"): string | null {
  const view = new DataView(payload.buffer, payload.byteOffset, payload.byteLength);
  let pos = 0;
  const u8 = () => view.getUint8(pos++);
  const u32 = () => ((pos += 4), view.getUint32(pos - 4));
  const text = () => {
    const length = u32();
    pos += length;
    return new TextDecoder().decode(payload.subarray(pos - length, pos));
  };
  try {
    if (u8() !== TAG_ARRAY) return null;
    u32();
    if (u8() !== TAG_STRING) return null;
    const name = text();
    traffic[direction][name] = (traffic[direction][name] ?? 0) + 1;
    if (name === "recvChampionActions") {
      const idTag = u8();
      pos += idTag === TAG_INT ? 4 : idTag === TAG_NUMBER ? 8 : 0;
      if (u8() === TAG_EXTERNALIZABLE && text() === "ChampionActionData") {
        const flags = view.getUint16(pos);
        if (flags & (FLAG_LEFT | FLAG_RIGHT)) traffic.moves[direction]++;
        if (flags & FLAG_FIRE_START) traffic.shots[direction]++;
      }
    }
    return name;
  } catch {
    return null;
  }
}
