// Writes ../stream/sy_hud_masks.ytd: the shapes the game cuts the minimap to. Run: node scripts/masks.cjs
// Grey is where the map shows. Layout: one 0x2000 system page, one 0x40000 graphics page (GTA V legacy).
const fs = require('node:fs')
const path = require('node:path')
const zlib = require('node:zlib')

const W = 512
const H = 256
const SIZE = (W * H) / 2 // DXT1

const circle = (x, y) => ((x - 193.5) / 135.5) ** 2 + ((y - 128) / 86) ** 2 <= 1
const box = (top, bottom) => (x, y) => {
  const [x0, x1, y0, y1, rx, ry] = [20, 335, 40.7, 194, 11, 8.4]
  if (x < x0 || x > x1 || y < y0 || y > y1) return false
  const cx = Math.max(x0 + rx, Math.min(x1 - rx, x))
  const cy = top && y < y0 + ry ? y0 + ry : bottom && y > y1 - ry ? y1 - ry : y
  return cx === x || cy === y || ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1
}

function hash(name) {
  let h = 0
  for (const c of Buffer.from(name)) {
    h = (h + c) >>> 0
    h = (h + (h << 10)) >>> 0
    h = (h ^ (h >>> 6)) >>> 0
  }
  h = (h + (h << 3)) >>> 0
  h = (h ^ (h >>> 11)) >>> 0
  return (h + (h << 15)) >>> 0
}

function dxt1(inside) {
  const out = Buffer.alloc(SIZE)
  const index = [1, 3, 2, 0] // none, a third, two thirds, all of the pixel covered
  for (let by = 0; by < H / 4; by++) {
    for (let bx = 0; bx < W / 4; bx++) {
      let bits = 0
      for (let i = 0; i < 16; i++) {
        let hits = 0
        for (let s = 0; s < 16; s++) hits += inside(bx * 4 + (i % 4) + ((s % 4) + 0.5) / 4, by * 4 + (i >> 2) + ((s >> 2) + 0.5) / 4)
        bits += index[Math.round((hits / 16) * 3)] * 4 ** i
      }
      const at = (by * (W / 4) + bx) * 8
      out.writeUInt16LE((23 << 11) | (47 << 5) | 23, at)
      out.writeUInt32LE(bits, at + 4)
    }
  }
  return out
}

const textures = Object.entries({ circle, square: box(false, false), square_top: box(true, false), square_round: box(true, true) })
  .map(([name, inside]) => ({ name, key: hash(name), data: dxt1(inside) }))
  .sort((a, b) => a.key - b.key)

const system = Buffer.alloc(0x2000)
const pointer = (offset) => 0x50000000 + offset
const count = textures.length
const PAGES = 0x40 + count * 0x90
const KEYS = PAGES + 0x20
const LIST = KEYS + 0x10
const NAMES = LIST + count * 8

system.writeUInt32LE(0x650890b2, 0)
system.writeUInt32LE(pointer(PAGES), 0x08)
system.writeUInt32LE(1, 0x18)
system.writeUInt32LE(pointer(KEYS), 0x20)
system.writeUInt32LE(pointer(LIST), 0x30)
for (const at of [0x28, 0x2a, 0x38, 0x3a]) system.writeUInt16LE(count, at)
system.writeUInt32LE(0x0101, PAGES + 8) // one system page, one graphics page

textures.forEach(({ name, key }, i) => {
  const at = 0x40 + i * 0x90
  const nameAt = NAMES + i * 0x20
  system.writeUInt32LE(0xb6f0ee97, at)
  system.writeUInt32LE(pointer(nameAt), at + 0x28)
  system.writeUInt32LE(0x00800001, at + 0x30)
  system.writeUInt32LE((0x20000000 | SIZE | 1) >>> 0, at + 0x40)
  system.writeUInt16LE(W, at + 0x50)
  system.writeUInt16LE(H, at + 0x52)
  system.writeUInt16LE(1, at + 0x54)
  system.writeUInt16LE(W / 2, at + 0x56)
  system.write('DXT1', at + 0x58, 'latin1')
  system.writeUInt8(1, at + 0x5d)
  system.writeUInt32LE(0x60000000 + i * SIZE, at + 0x70)
  system.write(name, nameAt, 'latin1')
  system.writeUInt32LE(key, KEYS + i * 4)
  system.writeUInt32LE(pointer(at), LIST + i * 8)
})

const header = Buffer.alloc(16)
header.write('RSC7', 0, 'latin1')
header.writeUInt32LE(13, 4)
header.writeUInt32LE(0x00020000, 8)
header.writeUInt32LE(0xd0020005, 12)
fs.writeFileSync(path.join(__dirname, '../../stream/sy_hud_masks.ytd'), Buffer.concat([header, zlib.deflateRawSync(Buffer.concat([system, ...textures.map((t) => t.data)]), { level: 9 })]))
