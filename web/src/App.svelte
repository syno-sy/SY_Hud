<script lang="ts">
  import { untrack } from 'svelte'
  import Belt from './hud/Belt.svelte'
  import Compass from './hud/Compass.svelte'
  import Info from './hud/Info.svelte'
  import Keys from './hud/Keys.svelte'
  import MapBlock from './hud/MapBlock.svelte'
  import { startBlur } from './lib/blur'
  import { save, settings } from './lib/settings.svelte'
  import { hud, listen, post } from './lib/state.svelte'
  import Settings from './settings/Settings.svelte'
  import Speedo from './speedo/Speedo.svelte'

  /** True for `npm run dev` and `npm run build:demo` */
  const TEST = import.meta.env.MODE !== 'production'

  // The whole UI is laid out for a 1080-high screen and scaled as one piece.
  // Wider screens simply get a wider stage.
  let width = $state(window.innerWidth)
  let height = $state(window.innerHeight)
  const scale = $derived(height / 1080)

  const shown = $derived(hud.visible && !hud.settingsOpen && !settings.cinematic && !(settings.hideIdle && hud.idle))

  let canvas: HTMLCanvasElement
  /** Drawn by Dev.svelte: stands in for the game picture */
  let picture = $state<HTMLCanvasElement>()
  let blur: ReturnType<typeof startBlur> | undefined

  $effect(() => {
    if (TEST && !picture) return
    const source = picture
    // Untracked: moving the slider must not build the blur again
    blur = untrack(() => startBlur(canvas, () => settings.blur, source))
    return blur.stop
  })
  $effect(() => {
    const stop = listen()
    post('ready')
    return stop
  })
  // Runs at start and after every change, so Lua always knows the player's choices
  $effect(() => {
    save()
    post('settings', $state.snapshot(settings))
    blur?.restyle()
  })

  function close() {
    hud.settingsOpen = false
    post('closeSettings')
  }
</script>

<svelte:window bind:innerWidth={width} bind:innerHeight={height} />

<!-- Test background and controls; left out of the build for the game -->
{#if TEST}
  {#await import('./dev/Dev.svelte') then { default: Dev }}<Dev {scale} bind:picture />{/await}
{/if}

<canvas bind:this={canvas}></canvas>

<div class="stage" style="width:{width / scale}px;transform:scale({scale})">
  {#if shown}
    {#if settings.compass && settings.compassType === 'Detailed'}<div class="compass"><Compass /></div>{/if}
    <div class="right">
      <Info />
      {#if settings.keysShow}<Keys />{/if}
    </div>
    <MapBlock {scale} />
    {#if hud.inVehicle}<div class="speedo"><Speedo /></div>{/if}
  {/if}
  {#if hud.inVehicle && hud.visible}<Belt {shown} />{/if}
  {#if settings.cinematic && hud.visible && !hud.settingsOpen}<div class="bar" style="top:0"></div><div class="bar" style="bottom:0"></div>{/if}
  {#if hud.settingsOpen}<Settings onclose={close} />{/if}
</div>

<style>
  canvas {
    position: fixed;
    left: 0;
    top: 0;
    pointer-events: none;
  }
  .stage {
    position: fixed;
    left: 0;
    top: 0;
    height: 1080px;
    transform-origin: 0 0;
    overflow: hidden;
  }
  .compass {
    position: absolute;
    left: 50%;
    top: 0;
    transform: translateX(-50%);
  }
  .right {
    position: absolute;
    right: 20px;
    top: 20px;
    transform: scale(0.84);
    transform-origin: 100% 0;
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: 14px;
  }
  .speedo {
    position: absolute;
    right: 20px;
    bottom: 20px;
    transform: scale(0.76);
    transform-origin: 100% 100%;
  }
  .bar {
    position: absolute;
    left: 0;
    right: 0;
    height: 120px;
    background: #000;
  }
</style>
