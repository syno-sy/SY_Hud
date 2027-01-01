<script lang="ts">
  import { clamp } from '../hud/stats'
  import { CY, DIM, RD, seq, WH } from '../lib/gauge'
  import Icon from '../lib/Icon.svelte'
  import { padSpeed } from '../lib/logic'
  import { hud } from '../lib/state.svelte'
  import Bar from './Bar.svelte'
  import Cells from './Cells.svelte'
  import Lamp from './Lamp.svelte'
  import Segments from './Segments.svelte'
  import { car, lit } from './values.svelte'

  const digits = $derived(padSpeed(car.speed))
  const score = $derived(Math.max(0, Math.round(hud.vehicle.driftScore)).toLocaleString('en-US'))
  const angle = $derived(Math.round(Math.abs(hud.vehicle.driftAngle)))
</script>

<div class="cut">
  <div class="at" style="right:0;top:0" role="img" aria-label="Drift score {score}"><Segments text={score} height={32} color="#FF7A3D" /></div>
  <div class="at t" style="right:0;top:40px;font-size:14px">Drift score</div>
  <div class="at" style="right:52px;top:60px" role="img" aria-label="Drift angle {angle} degrees"><Segments text="{angle}°" height={20} color={CY} /></div>
  <div class="at" style="right:52px;top:87px"><Bar width={86} height={4} value={clamp((angle / 90) * 100)} color="#FF7A3D" /></div>
  <div class="at t times">x{hud.vehicle.driftMultiplier}</div>
  <div class="at" style="left:0;top:90px" role="img" aria-label="Speed {car.speed}"><Segments dim={digits[0]} text={digits[1]} height={60} color="#58B8FF" /></div>
  <div class="at row t" style="left:0;top:161px;width:122px;justify-content:space-between;font-size:14px">
    <span style="opacity:{lit(hud.vehicle.limiter)}">LIM</span><span style="opacity:{lit(hud.vehicle.cruise)}">CRU</span><span style="font-size:16px">{car.unit}</span>
  </div>
  <div class="at" style="left:142px;top:90px"><Lamp kind="engine" size={24} /></div>
  <div class="at" style="left:142px;top:120px"><Lamp kind="belt" size={24} /></div>
  <div class="at" style="left:142px;top:151px"><Lamp kind="lights" size={24} /></div>
  <div class="at t" style="left:184px;top:112px;font-size:20px;color:{hud.vehicle.handbrake ? '#FF6B6B' : WH};opacity:{lit(hud.vehicle.handbrake)}">BRAKE</div>
  <div class="at t" style="left:184px;top:143px;font-size:20px;opacity:{lit(hud.vehicle.abs)}">ABS</div>
  <div class="at" style="left:238px;top:138px"><Lamp kind="left" size={24} /></div>
  <div class="at" style="left:282px;top:138px"><Lamp kind="right" size={24} /></div>
  <div class="at health" role="img" aria-label="Engine health {car.engine}%">
    {#each seq(5) as i (i)}<div style="width:15px;height:12px;background:{car.engine > (4 - i) * 20 ? car.engineColor : DIM}"></div>{/each}
    <Icon name="engine" size={20} color={car.engineColor} />
  </div>
  <div class="at t" style="left:0;top:190px;font-size:16px;color:{CY}">N<small>2</small>O</div>
  <div class="at" style="left:0;top:210px" role="img" aria-label="Nitrous {Math.round(car.nitro)}%"><Cells value={car.nitro} color={CY} /></div>
  <div class="at" style="right:0;top:210px"><Icon name="gas-station" size={20} /></div>
  <div class="at" style="left:202px;top:236px" role="img" aria-label="Fuel {Math.round(car.fuel)}%"><Cells value={car.fuel} color={WH} /></div>
  <div class="at t b" style="left:0;top:250px;font-size:26px">{hud.vehicle.gear}</div>
  <div class="at t" style="right:0;top:257px;font-size:14px">x1000 rpm</div>
  <div class="at" style="left:0;top:282px;width:380px;height:9px;background:{DIM}">
    <div class="at" style="right:0;top:0;width:58px;height:9px;background:{RD};opacity:.6"></div>
    <div class="at" style="left:0;top:0;width:{car.rpm * 100}%;height:9px;background:{car.rpm > 0.85 ? RD : WH}"></div>
  </div>
</div>

<style>
  .times {
    right: 0;
    top: 61px;
    min-width: 40px;
    height: 30px;
    padding: 0 6px;
    border-radius: 5px;
    border: 2px solid #ff7a3d;
    background: rgba(70, 28, 12, 0.75);
    color: #ffa57a;
    font-size: 18px;
    line-height: 26px;
    text-align: center;
  }
  .health {
    right: 1px;
    top: 104px;
    width: 20px;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 4px;
  }
</style>
