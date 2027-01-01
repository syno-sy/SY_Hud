<script lang="ts">
  import { fly } from 'svelte/transition'
  import { arc } from '../lib/gauge'
  import Icon from '../lib/Icon.svelte'
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import { glass } from '../lib/theme'

  const RANGES = ['Whisper', 'Normal', 'Shout']
  const theme = $derived(glass(settings.infoTheme, settings.infoFill, settings.infoBlur))
  const range = $derived(hud.voice.range)
  let changed = $state(false)
  let shown: number | undefined

  // Names the new range for a moment, but not the one the player starts with
  $effect(() => {
    const first = shown === undefined
    shown = range
    if (first) return
    changed = true
    const timer = setTimeout(() => (changed = false), 2500)
    return () => clearTimeout(timer)
  })
</script>

<div class="voice" style={theme.css}>
  <div class={['glass disc', { on: hud.voice.radio }]} role="img" aria-label="Radio {hud.voice.radio ? 'on' : 'off'}"><Icon name="radio-handheld" /></div>
  <div class="mic">
    <div class={['glass disc', { on: hud.voice.talking }]} role="img" aria-label={hud.voice.talking ? 'Talking' : 'Not talking'}><Icon name="microphone" size={26} /></div>
    <!-- Dark while silent, so the lit segments also say that others can hear you -->
    <svg width="72" height="72" fill="none" stroke-width="5" stroke-linecap="round" role="img" aria-label="Voice range {RANGES[range - 1]}">
      {#each RANGES as name, i (name)}<path class={{ lit: i < range && (hud.voice.talking || changed) }} d={arc(36, 36, 32, -160 + i * 50, -120 + i * 50)} />{/each}
    </svg>
    {#if hud.voice.key}<b class="key">{hud.voice.key}</b>{/if}
    {#if changed}
      <div class="label" role="status" transition:fly={{ x: -28, duration: 300 }}>
        {#key range}<span in:fly={{ y: 10, duration: 200 }}>{RANGES[range - 1]}</span>{/key}
      </div>
    {/if}
  </div>
</div>

<style>
  .voice {
    position: absolute;
    left: 356px;
    bottom: 4px;
    display: flex;
    flex-direction: column;
    gap: 20px;
  }
  .disc {
    width: 52px;
    height: 52px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    transition:
      background 0.15s,
      color 0.15s;
  }
  .disc.on {
    background: var(--primary);
    color: var(--on-primary);
  }
  .mic {
    position: relative;
    width: 52px;
  }
  svg {
    position: absolute;
    left: -10px;
    top: -10px;
  }
  path {
    stroke: rgba(14, 29, 36, 0.7);
    transition: stroke 0.2s;
  }
  .lit {
    stroke: var(--primary);
  }
  .key {
    position: absolute;
    right: -8px;
    bottom: -4px;
    min-width: 22px;
    height: 20px;
    padding: 0 5px;
    border-radius: 5px;
    background: rgba(58, 56, 62, 0.95);
    text-align: center;
    font-size: 12px;
    line-height: 20px;
    font-weight: 800;
  }
  .label {
    position: absolute;
    left: 72px;
    top: 10px;
    height: 32px;
    padding: 0 14px;
    border-radius: 16px;
    background: rgba(14, 29, 36, 0.85);
    font-size: 15px;
    line-height: 32px;
    font-weight: 700;
    white-space: nowrap;
  }
  .label span {
    display: block;
  }
</style>
