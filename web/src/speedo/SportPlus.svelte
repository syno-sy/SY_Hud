<script lang="ts">
  import { arc, INK, point, seq, tick, WH } from '../lib/gauge'
  import Icon from '../lib/Icon.svelte'
  import { hud } from '../lib/state.svelte'
  import Bar from './Bar.svelte'
  import Lamp from './Lamp.svelte'
  import Needle from './Needle.svelte'
  import { car, lit } from './values.svelte'

  const at = (thousands: number) => 90 + thousands * 30
  const ENGINE = arc(150, 150, 57, 110, 250)
</script>

<div class="at" style="left:0;top:0;width:300px;height:300px;text-shadow:none">
  <svg class="at" width="300" height="300" fill="none">
    <circle cx="150" cy="150" r="148" fill="#0E1D24" fill-opacity=".86" />
    <path d={seq(120).map((i) => tick(127, 143, i * 3)).join('')} stroke={WH} stroke-opacity=".4" />
    <path d={arc(150, 150, 135, 48, 84)} stroke="#FFB52E" stroke-width="18" opacity={lit(hud.vehicle.turbo)} />
    <circle cx="150" cy="150" r="121" fill="#DDE0DC" />
    <path d={seq(41).map((i) => tick(113, 118, at(i / 5))).join('')} stroke={INK} stroke-width="1.5" />
    <path d={seq(9).map((i) => tick(109, 118, at(i))).join('')} stroke={INK} stroke-width="3" />
    <path d={seq(9).map((i) => tick(106, 119, at(6.9 + i * 0.137))).join('')} stroke="#D8202A" stroke-width="4" />
    <circle cx="150" cy="150" r="67" fill="#0E1D24" />
    <path d={ENGINE} stroke={WH} stroke-width="5" stroke-opacity=".18" />
    <path d={ENGINE} pathLength="100" stroke={car.engineColor} stroke-width="5" stroke-dasharray="{car.engine} 200" />
  </svg>
  {#each seq(9) as i (i)}
    {const [x, y] = $derived(point(150, 150, 89, at(i)))}
    <div class="at t b mid" style="left:{x - 20}px;top:{y - 13}px;width:40px;font-size:26px;color:{i >= 7 ? '#B3151D' : INK}">{i}</div>
  {/each}
  <div class="at t" style="left:98px;top:129px;font-size:13px;color:{car.engineColor}">{car.engine}%</div>
  <div class="at" style="left:101px;top:147px;color:{car.engineColor}"><Icon name="engine" size={20} /></div>
  <svg class="at" width="300" height="300" fill="none">
    <Needle angle={at(car.rpm * 8)} length={104} color="#E0262F" />
    <circle cx="150" cy="150" r="13" fill="#2B414B" />
  </svg>
  <div class="at t" style="left:168px;top:247px;font-size:13px;color:{INK};opacity:{lit(hud.vehicle.turbo)}">Turbo</div>
</div>
<div class="at row panel" style="left:168px;top:122px;width:212px;height:56px;border-radius:9px 9px 9px 2px">
  <div class="t speed" style="font-size:50px">{car.speed}</div>
  <div class="t" style="font-size:17px;padding-top:14px">{car.unit}</div>
</div>
<div class="at row fuel" role="img" aria-label="Fuel {Math.round(car.fuel)}%"><Bar width={162} height={6} value={car.fuel} color={WH} /><Icon name="gas-station" size={16} /></div>
<div class="at row panel" style="left:168px;top:200px;width:194px;height:42px;border-radius:2px 9px 9px 9px">
  <div class="t b" style="font-size:29px">{hud.vehicle.gear}</div>
  <div class="t" style="font-size:16px;padding-top:11px">{hud.vehicle.transmission}</div>
</div>
<div class="at row" style="left:296px;top:88px;gap:8px"><Lamp kind="left" size={24} /><Lamp kind="lights" size={24} /><Lamp kind="right" size={24} /></div>
<div class="at" style="left:276px;top:271px"><Lamp kind="handbrake" size={28} /></div>
<div class="at" style="left:312px;top:271px"><Lamp kind="belt" size={28} /></div>
<div class="at" style="left:350px;top:270px"><Lamp kind="engine" size={30} /></div>

<style>
  .panel {
    gap: 8px;
    padding-left: 16px;
    background: #1e343e;
  }
  .fuel {
    left: 172px;
    top: 180px;
    width: 200px;
    height: 18px;
    padding: 0 6px;
    gap: 8px;
    border-radius: 4px;
    background: #0e1d24;
  }
</style>
