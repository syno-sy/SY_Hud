<script lang="ts">
  import { untrack } from 'svelte'
  import { compassMarks, unwrap } from '../lib/logic'
  import { heading, settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import { glass } from '../lib/theme'

  const W = 600
  const H = 38
  const SLANT = 22
  const R = 20
  const theme = $derived(glass(settings.infoTheme, settings.infoFill, settings.infoBlur))
  const STEP = 3.8 // px per degree
  let last = untrack(() => heading(hud.location))
  const facing = $derived((last = unwrap(last, heading(hud.location))))
  const marks = $derived(compassMarks(facing))

  // Same outline as the blur: a box with round lower corners whose sides lean in towards the bottom
  const lean = (px: number, y: number) => {
    const inset = (SLANT * y) / H
    return `${px < W / 2 ? px + inset : px - inset} ${y}`
  }
  const c = R * 0.448 // distance of the Bezier handles from the corner of a circle
  const outline = `M0 0L${lean(0, H - R)}C${lean(0, H - c)} ${lean(c, H)} ${lean(R, H)}L${lean(W - R, H)}C${lean(W - c, H)} ${lean(W, H - c)} ${lean(W, H - R)}L${W} 0z`
</script>

<div class="glass compass" style="{theme.css};--slant:{SLANT}">
  <svg width={W} height={H}>
    <path d={outline} fill="var(--panel)" stroke={settings.infoFill || settings.infoBlur ? 'rgba(255,255,255,.12)' : 'none'} />
  </svg>
  <svg class="marks" width={W} height={H} text-anchor="middle">
    <g class="strip" style="transform:translateX({W / 2 - facing * STEP}px)">
      {#each marks as mark (mark.at)}
        <rect x={mark.at * STEP - 1} width="2" height="6" fill={mark.name ? 'var(--ink)' : 'var(--soft)'} />
        <text class={{ name: mark.name }} x={mark.at * STEP} y="22">{mark.name ?? mark.deg}</text>
      {/each}
    </g>
    <rect x={W / 2 - 1.5} width="3" height="7" fill="#FF4B45" />
    <path d="M{W / 2} {H - 5}l9 5h-18z" fill="var(--soft)" />
  </svg>
</div>

<style>
  .compass {
    position: relative;
    width: 600px;
    height: 38px;
    border-radius: 0 0 20px 20px;
    /* The outline above is filled instead */
    background: none;
    box-shadow: none;
  }
  .marks {
    position: absolute;
    inset: 0;
    mask-image: linear-gradient(90deg, transparent 20px, #000 120px, #000 480px, transparent 580px);
    mask-size: 600px 38px;
  }
  .strip {
    transition: transform 0.15s linear;
  }
  text {
    fill: var(--soft);
    font-size: 13px;
    font-weight: 700;
  }
  .name {
    fill: var(--ink);
    font-size: 14px;
    font-weight: 800;
  }
</style>
