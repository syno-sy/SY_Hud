<script lang="ts">
  import Icon, { type IconName } from '../lib/Icon.svelte'
  import { hud } from '../lib/state.svelte'
  import { lit } from './values.svelte'

  type Kind = 'left' | 'right' | 'lights' | 'handbrake' | 'engine' | 'belt'
  const LAMPS: Record<Kind, [IconName, string, string]> = {
    left: ['arrow-left-bold', '#7FE0A0', 'Left signal'],
    right: ['arrow-right-bold', '#7FE0A0', 'Right signal'],
    lights: ['car-light-high', '#F5F3EC', 'Headlights'],
    handbrake: ['car-brake-alert', '#FF6B6B', 'Handbrake'],
    engine: ['engine', '#FFD23F', 'Engine warning'],
    belt: ['seatbelt', '#FF6B6B', 'Seatbelt warning'],
  }
  let { kind, size }: { kind: Kind; size: number } = $props()
  const on = $derived(kind === 'engine' ? hud.vehicle.engineHealth < 40 : kind === 'belt' ? hud.vehicle.hasBelt && !hud.vehicle.belt : hud.vehicle[kind])
  const lamp = $derived(LAMPS[kind])
</script>

<div class={{ blink: on && (kind === 'left' || kind === 'right') }} style="opacity:{lit(on)}" role="img" aria-label="{lamp[2]} {on ? 'on' : 'off'}">
  <Icon name={lamp[0]} {size} color={on ? lamp[1] : '#F5F3EC'} />
</div>

<style>
  .blink {
    animation: blink 0.8s steps(1) infinite;
  }
  @keyframes blink {
    50% {
      opacity: 0.25;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    .blink {
      animation: none;
    }
  }
</style>
