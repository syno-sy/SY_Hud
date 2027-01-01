<script lang="ts">
  import type { Snippet } from 'svelte'
  import { arc, CY, RD, WH } from '../lib/gauge'
  import { car } from './values.svelte'

  // Round dial shared by the car, aircraft and boat gauges: revs around the edge, fuel at the bottom
  let { children }: { children: Snippet } = $props()
  const RPM = arc(150, 150, 134, 135, 405)
  const FUEL = arc(150, 150, 134, 60, 120)
</script>

<div class="at" style="left:80px;top:0;width:300px;height:300px">
  <svg class="at" width="300" height="300" fill="none" stroke-linecap="round">
    <circle cx="150" cy="150" r="148" fill="#0E1D24" fill-opacity=".78" />
    <path d={RPM} stroke={WH} stroke-width="9" stroke-opacity=".16" />
    <path d={arc(150, 150, 134, 371, 405)} stroke={RD} stroke-width="9" stroke-opacity={car.rpm > 0.87 ? 1 : 0.6} />
    <path d={RPM} pathLength="100" stroke={CY} stroke-width="9" stroke-dasharray="{car.rpm * 100} 200" opacity={car.rpm > 0 ? 1 : 0} />
    <path d={FUEL} stroke={WH} stroke-width="7" stroke-opacity=".24" />
    <!-- Negative offset: fuel empties from the right end -->
    <path d={FUEL} pathLength="100" stroke={WH} stroke-width="7" stroke-dasharray="{car.fuel} 200" stroke-dashoffset={car.fuel - 100} opacity={car.fuel > 0 ? 1 : 0} />
  </svg>
  {@render children()}
</div>
