<script lang="ts">
  import { mapLayout } from '../lib/logic'
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import Location from './Location.svelte'
  import MapFrame from './MapFrame.svelte'
  import Status from './Status.svelte'
  import Voice from './Voice.svelte'

  let { scale }: { scale: number } = $props()
  const circular = $derived(settings.shape === 'Circular')
  const gap = $derived(settings.attach ? 0 : 8)
  const box = $derived(mapLayout(hud.map, circular, gap, scale))
  const mapShown = $derived(hud.inVehicle || settings.mapOnFoot)
  const inset = $derived(circular ? 44 : 0)
  const height = $derived(circular ? 340 : box.h / box.k + gap + 64)
</script>

<!-- Sized to the whole block, so everything inside lines up with its bottom edge -->
<div class="block" style="left:{box.x - inset * box.k}px;top:{box.y - inset * box.k}px;height:{height}px;transform:scale({box.k})">
  <div class="stack">
    <Location />
    {#if mapShown}<MapFrame height={box.h / box.k} />{:else}<Status />{/if}
  </div>
  <Voice />
</div>

<style>
  .block {
    position: absolute;
    width: 340px;
    transform-origin: 0 0;
  }
  .stack {
    position: absolute;
    left: 0;
    bottom: 0;
    display: flex;
    flex-direction: column;
    gap: 8px;
  }
</style>
