#!/usr/bin/env node
/**
 * Wrap a compiled ABC file into a minimal AS3 SWF whose document class is
 * `documentClass` (used for the offline YouTube player stub).
 *
 * Tags: FileAttributes (AS3, network access), DoABC2, SymbolClass
 * (character 0 = document class), ShowFrame, End.
 *
 * Usage: node pack-swf.mjs <in.abc> <qualified.DocumentClass> <out.swf>
 */
import { readFileSync, writeFileSync } from 'node:fs'
import { deflateSync } from 'node:zlib'

const [abcPath, documentClass, output] = process.argv.slice(2)
if (!abcPath || !documentClass || !output) {
  console.error('usage: node pack-swf.mjs <in.abc> <qualified.DocumentClass> <out.swf>')
  process.exit(2)
}

const tag = (code, data) => {
  const head = Buffer.alloc(6)
  head.writeUInt16LE((code << 6) | 0x3f, 0)
  head.writeUInt32LE(data.length, 2)
  return Buffer.concat([head, data])
}
const u16 = (value) => {
  const bytes = Buffer.alloc(2)
  bytes.writeUInt16LE(value)
  return bytes
}
const cstring = (value) => Buffer.from(`${value}\0`, 'utf8')

// Frame header: RECT (nbits = 6) 0..20 twips both ways = 00110 000000 010100
// 000000 010100, padded to bytes; then 24 fps (8.8 fixed) and 1 frame.
const rect = Buffer.from([0x30, 0x0a, 0x00, 0xa0])
const header = Buffer.concat([rect, u16(24 << 8), u16(1)])
const body = Buffer.concat([
  header,
  tag(69, Buffer.from([0x09, 0, 0, 0])), // FileAttributes: ActionScript3 | UseNetwork
  tag(82, Buffer.concat([Buffer.from([1, 0, 0, 0]), cstring(''), readFileSync(abcPath)])), // DoABC2, lazy init
  tag(76, Buffer.concat([u16(1), u16(0), cstring(documentClass)])), // SymbolClass
  tag(1, Buffer.alloc(0)), // ShowFrame
  tag(0, Buffer.alloc(0)), // End
])
const fileHeader = Buffer.alloc(8)
fileHeader.write('CWS', 0, 'latin1')
fileHeader[3] = 10
fileHeader.writeUInt32LE(body.length + 8, 4)
writeFileSync(output, Buffer.concat([fileHeader, deflateSync(body, { level: 9 })]))
console.log(`wrote ${output} (${documentClass})`)
