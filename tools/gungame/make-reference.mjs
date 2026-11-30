#!/usr/bin/env node
// Builds the readable reference copy of the decompiled Project Gungame scripts.
//
//   node tools/gungame/make-reference.mjs <deob scripts dir> <names-map.json> <out dir>
//
// <deob scripts dir> is an FFDec export (FFDec 26.6.0,
//   -config autoDeobfuscate=1,autoDeobfuscateIdentifiers=0 -export script).
// <names-map.json> maps obfuscated tokens ("§_-hn§") to { name, kind, ... }.
// The obfuscator renamed identifiers globally (same original identifier ->
// same token everywhere), so one readable name per token is applied in every
// file. Package directories and class file names are renamed as well.
//
// Replacement is token-exact: a token is the whole "§...§" run, so tokens can
// never partially match each other. Lines holding [Embed(...)] metadata are
// left untouched because their paths name the assets FFDec exported.
//
// Safety nets (each one prints a warning and suffixes "_<token id>"):
//   - two tokens mapped to the same name
//   - a name that is not a valid identifier or is a reserved word
//   - a name equal to a plain (non-obfuscated) identifier already present in
//     a file where the token is used
//   - two output files whose paths differ only by case
//
// Output is for reading only - it is not meant to compile.

import fs from 'node:fs'
import path from 'node:path'

const USAGE = 'usage: node make-reference.mjs <deob scripts dir> <names-map.json> <out dir>'
const TOKEN = /§[^§\n]*§/g
const THIRD_PARTY = ['fl', 'mx', 'com/google']
const MANIFEST = '.make-reference-manifest.json'
const HEADER = '// Readable reference copy - original obfuscated name: '
const RESERVED = new Set(('as break case catch class const continue default delete do else extends false finally for ' +
  'function if implements import in instanceof interface internal is native new null package private protected public ' +
  'return super switch this throw to true try typeof use var void while with each get set namespace include dynamic ' +
  'final override static undefined NaN Infinity').split(' '))

const [srcDir, mapPath, outDir] = process.argv.slice(2)
if (!srcDir || !mapPath || !outDir) {
  console.error(USAGE)
  process.exit(1)
}

const toPosix = p => p.split(path.sep).join('/')
const tokenId = t => t.replace(/^§(_-)?/, '').replace(/§$/, '').replace(/[^\w$]/g, '_')

// 1. Source files (third-party trees only when the obfuscator touched them)

const listFiles = dir => {
  const out = []
  const walk = d => {
    for (const e of fs.readdirSync(d, { withFileTypes: true })) {
      const p = path.join(d, e.name)
      if (e.isDirectory()) walk(p)
      else if (e.name.endsWith('.as')) out.push(toPosix(path.relative(dir, p)))
    }
  }
  walk(dir)
  return out.sort()
}

const allFiles = listFiles(srcDir)
const sources = new Map(allFiles.map(f => [f, fs.readFileSync(path.join(srcDir, f), 'utf8')]))
const renamedTree = prefix => allFiles.some(f => f.startsWith(prefix + '/') && (f.includes('§') || sources.get(f).includes('§')))
const skippedTrees = THIRD_PARTY.filter(prefix => !renamedTree(prefix))
const files = allFiles.filter(f => !skippedTrees.some(prefix => f.startsWith(prefix + '/')))

// 2. Token usage and plain identifiers per file

const tokenFiles = new Map()
const plainIdents = new Map()
for (const f of files) {
  const src = sources.get(f)
  for (const m of src.matchAll(TOKEN)) {
    if (!tokenFiles.has(m[0])) tokenFiles.set(m[0], new Set())
    tokenFiles.get(m[0]).add(f)
  }
  const stripped = src
    .replace(TOKEN, ' ')
    .replace(/"(?:[^"\\\n]|\\.)*"/g, ' ')
    .replace(/'(?:[^'\\\n]|\\.)*'/g, ' ')
    .replace(/\/\/[^\n]*/g, ' ')
  plainIdents.set(f, new Set(stripped.match(/[A-Za-z_$][\w$]*/g) || []))
}

// 3. Resolve one final name per token

const namesMap = JSON.parse(fs.readFileSync(mapPath, 'utf8'))
const warnings = []
const finalName = new Map()
const confRank = { high: 0, medium: 1, low: 2 }
const mapped = Object.keys(namesMap)
  .filter(t => namesMap[t] && typeof namesMap[t].name === 'string')
  .sort((a, b) => (confRank[namesMap[a].confidence] ?? 3) - (confRank[namesMap[b].confidence] ?? 3) || (a < b ? -1 : a > b ? 1 : 0))

const taken = new Set()
for (const t of mapped) {
  let name = namesMap[t].name
  const why = []
  if (!/^[A-Za-z_$][\w$]*$/.test(name)) {
    why.push('invalid identifier')
    name = name.replace(/[^\w$]/g, '_').replace(/^(\d)/, '_$1')
  }
  if (RESERVED.has(name)) why.push('reserved word')
  if (taken.has(name)) why.push(`name already used by another token`)
  const clash = [...(tokenFiles.get(t) || [])].filter(f => namesMap[t].kind !== 'package' && plainIdents.get(f).has(name))
  if (clash.length) why.push(`plain identifier "${name}" already in ${clash[0]}`)
  if (why.length) {
    let candidate = `${name}_${tokenId(t)}`
    for (let n = 2; taken.has(candidate); n++) candidate = `${name}_${tokenId(t)}${n}`
    warnings.push(`${t}: "${namesMap[t].name}" -> "${candidate}" (${why.join('; ')})`)
    name = candidate
  }
  taken.add(name)
  finalName.set(t, name)
}

