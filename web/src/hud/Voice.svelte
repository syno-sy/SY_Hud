<script lang="ts">
  import Icon from '../lib/Icon.svelte'
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import { glass } from '../lib/theme'

  const theme = $derived(glass(settings.infoTheme, settings.infoFill, settings.infoBlur))
</script>

<div class="voice" style={theme.css}>
  <div class={['glass disc', { on: hud.voice.radio }]} role="img" aria-label="Radio {hud.voice.radio ? 'on' : 'off'}"><Icon name="radio-handheld" /></div>
  <div class={['glass disc', { on: hud.voice.talking }]} role="img" aria-label={hud.voice.talking ? 'Talking' : 'Not talking'}><Icon name="microphone" size={26} /></div>
  <div class="range" role="img" aria-label="Voice range {hud.voice.range} of 3">
    {#each [1, 2, 3] as step (step)}<i class={{ lit: step <= hud.voice.range }}></i>{/each}
  </div>
</div>

<style>
  .voice {
    position: absolute;
    left: 352px;
    bottom: 0;
    display: flex;
    flex-direction: column;
    gap: 10px;
  }
  .disc {
    width: 52px;
    height: 52px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .disc.on {
    background: var(--primary);
    color: var(--on-primary);
  }
  .range {
    display: flex;
    gap: 4px;
  }
  .range i {
    flex: 1;
    height: 6px;
    border-radius: 3px;
    background: rgba(14, 29, 36, 0.7);
  }
  .range .lit {
    background: var(--primary);
  }
</style>
