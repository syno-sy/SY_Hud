<script lang="ts">
  import Icon from '../lib/Icon.svelte'
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import { glass } from '../lib/theme'
  import { clamp, STATS } from './stats'

  let { attached = false }: { attached?: boolean } = $props()
  const theme = $derived(glass(settings.statusTheme, settings.statusFill, settings.statusBlur))
  const percent = $derived(settings.statusStyle === 'Ring percentage')
  const span = $derived(percent ? 75 : 100)
</script>

<div class={['glass status', { attached }]} style={theme.css}>
  {#each STATS.filter(([key]) => hud.status[key] !== false) as [key, icon] (key)}
    {const value = $derived(clamp(hud.status[key] || 0))}
    {const color = $derived(settings.colors[key])}
    <div class={["stat", { cut: !settings.statusFill && !settings.statusBlur }]} role="img" aria-label="{key} {Math.round(value)}%">
      {#if settings.statusStyle === 'Line'}
        <Icon name={icon} {color} />
        <div class="line"><i style="background:{color};opacity:.26"></i><i style="background:{color};width:{value}%"></i></div>
      {:else}
        <svg width="44" height="44" viewBox="0 0 48 48" fill="none" stroke={color} stroke-width="4">
          <g transform="rotate({percent ? 135 : -90} 24 24)">
            <circle cx="24" cy="24" r="20.5" pathLength="100" stroke-opacity=".26" stroke-dasharray="{span} 200" />
            <circle class="fill" cx="24" cy="24" r="20.5" pathLength="100" stroke-linecap="round" stroke-dasharray="{(span * value) / 100} 200" opacity={value > 0 ? 1 : 0} />
          </g>
        </svg>
        {#if percent}<b>{Math.round(value)}</b>{/if}
        <div class={['icon', { percent }]}><Icon name={icon} size={percent ? 13 : 20} {color} /></div>
      {/if}
    </div>
  {/each}
</div>

<style>
  .status {
    width: 340px;
    height: 64px;
    padding: 0 13px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    border-radius: 12px;
  }
  .attached {
    border-radius: 0 0 12px 12px;
  }
  .stat {
    position: relative;
    width: 44px;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 8px;
  }
  .fill {
    transition: stroke-dasharray 0.3s;
  }
  .line {
    position: relative;
    width: 44px;
    height: 5px;
    border-radius: 3px;
    overflow: hidden;
  }
  .line i {
    position: absolute;
    inset: 0;
    transition: width 0.3s;
  }
  b {
    position: absolute;
    top: 12px;
    font-size: 15px;
    line-height: 16px;
    font-weight: 800;
  }
  .icon {
    position: absolute;
    top: 12px;
  }
  .percent {
    top: 31px;
  }
</style>
