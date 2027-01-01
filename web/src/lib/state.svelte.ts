import { applyMessage, type Rect } from './logic'
import type { IconName } from './Icon.svelte'

/**
 * Everything Lua can send, as { action: '<key below>', data: <value> }.
 * Object values are merged. The values here are samples: the settings preview shows them
 * until Lua sends real ones.
 */
export const hud = $state({
  /** Whole HUD on or off */
  visible: false,
  settingsOpen: false,
  inVehicle: false,
  /** Player has done nothing for a while (only used by "Hide when idle") */
  idle: false,
  /** The game map's rectangle in screen pixels. Circular: the box around the circle. */
  map: { left: 0, top: 0, width: 0, height: 0 } as Rect,
  /** All 0 to 100; false hides one the server does not have */
  status: { health: 82, armour: 50, food: 64, water: 38, stress: 22, stamina: 100 } as Record<'health' | 'armour' | 'food' | 'water' | 'stress' | 'stamina', number | false>,
  player: { id: 127, name: 'John Doe', job: 'Unemployed', online: 64, server: '[Server name]' },
  /** false hides a balance the player does not have */
  money: { cash: 4250, bank: 128400, marked: 1800, society: 52000, coin: 25 } as Record<'cash' | 'bank' | 'marked' | 'society' | 'coin', number | false>,
  /** Headings are clockwise: 0 north, 90 east. GTA counts the other way, so Lua sends 360 - heading. */
  location: { street: 'Vinewood Boulevard', area: 'Vinewood', postal: '4312', weather: 'Cloudy', time: '12:31:00', camera: 45, character: 45 },
  /** range is 1 to 3; key changes it, and is empty when there is none */
  voice: { talking: false, range: 2, radio: false, key: 'F11' },
  vehicle: {
    /** car, sport, emergency, motorcycle, bicycle, boat, helicopter or plane */
    kind: 'car',
    /** km/h; the UI converts to mph */
    speed: 87,
    /** 0 to 1 */
    rpm: 0.69,
    gear: 'D3',
    transmission: 'Auto',
    fuel: 78,
    nitro: 60,
    turbo: true,
    engineHealth: 100,
    left: false,
    right: false,
    lights: true,
    handbrake: false,
    abs: false,
    belt: true,
    /** Bikes and boats have none to warn about */
    hasBelt: true,
    /** false when the seatbelt script plays its own buckle sounds */
    buckleSound: true,
    siren: false,
    anchor: false,
    /** metres */
    altitude: 0,
    /** Degrees, positive to the right */
    roll: 0,
    /** Climbing */
    lift: false,
    hover: false,
    limiter: false,
    cruise: false,
    driftScore: 15000,
    driftAngle: 45,
    driftMultiplier: 3,
  },
  keys: [
    { name: 'Phone', key: 'F1', icon: 'cellphone' },
    { name: 'Inventory', key: 'F2', icon: 'bag-personal' },
    { name: 'Actions', key: 'F3', icon: 'chart-donut' },
    { name: 'Settings', key: 'F6', icon: 'cog' },
  ] as { name: string; key: string; icon: IconName }[],
})

export function listen() {
  const onMessage = (event: MessageEvent) => applyMessage(hud, event.data)
  window.addEventListener('message', onMessage)
  return () => window.removeEventListener('message', onMessage)
}

/** Calls a RegisterNUICallback in Lua. Does nothing in a normal browser. */
export function post(name: string, data: unknown = {}) {
  const resource = (window as { GetParentResourceName?: () => string }).GetParentResourceName?.()
  if (!resource) return
  fetch(`https://${resource}/${name}`, { method: 'POST', body: JSON.stringify(data) }).catch((error) => console.error(`NUI callback "${name}" failed`, error))
}
