import { restore } from './logic'

export const OPTIONS = {
  shape: ['Square', 'Circular'],
  refresh: ['Real time', 'Balanced', 'Low'],
  statusStyle: ['Ring', 'Ring percentage', 'Line'],
  statusTheme: ['Dark', 'Light'],
  speedo: ['Automatic', 'Rectangular', 'Circular', 'Sport', 'Sport Plus', 'Drift', 'Motorcycle'],
  unit: ['KMH', 'MPH'],
  infoStyle: ['Round', 'Square'],
  infoTheme: ['Dark', 'Light'],
  compassType: ['Detailed', 'Widget'],
  compassFollows: ['Camera', 'Character'],
  clock: ['Game time', 'Local time'],
  keysStyle: ['Round', 'Square'],
  keysTheme: ['Dark', 'Light'],
} as const

const DEFAULTS = {
  shape: 'Square',
  rounded: true,
  mapOnFoot: false,
  postal: true,
  marker: true,
  refresh: 'Real time',
  streamer: false,
  /** 0 to 100 */
  beltSound: 50,
  cinematic: false,
  hideIdle: false,
  /** 0 to 100 */
  blur: 15,

  statusStyle: 'Ring',
  statusTheme: 'Dark',
  statusFill: false,
  statusBlur: true,
  attach: true,
  colors: { health: '#FF5D62', armour: '#5C9DFF', food: '#FFA24A', water: '#4FD9EA', stress: '#F27BE6', stamina: '#BBE64A' },

  speedo: 'Automatic',
  unit: 'KMH',

  infoStyle: 'Round',
  infoTheme: 'Dark',
  infoFill: false,
  infoBlur: true,
  compass: true,
  compassType: 'Detailed',
  compassFollows: 'Camera',
  clock: 'Game time',
  cash: true,
  bank: true,
  marked: true,
  society: true,
  coin: true,

  keysShow: true,
  keysStyle: 'Round',
  keysTheme: 'Dark',
  keysFill: false,
  keysBlur: true,
}

export type SettingKey = Exclude<keyof typeof DEFAULTS, 'colors'>

const STORE = 'hud-settings'

function load() {
  let saved: unknown = null
  try {
    saved = JSON.parse(localStorage.getItem(STORE) ?? 'null')
  } catch {
    // Unreadable save: start from the defaults
  }
  return restore(DEFAULTS, saved, OPTIONS)
}

export const settings = $state(load())

export const save = () => localStorage.setItem(STORE, JSON.stringify(settings))
export const reset = () => Object.assign(settings, structuredClone(DEFAULTS))

/** The heading the compass shows, by the player's choice */
export const heading = (from: { camera: number; character: number }) => (settings.compassFollows === 'Camera' ? from.camera : from.character)
