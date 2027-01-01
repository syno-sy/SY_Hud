<script lang="ts">
  import type { Component } from 'svelte'
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import Aircraft from './Aircraft.svelte'
  import Bicycle from './Bicycle.svelte'
  import Boat from './Boat.svelte'
  import Circular from './Circular.svelte'
  import Drift from './Drift.svelte'
  import Motorcycle from './Motorcycle.svelte'
  import Rectangular from './Rectangular.svelte'
  import Sport from './Sport.svelte'
  import SportPlus from './SportPlus.svelte'

  const STYLES: Record<string, Component> = { Rectangular, Circular, Sport, 'Sport Plus': SportPlus, Drift, Motorcycle }
  /** Vehicles no car gauge fits. The player's style never applies to these. */
  const OWN: Record<string, Component> = { bicycle: Bicycle, boat: Boat, helicopter: Aircraft, plane: Aircraft }
  /** What "Automatic" picks; everything else gets Rectangular */
  const AUTO: Record<string, Component> = { sport: Sport, motorcycle: Motorcycle }

  /** `preview`: always the chosen style, for the settings menu */
  let { preview = false }: { preview?: boolean } = $props()
  const kind = $derived(preview ? 'car' : hud.vehicle.kind)
  const Gauge = $derived(OWN[kind] ?? STYLES[settings.speedo] ?? AUTO[kind] ?? Rectangular)
</script>

<div class="speedo"><Gauge /></div>

<style>
  .speedo {
    position: relative;
    width: 380px;
    height: 300px;
    text-shadow:
      0 1px 3px rgba(8, 18, 24, 0.85),
      0 0 12px rgba(8, 18, 24, 0.45);
  }
  .speedo :global(.tile) {
    height: 48px;
    border-radius: 9px;
    background: rgba(14, 29, 36, 0.72);
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .speedo :global(.speed) {
    letter-spacing: -0.04em;
    font-variant-numeric: tabular-nums;
  }
  .speedo :global(small) {
    font-size: 0.7em;
  }
</style>
