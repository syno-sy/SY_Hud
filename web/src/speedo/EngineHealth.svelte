<script lang="ts">
  import Icon from '../lib/Icon.svelte'
  import Bar from './Bar.svelte'
  import { car } from './values.svelte'

  let { width }: { width: number } = $props()
</script>

<div class="row" style="gap:7px;color:{car.engineColor}" role="img" aria-label="Engine health {car.engine}%">
  <Icon name="engine" size={18} /><Bar {width} height={5} value={car.engine} color={car.engineColor} /><span class="t" style="font-size:14px">{car.engine}%</span>
</div>
