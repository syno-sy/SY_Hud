<script lang="ts">
  import { RD } from '../lib/gauge'
  import Icon from '../lib/Icon.svelte'
  import { hud } from '../lib/state.svelte'
  import Dial from './Dial.svelte'
  import EngineHealth from './EngineHealth.svelte'
  import Round from './Round.svelte'
  import { car } from './values.svelte'

  const BLUE = '#6FB1FF'
</script>

<Dial>
  <!-- Artificial horizon: stays level with the ground while the aircraft banks -->
  <svg class="at" width="300" height="300" fill="none">
    <path d="M28 150H122L150 134L178 150H272" stroke={RD} stroke-width="3" stroke-linejoin="round" style="transform:rotate({-hud.vehicle.roll}deg);transform-origin:150px 150px;transition:transform .12s linear" />
  </svg>
  <div class="at t speed mid" style="left:70px;top:54px;width:160px;font-size:38px" role="img" aria-label="Altitude {car.altitude} {car.altitudeUnit}">{car.altitude}</div>
  <div class="at t mid" style="left:110px;top:100px;width:80px;font-size:15px;opacity:.65">Alt {car.altitudeUnit}</div>
  <Round x={82} y={106} name="Seatbelt" text="Belt" on={hud.vehicle.belt} />
  <Round x={218} y={106} name="Lights" text="Light" on={hud.vehicle.lights} />
  <div class="at t speed mid" style="left:90px;top:156px;width:120px;font-size:38px">{car.speed}</div>
  <div class="at t mid" style="left:110px;top:197px;width:80px;font-size:15px;opacity:.65">{car.unit}</div>
  {#if hud.vehicle.kind === 'helicopter'}
    <Round x={74} y={196} name="Climbing" text="Lift" on={hud.vehicle.lift} color={BLUE} />
    <Round x={226} y={196} name="Hovering" text="Hover" on={hud.vehicle.hover} color={BLUE} />
  {:else}
    <Round x={74} y={196} name="Automatic speed" text="Auto" on={hud.vehicle.cruise} color={BLUE} />
    <Round x={226} y={196} name="Climbing" text="Lift" on={hud.vehicle.lift} color={BLUE} />
  {/if}
  <div class="at row" style="left:50px;top:217px;width:200px;justify-content:center"><EngineHealth width={42} /></div>
  <div class="at" style="left:138px;top:239px" role="img" aria-label="Fuel {Math.round(car.fuel)}%"><Icon name="gas-station" size={24} /></div>
</Dial>
