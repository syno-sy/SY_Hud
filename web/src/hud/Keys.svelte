<script lang="ts">
  import Icon from '../lib/Icon.svelte'
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import { glass } from '../lib/theme'

  const theme = $derived(glass(settings.keysTheme, settings.keysFill, settings.keysBlur))
  const square = $derived(settings.keysStyle === 'Square')
</script>

<div class={['keys', { square }]} style={theme.css}>
  {#each hud.keys as item (item.name)}
    {#if square}
      <div class="wide" role="img" aria-label="{item.name}, {item.key}"><b class="glass">{item.name}</b><b class="glass">{item.key}</b></div>
    {:else}
      <div class="key" role="img" aria-label="{item.name}, {item.key}">
        <div class={['glass disc', { cut: !settings.keysFill && !settings.keysBlur }]}><Icon name={item.icon} size={26} /></div>
        <span class={{ light: theme.light }}>{item.key}</span>
      </div>
    {/if}
  {/each}
</div>

<style>
  .keys {
    display: flex;
    flex-direction: column;
    gap: 10px;
  }
  .square {
    gap: 16px;
  }
  .wide {
    display: flex;
    gap: 3px;
  }
  .wide b {
    min-width: 48px;
    height: 45px;
    padding: 0 10px;
    border-radius: 3px 8px 8px 3px;
    text-align: center;
    text-transform: uppercase;
    font-size: 16px;
    line-height: 45px;
    font-weight: 800;
  }
  .wide b:first-child {
    flex: 1;
    min-width: 105px;
    border-radius: 8px 3px 3px 8px;
  }
  .key {
    position: relative;
    width: 60px;
    height: 52px;
  }
  .disc {
    width: 52px;
    height: 52px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  span {
    position: absolute;
    right: 0;
    bottom: 0;
    min-width: 26px;
    height: 20px;
    padding: 0 4px;
    border-radius: 5px;
    background: rgba(58, 56, 62, 0.9);
    text-shadow: 0 1px 2px rgba(8, 18, 24, 0.7);
    text-align: center;
    font-size: 14px;
    line-height: 20px;
    font-weight: 800;
  }
  .light {
    background: rgba(255, 255, 255, 0.3);
  }
</style>
