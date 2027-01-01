<script lang="ts">
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import MapImage from './MapImage.svelte'
  import StatRing from './StatRing.svelte'
  import Status from './Status.svelte'

  /** `height` is the map's height at 340 wide. `preview` draws a picture where the game map would be. */
  let { height = 220, preview = false }: { height?: number; preview?: boolean } = $props()
</script>

{#snippet postal()}
  {#if settings.postal && hud.location.postal}<div class="postal">{hud.location.postal}</div>{/if}
{/snippet}

{#if settings.shape === 'Circular'}
  <div class="circle">
    <div class="hole">{#if preview}<MapImage circular />{/if}{@render postal()}</div>
    <StatRing />
  </div>
{:else}
  <div class="square" style="gap:{settings.attach ? 0 : 8}px">
    <div class="map" style="height:{height}px">{#if preview}<MapImage />{/if}{@render postal()}</div>
    <Status attached={settings.attach} />
  </div>
{/if}

<style>
  .circle {
    position: relative;
    width: 340px;
    height: 340px;
  }
  .hole {
    position: absolute;
    z-index: 1;
    inset: 44px;
  }
  .square {
    width: 340px;
    display: flex;
    flex-direction: column;
  }
  .map {
    position: relative;
  }
  .postal {
    position: absolute;
    left: 50%;
    bottom: 10px;
    transform: translateX(-50%);
    padding: 4px 10px;
    border-radius: 5px;
    background: var(--primary);
    color: var(--on-primary);
    font-size: 16px;
    line-height: 18px;
    font-weight: 800;
  }
</style>
