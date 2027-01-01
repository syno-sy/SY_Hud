<script lang="ts">
  import { WH } from '../lib/gauge'
  import Icon from '../lib/Icon.svelte'
  import { hud } from '../lib/state.svelte'
  import Dial from './Dial.svelte'
  import EngineHealth from './EngineHealth.svelte'
  import Round from './Round.svelte'
  import { car } from './values.svelte'
</script>

<Dial>
  <Round x={150} y={62} name="Anchor" icon="anchor" on={hud.vehicle.anchor} color="#6FB1FF" />
  <Round x={62} y={148} name="Seatbelt warning" icon="seatbelt" on={!hud.vehicle.belt} color="#FF6B6B" />
  <Round x={238} y={148} name="Lights" icon="car-light-high" on={hud.vehicle.lights} color={WH} />
  <div class="at t speed mid" style="left:80px;top:104px;width:140px;font-size:66px">{car.speed}</div>
  <div class="at t mid" style="left:100px;top:174px;width:100px;font-size:17px;opacity:.65">{car.unit}</div>
  <div class="at row" style="left:50px;top:200px;width:200px;justify-content:center"><EngineHealth width={54} /></div>
  <div class="at" style="left:138px;top:232px" role="img" aria-label="Fuel {Math.round(car.fuel)}%"><Icon name="gas-station" size={24} /></div>
</Dial>
