<script lang="ts">
  import Icon, { type IconName } from '../lib/Icon.svelte'

  // Round lamp of the aircraft and boat dials. `x` and `y` are its centre.
  let { x, y, on, name, text, icon, color = '#F5F3EC' }: { x: number; y: number; on: boolean; name: string; text?: string; icon?: IconName; color?: string } = $props()
</script>

<div class={['at t', { on }]} style="left:{x - 25}px;top:{y - 25}px;--lamp:{color}" role="img" aria-label="{name} {on ? 'on' : 'off'}">
  {#if icon}<Icon name={icon} size={26} />{:else}{text}{/if}
</div>

<style>
  div {
    width: 50px;
    height: 50px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 14px;
    background: rgba(245, 243, 236, 0.07);
    color: rgba(245, 243, 236, 0.45);
  }
  .on {
    background: color-mix(in srgb, var(--lamp) 24%, transparent);
    color: var(--lamp);
  }
</style>
