<script lang="ts">
  import { arc } from '../lib/gauge'
  import Icon from '../lib/Icon.svelte'
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import { glass } from '../lib/theme'
  import { clamp, STATS } from './stats'

  const theme = $derived(glass(settings.statusTheme, settings.statusFill, settings.statusBlur))
  const spot = (angle: number) => {
    const a = (angle * Math.PI) / 180
    return `left:${170 + 146 * Math.cos(a) - 15}px;top:${170 + 146 * Math.sin(a) - 15}px`
  }
</script>

<div class="glass ring" style={theme.css}></div>
{#each STATS as [key, icon], i (key)}
  {const start = $derived(-120 + i * 60)}
  {const path = $derived(arc(170, 170, 146, start + 11, start + 49))}
  {const value = $derived(clamp(hud.status[key] || 0))}
  {#if hud.status[key] !== false}<div role="img" aria-label="{key} {Math.round(value)}%">
    <svg class="at" width="340" height="340" fill="none" stroke-linecap="round">
      <path d={path} stroke="rgba(14,29,36,.7)" stroke-width="12" />
      <path d={path} stroke={settings.colors[key]} stroke-opacity=".3" stroke-width="7" />
      <path class="fill" d={path} pathLength="100" stroke={settings.colors[key]} stroke-width="7" stroke-dasharray="{value} 200" opacity={value > 0 ? 1 : 0} />
    </svg>
    <div class="at icon" style={spot(start)}><Icon name={icon} size={17} color={settings.colors[key]} /></div>
  </div>{/if}
{/each}

<style>
  /* The middle is cut out: the game draws the map behind this page */
  .ring {
    position: absolute;
    inset: 3px;
    --hole: 126;
    border-radius: 50%;
    -webkit-mask: radial-gradient(circle, transparent 125.5px, #000 126px);
    mask: radial-gradient(circle, transparent 125.5px, #000 126px);
  }
  .at {
    left: 0;
    top: 0;
  }
  .fill {
    transition: stroke-dasharray 0.3s;
  }
  .icon {
    width: 30px;
    height: 30px;
    border-radius: 50%;
    background: #0e1d24;
    display: flex;
    align-items: center;
    justify-content: center;
  }
</style>
