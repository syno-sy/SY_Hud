<script lang="ts">
  import { clamp } from '../hud/stats'
  import { CY, DIM, RD, seq, WH } from '../lib/gauge'
  import Icon from '../lib/Icon.svelte'
  import { hud } from '../lib/state.svelte'
  import Bar from './Bar.svelte'
  import EngineHealth from './EngineHealth.svelte'
  import Lamp from './Lamp.svelte'
  import { car } from './values.svelte'

  const emergency = $derived(hud.vehicle.kind === 'emergency')
</script>

<div class="cut">
  {#if car.nitro > 0}
    <div class="at nitro" style="left:6px;top:96px;background:{DIM}" role="img" aria-label="Nitrous {Math.round(car.nitro)}%"><div style="height:{car.nitro}%"></div></div>
    <div class="at t mid" style="left:-4px;top:238px;width:32px;font-size:14px">N<small>2</small>O</div>
  {/if}
  <div class="at row" style="left:42px;top:{emergency ? 6 : 46}px;width:338px;justify-content:space-between">
    <Lamp kind="left" size={26} /><Lamp kind="lights" size={26} /><Lamp kind="handbrake" size={26} /><Lamp kind="right" size={26} />
  </div>
  {#if emergency}
    <div class={['at row siren', { on: hud.vehicle.siren }]} role="img" aria-label="Siren {hud.vehicle.siren ? 'on' : 'off'}"><i style="background:{RD}"></i><Icon name="alarm-light" size={26} /><i style="background:#58B8FF"></i></div>
  {/if}
  <div class="at row" style="left:42px;top:84px;gap:12px" role="img" aria-label="Fuel {Math.round(car.fuel)}%"><Bar width={298} height={9} value={car.fuel} color={WH} /><Icon name="gas-station" size={28} /></div>
  <div class="at" style="left:42px;top:124px;width:338px;height:58px;display:flex;gap:6px">
    {#each seq(16) as i (i)}
      <!-- The bar the revs are in fills in gradually -->
      {const lit = $derived(clamp((car.rpm * 16 - i) * 100))}
      <div class="rev" style="background:{i >= 14 ? RD : DIM};opacity:{i >= 14 ? 0.55 + lit * 0.0045 : 1}">{#if i < 14}<div style="background:{CY};opacity:{lit / 100}"></div>{/if}</div>
    {/each}
  </div>
  <div class="at row" style="left:42px;top:196px;width:338px;height:52px;gap:8px">
    <div class="t speed" style="font-size:58px">{car.speed}</div>
    <div class="t" style="font-size:17px;flex:1;align-self:flex-end;padding-bottom:6px">{car.unit}</div>
    <div class="tile t b" style="width:62px;font-size:27px">{hud.vehicle.gear}</div>
    {#if car.engine < 40}<div class="tile" style="width:46px"><Lamp kind="engine" size={28} /></div>{/if}
    <div class="tile" style="width:46px"><Lamp kind="belt" size={28} /></div>
  </div>
  <div class="at tile" style="left:42px;top:262px;height:auto;padding:9px 13px"><EngineHealth width={96} /></div>
</div>

<style>
  .rev {
    flex: 1;
    border-radius: 5px;
    overflow: hidden;
  }
  .rev div {
    height: 100%;
  }
  .siren {
    left: 42px;
    top: 44px;
    width: 338px;
    gap: 14px;
  }
  .siren i {
    flex: 1;
    height: 5px;
    border-radius: 3px;
    opacity: 0.4;
  }
  .siren.on i {
    animation: siren 0.7s steps(1) infinite;
  }
  .siren.on i:last-child {
    animation-delay: -0.35s;
  }
  @keyframes siren {
    50% {
      opacity: 1;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    .siren.on i {
      animation: none;
      opacity: 1;
    }
  }
  .nitro {
    width: 10px;
    height: 134px;
    border-radius: 5px;
    overflow: hidden;
    display: flex;
    align-items: flex-end;
  }
  .nitro div {
    width: 100%;
    background: #bbe64a;
    transition: height 0.2s;
  }
</style>