const unmapped = [...tokenFiles.keys()].filter(t => !finalName.has(t)).sort()
const rename = s => s.replace(TOKEN, t => finalName.get(t) ?? t)
const renameLine = line => /^\s*\[Embed\(/.test(line) ? line : rename(line)

// 4. Output paths (package dirs renamed, file named after its declared type)

const DECL = /^\s*(?:(?:public|internal|final|dynamic)\s+)*(?:class|interface)\s+(§[^§\n]+§|[\w$]+)/m
const PKG = /^\s*package\s+([^\s{]*)/m

const planFile = f => {
  const src = sources.get(f)
  const decl = (src.match(DECL) || [])[1]
  const pkg = ((src.match(PKG) || [])[1] || '').trim()
  const dir = path.posix.dirname(f)
  const outDirRel = dir === '.' ? '' : dir.split('/').map(rename).join('/')
  // FFDec already made its file names unique (e.g. "§_-LU§_2.as"); keep them
  // when the declared type has no readable name
  const base = decl && (finalName.has(decl) || !decl.includes('§')) ? rename(decl) + '.as' : rename(path.posix.basename(f))
  const original = decl ? (pkg ? `${pkg}.${decl}` : decl) : f
  return { src: f, out: outDirRel ? `${outDirRel}/${base}` : base, original, decl }
}

let plan = files.map(planFile)
for (let pass = 0; pass < 5; pass++) {
  const byLower = new Map()
  for (const p of plan) {
    const k = p.out.toLowerCase()
    if (!byLower.has(k)) byLower.set(k, [])
    byLower.get(k).push(p)
  }
  const clashes = [...byLower.values()].filter(list => list.length > 1)
  if (!clashes.length) break
  for (const list of clashes) {
    for (const p of list.slice(1)) {
      if (p.decl && finalName.has(p.decl)) {
        const name = `${finalName.get(p.decl)}_${tokenId(p.decl)}`
        warnings.push(`${p.decl}: output path ${p.out} clashes (case-insensitive) with ${list[0].out} -> class renamed to "${name}"`)
        finalName.set(p.decl, name)
      } else {
        p.unresolved = `${p.src}: output path ${p.out} clashes (case-insensitive) with ${list[0].out}`
      }
    }
  }
  plan = files.map(planFile)
}
for (const p of plan) {
  const k = p.out.toLowerCase()
  const twin = plan.find(q => q !== p && q.out.toLowerCase() === k)
  if (twin && p.src > twin.src) {
    const ext = path.posix.extname(p.out)
    p.out = `${p.out.slice(0, -ext.length)}__${tokenId(p.decl || p.src)}${ext}`
    warnings.push(`${p.src}: case-insensitive output clash with ${twin.out}, written as ${p.out}`)
  }
}

// 5. Clean the previous run (only files it recorded) and write

const outRoot = path.resolve(outDir)
const manifestPath = path.join(outRoot, MANIFEST)
if (fs.existsSync(outRoot)) {
  if (fs.existsSync(manifestPath)) {
    const previous = JSON.parse(fs.readFileSync(manifestPath, 'utf8'))
    for (const rel of previous.files || []) {
      const p = path.join(outRoot, rel)
      if (p.startsWith(outRoot + path.sep) && fs.existsSync(p)) fs.unlinkSync(p)
    }
    const prune = d => {
      for (const e of fs.readdirSync(d, { withFileTypes: true })) if (e.isDirectory()) prune(path.join(d, e.name))
      if (d !== outRoot && fs.readdirSync(d).length === 0) fs.rmdirSync(d)
    }
    prune(outRoot)
  } else if (fs.readdirSync(outRoot).length) {
    console.error(`${outRoot} is not empty and has no ${MANIFEST}; refusing to write into it`)
    process.exit(1)
  }
}

let replaced = 0
for (const p of plan) {
  const src = sources.get(p.src)
  replaced += (src.match(TOKEN) || []).filter(t => finalName.has(t)).length
  const body = src.split('\n').map(renameLine).join('\n')
  const target = path.join(outRoot, p.out)
  fs.mkdirSync(path.dirname(target), { recursive: true })
  fs.writeFileSync(target, HEADER + p.original + '\n' + body)
}
fs.writeFileSync(manifestPath, JSON.stringify({
  generator: 'tools/gungame/make-reference.mjs',
  source: toPosix(path.resolve(srcDir)),
  namesMap: toPosix(path.resolve(mapPath)),
  skippedThirdPartyTrees: skippedTrees,
  files: plan.map(p => p.out).sort()
}, null, 2) + '\n')

// 6. Summary

console.log(`files: ${plan.length} written to ${toPosix(outRoot)} (skipped third-party trees: ${skippedTrees.join(', ') || 'none'})`)
console.log(`tokens: ${tokenFiles.size} distinct, ${finalName.size} named, ${unmapped.length} left as-is, ${replaced} occurrences replaced`)
if (unmapped.length) console.log(`left as-is: ${unmapped.slice(0, 40).join(' ')}${unmapped.length > 40 ? ' ...' : ''}`)
if (warnings.length) {
  console.log(`warnings (${warnings.length}):`)
  for (const w of warnings) console.log('  ' + w)
}
