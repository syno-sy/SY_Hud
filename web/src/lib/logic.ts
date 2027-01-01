/** Plain functions with no Svelte in them, so `npm test` can run them directly. */

export interface Rect {
  left: number
  top: number
  width: number
  height: number
}

const MARGIN = 20 // gap to the screen edge; also in App.svelte and client/minimap.lua
const COMPACT = 0.9 // size of the map block on screen against the 340 it is drawn at
export const BASE_W = 340 // width the square map and status row are designed at
export const CIRCLE = 252 // map diameter inside the 340 ring

/**
 * Where the map block goes, in stage units (screen height = 1080).
 * `rect` is the map's rectangle in screen pixels from Lua; without one we use the designed spot.
 */
export function mapLayout(rect: Rect | null, circular: boolean, gap: number, pxPerUnit: number) {
  if (rect && rect.width > 0 && rect.height > 0) {
    const w = rect.width / pxPerUnit
    const k = w / (circular ? CIRCLE : BASE_W)
    return { x: rect.left / pxPerUnit, y: rect.top / pxPerUnit, w, h: rect.height / pxPerUnit, k }
  }
  if (circular) {
    const inset = (BASE_W - CIRCLE) / 2
    const size = CIRCLE * COMPACT
    return { x: MARGIN + inset * COMPACT, y: 1080 - MARGIN - inset * COMPACT - size, w: size, h: size, k: COMPACT }
  }
  return { x: MARGIN, y: 1080 - MARGIN - (64 + gap + 220) * COMPACT, w: BASE_W * COMPACT, h: 220 * COMPACT, k: COMPACT }
}

/** Saved settings over the defaults, dropping anything unknown, mistyped or no longer offered. */
export function restore<T extends object>(defaults: T, saved: unknown, options: Partial<Record<keyof T, readonly string[]>>): T {
  const out = structuredClone(defaults)
  if (!saved || typeof saved !== 'object') return out
  for (const key of Object.keys(defaults) as (keyof T)[]) {
    const value = (saved as T)[key]
    const base = defaults[key]
    if (typeof value !== typeof base || value === null) continue
    if (typeof base === 'object') out[key] = restore(base as object, value, {}) as T[keyof T]
    else if (!options[key] || options[key]!.includes(value as string)) out[key] = value
  }
  return out
}

/** Applies one Lua message: objects are merged, so Lua only sends what changed. */
export function applyMessage(state: Record<string, unknown>, message: unknown): boolean {
  if (!message || typeof message !== 'object') return false
  const { action, data } = message as { action?: unknown; data?: unknown }
  if (typeof action !== 'string' || !Object.hasOwn(state, action)) return false
  const current = state[action]
  if (typeof current !== typeof data || data === null || Array.isArray(current) !== Array.isArray(data)) return false
  if (typeof current === 'object' && !Array.isArray(current)) Object.assign(current as object, data)
  else state[action] = data
  return true
}

/** "87" -> ["0", "87"]: the dim leading zeros of the three-digit gauges, then the number. */
export function padSpeed(speed: number): [string, string] {
  const digits = String(speed)
  return ['0'.repeat(Math.max(0, 3 - digits.length)), digits]
}

const DIRECTIONS = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW']

/** The nearest of the eight directions: 350 -> "N" */
export const direction = (heading: number) => DIRECTIONS[Math.round((((heading % 360) + 360) % 360) / 45) % 8]

/** The same heading, counted on from the previous one so a turn past north does not run all the way back: 359 then 1 -> 361 */
export const unwrap = (previous: number, heading: number) => previous + ((((heading - previous) % 360) + 540) % 360) - 180

/** Compass marks every 15 degrees around an unwrapped heading. They reach past the visible 80, to fill the strip while it slides. */
export function compassMarks(heading: number) {
  const marks = []
  for (let d = Math.ceil((heading - 125) / 15) * 15; d <= heading + 125; d += 15) {
    const deg = ((d % 360) + 360) % 360
    marks.push({ deg, at: d, name: deg % 45 === 0 ? direction(deg) : undefined })
  }
  return marks
}
