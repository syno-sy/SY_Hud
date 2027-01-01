<script lang="ts">
  import { arc, CY, WH } from '../lib/gauge'
  import Icon from '../lib/Icon.svelte'
  import { hud } from '../lib/state.svelte'
  import Dial from './Dial.svelte'
  import EngineHealth from './EngineHealth.svelte'
  import Lamp from './Lamp.svelte'
  import { car } from './values.svelte'

  const NITRO = arc(150, 150, 90, 207, 333)
</script>

<Dial>
  <svg class="at" width="300" height="300" fill="none" stroke-linecap="round">
    <path d={NITRO} stroke={WH} stroke-width="6" stroke-opacity=".2" />
    <path d={NITRO} pathLength="100" stroke={CY} stroke-width="6" stroke-dasharray="{car.nitro} 200" opacity={car.nitro > 0 ? 1 : 0} />
  </svg>
  <div class="at tile t b" style="left:122px;top:44px;width:56px;height:34px;font-size:22px;background:#0E1D24">{hud.vehicle.gear}</div>
  <div class="at t mid" style="left:110px;top:83px;width:80px;font-size:15px;color:{CY}">N<small>2</small>O</div>
  <div class="at signal" style="left:27px"><Lamp kind="left" size={22} /></div>
  <div class="at signal" style="left:235px"><Lamp kind="right" size={22} /></div>
  <div class="at t speed mid" style="left:70px;top:102px;width:160px;font-size:70px">{car.speed}</div>
  <div class="at t mid" style="left:100px;top:174px;width:100px;font-size:16px">{car.unit}</div>
  <div class="at row" style="left:50px;top:194px;width:200px;justify-content:center"><EngineHealth width={54} /></div>
  <div class="at" style="left:97px;top:222px"><Lamp kind="lights" size={24} /></div>
  <div class="at" style="left:138px;top:232px" role="img" aria-label="Fuel {Math.round(car.fuel)}%"><Icon name="gas-station" size={24} /></div>
  <div class="at" style="left:179px;top:222px"><Lamp kind="handbrake" size={24} /></div>
</Dial>
<div class="at" style="left:350px;top:270px"><Lamp kind="engine" size={30} /></div>
<div class="at" style="left:78px;top:270px"><Lamp kind="belt" size={28} /></div>

<style>
  .signal {
    top: 130px;
    width: 38px;
    height: 38px;
    border-radius: 50%;
    background: rgba(245, 243, 236, 0.13);
    display: flex;
    align-items: center;
    justify-content: center;
  }
</style>
