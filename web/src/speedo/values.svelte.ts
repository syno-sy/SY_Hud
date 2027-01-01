import { clamp } from '../hud/stats'
import { GR } from '../lib/gauge'
import { settings } from '../lib/settings.svelte'
import { hud } from '../lib/state.svelte'

/** Live values in the form the gauges draw them. Percentages are clamped so no bar can overflow. */
export const car = {
  get speed() {
    return Math.max(0, Math.round(hud.vehicle.speed * (settings.unit === 'MPH' ? 0.621371 : 1)))
  },
  get unit() {
    return settings.unit === 'MPH' ? 'mph' : 'km/h'
  },
  get altitude() {
    return Math.round(hud.vehicle.altitude * (settings.unit === 'MPH' ? 3.28084 : 1))
  },
  get altitudeUnit() {
    return settings.unit === 'MPH' ? 'ft' : 'm'
  },
  get rpm() {
    return clamp(hud.vehicle.rpm * 100) / 100
  },
  get fuel() {
    return clamp(hud.vehicle.fuel)
  },
  get nitro() {
    return clamp(hud.vehicle.nitro)
  },
  get engine() {
    return Math.round(clamp(hud.vehicle.engineHealth))
  },
  get engineColor() {
    return car.engine < 40 ? '#FFD23F' : GR
  },
}

/** Opacity of a lamp or label */
export const lit = (on: boolean) => (on ? 1 : 0.4)
