import assert from 'node:assert/strict'
import { test } from 'node:test'
import { applyMessage, compassMarks, direction, mapLayout, padSpeed, restore, unwrap } from './logic.ts'

test('map block follows the rectangle Lua sends', () => {
  assert.deepEqual(mapLayout({ left: 72, top: 1000, width: 680, height: 440 }, false, 0, 2), { x: 36, y: 500, w: 340, h: 220, k: 1 })
  assert.equal(mapLayout({ left: 0, top: 0, width: 504, height: 504 }, true, 0, 1).k, 2)
  assert.deepEqual(mapLayout(null, false, 0, 2), { x: 20, y: 804.4, w: 306, h: 198, k: 0.9 })
  assert.equal(mapLayout({ left: 0, top: 0, width: 0, height: 0 }, true, 0, 1).w, 226.8)
})

test('bad saved settings fall back to defaults', () => {
  const defaults = { style: 'A', on: true, colors: { health: '#f00' } }
  const options = { style: ['A', 'B'] }
  assert.deepEqual(restore(defaults, null, options), defaults)
  assert.deepEqual(restore(defaults, { style: 'gone', on: 'yes', extra: 1, colors: null }, options), defaults)
  assert.deepEqual(restore(defaults, { style: 'B', on: false, colors: { health: '#0f0' } }, options), { style: 'B', on: false, colors: { health: '#0f0' } })
})

test('messages merge objects and ignore anything unexpected', () => {
  const state = { visible: false, status: { health: 100, food: 50 }, keys: [1] }
  assert.ok(applyMessage(state, { action: 'status', data: { food: 40 } }))
  assert.ok(applyMessage(state, { action: 'visible', data: true }))
  assert.ok(applyMessage(state, { action: 'keys', data: [2, 3] }))
  assert.deepEqual(state, { visible: true, status: { health: 100, food: 40 }, keys: [2, 3] })
  for (const bad of [null, 'x', {}, { action: 'constructor', data: {} }, { action: 'status', data: null }, { action: 'status', data: 5 }, { action: 'keys', data: {} }]) assert.equal(applyMessage(state, bad), false)
  assert.deepEqual(state.status, { health: 100, food: 40 })
})

test('leading zeros disappear at three digits', () => {
  assert.deepEqual([0, 87, 123].map(padSpeed), [['00', '0'], ['0', '87'], ['', '123']])
})

test('compass wraps around north', () => {
  const marks = compassMarks(350)
  assert.equal(marks.find((m) => m.name === 'N')?.at, 360)
  assert.ok(marks.every((m) => m.deg >= 0 && m.deg < 360))
  assert.ok(marks[0].at <= 350 - 80 && marks.at(-1)!.at >= 350 + 80)
  assert.deepEqual([unwrap(359, 1), unwrap(361, 359), unwrap(1, 359), unwrap(725, 10), unwrap(40, 40)], [361, 359, -1, 730, 40])
  assert.deepEqual([0, 22, 23, 337, 338, 360, -10].map(direction), ['N', 'N', 'NE', 'NW', 'N', 'N', 'N'])
})
