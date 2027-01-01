<script lang="ts">
  import { CY, RD, seq, WH } from '../lib/gauge'
  import Icon from '../lib/Icon.svelte'
  import { padSpeed } from '../lib/logic'
  import { hud } from '../lib/state.svelte'
  import Bar from './Bar.svelte'
  import EngineHealth from './EngineHealth.svelte'
  import Lamp from './Lamp.svelte'
  import { car, lit } from './values.svelte'

  /** Top and height of the curved rev band at x */
  const band = (x: number) => {
    const k = Math.max(0, 1 - x / 170)
    return [28 + 100 * k * k, 46 + 18 * k]
  }
  const bars = seq(48).map((i) => {
    const x = 5 + i * 7.87
    const [y, h] = band(x)
    return `M${x.toFixed(1)} ${y.toFixed(1)}v${h.toFixed(1)}`
  })
  const NITRO = 'M' + seq(13).map((i) => `${(4 + (128 * i) / 12).toFixed(1)} ${(band(4 + (128 * i) / 12)[0] - 10).toFixed(1)}`).join('L')
  const digits = $derived(padSpeed(car.speed))
</script>

<div class="at cut" style="left:0;top:88px;width:380px;height:212px">
  <svg class="at" width="380" height="212" fill="none">
    {#each bars as d, i (i)}
      {const on = $derived(i < car.rpm * 48)}
      <path {d} stroke={i >= 41 ? RD : on ? CY : WH} stroke-opacity={on ? 1 : i >= 41 ? 0.55 : 0.3} stroke-width="4.5" />
    {/each}
    <path d={NITRO} stroke={WH} stroke-width="4" stroke-opacity=".28" />
    <path d={NITRO} pathLength="100" stroke={WH} stroke-width="4" stroke-dasharray="{car.nitro} 200" />
  </svg>
  <div class="at t" style="left:22px;top:34px;font-size:15px">N<small>2</small>O</div>
  <div class="at row" style="left:152px;top:4px;gap:10px" role="img" aria-label="Fuel {Math.round(car.fuel)}%"><Icon name="gas-station" size={20} /><Bar width={198} height={6} value={car.fuel} color={WH} /></div>
  {#each seq(8) as i (i)}
    {const x = $derived(5 + ((i + 1) / 8) * 370)}
    {const [y, h] = $derived(band(x))}
    <div class="at t b mid" style="left:{Math.min(x - 10, 360)}px;top:{y + h + 7}px;width:20px;font-size:17px;color:{i >= 6 ? '#FF7C80' : WH}">{i + 1}</div>
  {/each}
  <div class="at" style="left:78px;top:182px"><Lamp kind="handbrake" size={24} /></div>
  <div class="at" style="left:78px;top:146px"><Lamp kind="lights" size={24} /></div>
  <div class="at t speed" style="left:105px;top:120px;font-size:56px"><span style="opacity:.35">{digits[0]}</span>{digits[1]}</div>
  <div class="at t" style="left:216px;top:127px;font-size:17px">{car.unit}</div>
  <div class="at row t" style="left:216px;top:149px;gap:7px;font-size:14px"><span style="opacity:{lit(hud.vehicle.limiter)}">LIM</span><span style="opacity:{lit(hud.vehicle.cruise)}">CRU</span></div>
  <div class="at" style="left:284px;top:134px"><Lamp kind="left" size={22} /></div>
  <div class="at" style="left:310px;top:134px"><Lamp kind="right" size={22} /></div>
  <div class="at t b gear">{hud.vehicle.gear}</div>
  <div class="at" style="left:110px;top:186px"><EngineHealth width={90} /></div>
  <div class="at" style="left:318px;top:180px"><Lamp kind="belt" size={26} /></div>
  <div class="at" style="left:350px;top:179px"><Lamp kind="engine" size={30} /></div>
</div>

<style>
  .gear {
    left: 338px;
    top: 126px;
    width: 42px;
    height: 36px;
    border: 2px solid #f5f3ec;
    border-radius: 6px;
    font-size: 21px;
    line-height: 32px;
    text-align: center;
  }
</style>
