#!/usr/bin/env node
/**
 * Re-download Project Gungame's remote assets and verify them.
 *
 * The game loads a few files from www.multiplayer.gg at runtime (music, the
 * weekly survival scoreboard). That server is gone; assets-manifest.json
 * records where each file was recovered from (a Wayback Machine capture),
 * its sha256 and size. This script fetches every manifest entry into
 * public/games/gungame/<path> and fails if any hash does not match.
 *
 * Usage: node fetch-assets.mjs [--check] [--force]
 *   --check  only verify the files already on disk, no network
 *   --force  re-download even when the local file already verifies
 */
import { createHash } from 'node:crypto'
import { existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const HERE = dirname(fileURLToPath(import.meta.url))
const MANIFEST = join(HERE, 'assets-manifest.json')
const GAME_ROOT = resolve(HERE, '../../public/games/gungame')
const USER_AGENT = 'flashback-gungame-fetch-assets/1.0'
const DELAY_MS = 1500
const MAX_ATTEMPTS = 6

const args = new Set(process.argv.slice(2))
const checkOnly = args.has('--check')
const force = args.has('--force')

const sleep = (ms) => new Promise((done) => setTimeout(done, ms))
const sha256 = (buf) => createHash('sha256').update(buf).digest('hex')

function sourceUrl(asset) {
  if (asset.source === 'wayback') return `https://web.archive.org/web/${asset.timestamp}id_/${asset.url}`
  if (asset.source === 'url') return asset.from
  throw new Error(`unknown source ${asset.source} for ${asset.url}`)
}

function verify(buf, asset) {
  if (buf.length !== asset.bytes) return `size ${buf.length} != ${asset.bytes}`
  const hash = sha256(buf)
  if (hash !== asset.sha256) return `sha256 ${hash} != ${asset.sha256}`
  return null
}

async function download(url) {
  for (let attempt = 0; attempt < MAX_ATTEMPTS; attempt++) {
    if (attempt > 0) await sleep(5000 * 2 ** (attempt - 1))
    let res
    try {
      res = await fetch(url, { headers: { 'user-agent': USER_AGENT } })
    } catch (err) {
      console.warn(`  network error (${err.message}), retrying`)
      continue
    }
    if (res.status === 429 || res.status >= 500) {
      console.warn(`  HTTP ${res.status}, retrying`)
      continue
    }
    if (!res.ok) throw new Error(`HTTP ${res.status} for ${url}`)
    return Buffer.from(await res.arrayBuffer())
  }
  throw new Error(`gave up after ${MAX_ATTEMPTS} attempts: ${url}`)
}

const manifest = JSON.parse(readFileSync(MANIFEST, 'utf8'))
let failures = 0
let fetched = 0

for (const asset of manifest.assets) {
  const target = join(GAME_ROOT, asset.path)
  if (existsSync(target) && !force) {
    const problem = verify(readFileSync(target), asset)
    if (!problem) {
      console.log(`ok       ${asset.path}`)
      continue
    }
    console.log(`mismatch ${asset.path}: ${problem}`)
  } else if (checkOnly) {
    console.log(`missing  ${asset.path}`)
  }
  if (checkOnly) {
    failures++
    continue
  }
  const url = sourceUrl(asset)
  console.log(`fetch    ${asset.path} <- ${url}`)
  if (fetched++ > 0) await sleep(DELAY_MS)
  try {
    const buf = await download(url)
    const problem = verify(buf, asset)
    if (problem) throw new Error(problem)
    mkdirSync(dirname(target), { recursive: true })
    writeFileSync(target + '.part', buf)
    renameSync(target + '.part', target)
    console.log(`ok       ${asset.path} (${buf.length} bytes)`)
  } catch (err) {
    console.error(`FAILED   ${asset.path}: ${err.message}`)
    failures++
  }
}

for (const gap of manifest.missing ?? []) console.log(`absent   ${gap.url} (not recoverable, see manifest)`)

if (failures) {
  console.error(`${failures} asset(s) failed verification`)
  process.exit(1)
}
