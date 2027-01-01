<script lang="ts">
  import { untrack } from 'svelte'
  import { fly } from 'svelte/transition'
  import Icon from '../lib/Icon.svelte'
  import { buckle, chime, unbuckle } from '../lib/sounds'
  import { hud } from '../lib/state.svelte'

  /** km/h. Below this you may sit unbuckled in peace. */
  const WARN_ABOVE = 20
  const CHIME_EVERY = 1000

  /** The HUD is on screen: cinematic mode and the menus get the buckle sounds but no warning */
  let { shown }: { shown: boolean } = $props()
  const open = $derived(shown && hud.vehicle.hasBelt && !hud.vehicle.belt)
  const moving = $derived(hud.vehicle.speed > WARN_ABOVE)

  let last = untrack(() => hud.vehicle.belt)
  $effect(() => {
    if (hud.vehicle.belt === last) return
    last = hud.vehicle.belt
    if (!hud.vehicle.buckleSound) return
    if (last) buckle()
    else unbuckle()
  })

  // A steady beat that skips while slow, so hovering around the limit cannot make it stutter
  $effect(() => {
    if (!open) return
    const timer = setInterval(() => moving && chime(), CHIME_EVERY)
    return () => clearInterval(timer)
  })
</script>

{#if open && moving}
  <div class="alert" role="alert" transition:fly={{ y: 20, duration: 250 }}>
    <span><Icon name="seatbelt" size={26} /></span>
    Fasten your seatbelt
  </div>
{/if}

<style>
  .alert {
    position: absolute;
    left: 50%;
    bottom: 110px;
    translate: -50% 0;
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 7px 22px 7px 7px;
    border-radius: 26px;
    background: rgba(52, 12, 18, 0.82);
    box-shadow: inset 0 0 0 1px rgba(255, 93, 98, 0.55);
    font-size: 19px;
    font-weight: 700;
  }
  span {
    padding: 6px;
    border-radius: 50%;
    background: #ff5d62;
    animation: pulse 1s ease-in-out infinite;
  }
  @keyframes pulse {
    50% {
      background: #8e2530;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    span {
      animation: none;
    }
  }
</style>
