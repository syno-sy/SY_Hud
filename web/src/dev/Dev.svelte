<script lang="ts">
  // Stand-in for the game: draws the background and map, and sends the same messages Lua will.
  // Also the live demo in the docs (npm run build:demo).
  import MapImage from '../hud/MapImage.svelte'
  import Icon, { type IconName } from '../lib/Icon.svelte'
  import { mapLayout } from '../lib/logic'
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import background from './dev-bg.webp'

  let { scale, picture = $bindable() }: { scale: number; picture?: HTMLCanvasElement } = $props()
  const send = (action: string, data: unknown) => window.postMessage({ action, data }, '*')

  const circular = $derived(settings.shape === 'Circular')
  const box = $derived(mapLayout(hud.map, circular, settings.attach ? 0 : 8, scale))
  const mapShown = $derived(hud.visible && !hud.settingsOpen && !settings.cinematic && (hud.inVehicle || settings.mapOnFoot))

  // Starts closed where it would cover the HUD
  let open = $state(window.innerWidth >= 900)
  let driving = $state(false)
  let chosen = $state('Car')

  /** Top speed (km/h), and what is different from a car */
  const VEHICLES: Record<string, { icon: IconName; kind: string; top: number; belt?: boolean }> = {
    Car: { icon: 'car-side', kind: 'car', top: 180, belt: true },
    'Sports car': { icon: 'car-sports', kind: 'sport', top: 300, belt: true },
    Drift: { icon: 'car-traction-control', kind: 'car', top: 140, belt: true },
    Police: { icon: 'police-badge', kind: 'emergency', top: 220, belt: true },
    Ambulance: { icon: 'ambulance', kind: 'emergency', top: 160, belt: true },
    Motorcycle: { icon: 'motorbike', kind: 'motorcycle', top: 260 },
    Bicycle: { icon: 'bicycle', kind: 'bicycle', top: 40 },
    Boat: { icon: 'sail-boat', kind: 'boat', top: 110 },
    Helicopter: { icon: 'helicopter', kind: 'helicopter', top: 240 },
    Plane: { icon: 'airplane', kind: 'plane', top: 420 },
  }

  function enter(name: string) {
    const { kind, top, belt = false } = VEHICLES[name]
    const flying = kind === 'helicopter' || kind === 'plane'
    chosen = name
    settings.speedo = name === 'Drift' ? 'Drift' : 'Automatic'
    send('vehicle', { kind, hasBelt: belt, belt: true, speed: Math.round(top * 0.45), rpm: 0.69, gear: 'D3', siren: kind === 'emergency', anchor: false, altitude: flying ? 640 : 0, roll: 0, lift: false, hover: false, left: false, right: false })
    send('inVehicle', true)
  }

  function walk() {
    chosen = 'On foot'
    driving = false
    send('inVehicle', false)
  }

  $effect(() => {
    send('visible', true)
    send('inVehicle', true)
  })

  /** The background as it covers the window, for the blur to read like the game picture */
  function capture(event: Event) {
    const image = event.currentTarget as HTMLImageElement
    const made = document.createElement('canvas')
    made.width = window.innerWidth
    made.height = window.innerHeight
    const cover = Math.max(made.width / image.naturalWidth, made.height / image.naturalHeight)
    const [w, h] = [image.naturalWidth * cover, image.naturalHeight * cover]
    made.getContext('2d')!.drawImage(image, (made.width - w) / 2, (made.height - h) / 2, w, h)
    picture = made
  }

  // Rough drive: speed up through the gears, then slow down
  $effect(() => {
    if (!driving) return
    const { top, kind } = VEHICLES[chosen]
    let t = 0
    const timer = setInterval(() => {
      t += 0.05
      const speed = (top / 2) * (1 - Math.cos(t / 4))
      const step = top / 6
      const flying = kind === 'helicopter' || kind === 'plane'
      send('vehicle', {
        speed,
        rpm: 0.25 + 0.75 * ((speed % step) / step),
        gear: `D${Math.min(6, 1 + Math.floor(speed / step))}`,
        left: t % 12 < 4,
        driftAngle: Math.abs(60 * Math.sin(t)),
        driftScore: t * 900,
        ...(flying && { altitude: 640 + 220 * Math.sin(t / 3), roll: 24 * Math.sin(t / 2), lift: Math.cos(t / 3) > 0, hover: speed < 7 }),
      })
      send('location', { camera: (t * 15) % 360, character: (t * 10) % 360 })
    }, 50)
    return () => clearInterval(timer)
  })

  const LAMPS = [
    ['left', 'Left signal'],
    ['right', 'Right signal'],
    ['lights', 'Lights'],
    ['handbrake', 'Handbrake'],
    ['cruise', 'Cruise'],
    ['limiter', 'Limiter'],
    ['abs', 'ABS'],
    ['siren', 'Siren'],
    ['anchor', 'Anchor'],
  ] as const
  const VOICE = [
    ['talking', 'Talking'],
    ['radio', 'Radio'],
  ] as const
  const GAUGES = [
    ['speed', 'Speed', 420],
    ['rpm', 'Revs', 1],
    ['fuel', 'Fuel', 100],
    ['nitro', 'Nitrous', 100],
    ['engineHealth', 'Engine health', 100],
    ['roll', 'Bank angle', 60],
  ] as const
  const STATS = ['health', 'armour', 'food', 'water', 'stress', 'stamina'] as const
  const money = (key: 'cash' | 'bank', by: number) => send('money', { [key]: Number(hud.money[key]) + by })
</script>

<img class="bg" src={background} alt="" onload={capture} />
{#if mapShown}
  <div class="map" style="left:{box.x * scale}px;top:{box.y * scale}px;width:{box.w * scale}px;height:{box.h * scale}px"><MapImage {circular} /></div>
{/if}

{#snippet toggle(name: string, on: boolean, change: () => void)}
  <button class={['chip', { on }]} aria-pressed={on} onclick={change}>{name}</button>
{/snippet}
{#snippet slider(name: string, value: number, min: number, max: number, change: (value: number) => void)}
  <label>
    <span>{name}</span><output>{max === 1 ? `${Math.round(value * 100)}%` : Math.round(value)}</output>
    <input type="range" {min} {max} step={max === 1 ? 0.01 : 1} {value} oninput={(e) => change(e.currentTarget.valueAsNumber)} />
  </label>
{/snippet}

{#if !hud.settingsOpen}
  <aside class={['panel', { open }]}>
    <button class="head" onclick={() => (open = !open)} aria-expanded={open}>
      <Icon name="cog" size={18} />Test panel<span><Icon name={open ? 'chevron-left' : 'chevron-right'} size={20} /></span>
    </button>
    {#if open}
      <div class="body">
        <h2>Vehicle</h2>
        <div class="vehicles">
          {#each Object.entries(VEHICLES) as [name, { icon }] (name)}
            <button class={['tile', { on: chosen === name }]} aria-pressed={chosen === name} onclick={() => enter(name)}><Icon name={icon} size={26} />{name}</button>
          {/each}
          <button class={['tile', { on: chosen === 'On foot' }]} aria-pressed={chosen === 'On foot'} onclick={walk}><Icon name="walk" size={26} />On foot</button>
        </div>

        <div class="pair">
          <button class={['main', { on: driving }]} disabled={!hud.inVehicle} onclick={() => (driving = !driving)}><Icon name={driving ? 'stop' : 'play'} size={20} />{driving ? 'Stop' : 'Drive'}</button>
          <button class={['main belt', { off: !hud.vehicle.belt }]} disabled={!hud.inVehicle} onclick={() => send('vehicle', { belt: !hud.vehicle.belt })}><Icon name="seatbelt" size={20} />{hud.vehicle.belt ? 'Unbuckle' : 'Buckle up'}</button>
        </div>

        <h2>Lamps</h2>
        <div class="chips">{#each LAMPS as [key, name] (key)}{@render toggle(name, hud.vehicle[key], () => send('vehicle', { [key]: !hud.vehicle[key] }))}{/each}</div>

        <h2>Money</h2>
        <div class="pair">
          <button class="money" onclick={() => money('bank', 5000)}>Payday <b class="in">+$5,000</b></button>
          <button class="money" onclick={() => money('cash', -12)}>Buy coffee <b class="out">−$12</b></button>
        </div>

        <h2>Screen</h2>
        <div class="chips">
          <button class="chip" onclick={() => send('settingsOpen', true)}>Open settings</button>
          {@render toggle('Round map', circular, () => (settings.shape = circular ? 'Square' : 'Circular'))}
          {@render toggle('Square bars', settings.infoStyle === 'Square', () => (settings.infoStyle = settings.keysStyle = settings.infoStyle === 'Square' ? 'Round' : 'Square'))}
          {@render toggle('Light glass', settings.infoTheme === 'Light', () => (settings.infoTheme = settings.statusTheme = settings.keysTheme = settings.infoTheme === 'Light' ? 'Dark' : 'Light'))}
          {@render toggle('Cinematic', settings.cinematic, () => (settings.cinematic = !settings.cinematic))}
          {@render toggle('Hide HUD', !hud.visible, () => send('visible', !hud.visible))}
        </div>

        <details>
          <summary>Vehicle values</summary>
          {#each GAUGES as [key, name, max] (key)}{@render slider(name, hud.vehicle[key], key === 'roll' ? -max : 0, max, (value) => send('vehicle', { [key]: value }))}{/each}
        </details>
        <details>
          <summary>Player values</summary>
          <div class="chips">{#each VOICE as [key, name] (key)}{@render toggle(name, hud.voice[key], () => send('voice', { [key]: !hud.voice[key] }))}{/each}</div>
          {@render slider('Voice range', hud.voice.range, 1, 3, (range) => send('voice', { range }))}
          {#each STATS as key (key)}{@render slider(key, hud.status[key] || 0, 0, 100, (value) => send('status', { [key]: value }))}{/each}
          {@render slider('Heading', hud.location.camera, 0, 359, (camera) => send('location', { camera, character: camera }))}
        </details>
      </div>
    {/if}
  </aside>
{/if}

<style>
  .bg {
    position: fixed;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .map {
    position: fixed;
  }
  /* In real pixels, not scaled with the HUD. Ends above the map block. */
  .panel {
    position: fixed;
    z-index: 10;
    left: 16px;
    top: 16px;
    max-height: calc(68vh - 32px);
    display: flex;
    flex-direction: column;
    border-radius: 14px;
    background: rgba(20, 16, 30, 0.88);
    box-shadow:
      inset 0 0 0 1px rgba(255, 255, 255, 0.1),
      0 12px 32px rgba(0, 0, 0, 0.35);
    font-size: 13px;
    line-height: 1.3;
    overflow: hidden;
  }
  .open {
    width: 324px;
  }
  .panel button {
    font-weight: 600;
    transition:
      background 0.15s,
      transform 0.1s;
  }
  .panel button:active {
    transform: scale(0.97);
  }
  .panel button:disabled {
    opacity: 0.4;
    cursor: default;
  }
  .head {
    flex: none;
    display: flex;
    align-items: center;
    gap: 8px;
    height: 46px;
    padding: 0 12px 0 14px;
    font-size: 15px;
  }
  .head span {
    margin-left: auto;
    opacity: 0.6;
  }
  .body {
    padding: 0 14px 14px;
    overflow-y: auto;
    scrollbar-width: thin;
    scrollbar-color: rgba(255, 255, 255, 0.25) transparent;
  }
  h2 {
    margin: 16px 0 8px;
    font-size: 13px;
    font-weight: 600;
    opacity: 0.65;
  }
  h2:first-child {
    margin-top: 2px;
  }
  .vehicles {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 6px;
  }
  .tile {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 4px;
    height: 60px;
    border-radius: 10px;
    background: rgba(255, 255, 255, 0.07);
    font-size: 11px;
  }
  .panel button:not(:disabled):hover {
    background: rgba(255, 255, 255, 0.15);
  }
  .panel .tile.on,
  .panel .chip.on,
  .panel .tile.on:hover,
  .panel .chip.on:hover {
    background: var(--primary);
    color: var(--on-primary);
  }
  .panel .head:hover {
    background: none;
  }
  .pair {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 6px;
  }
  .vehicles + .pair {
    margin-top: 6px;
  }
  .main {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 6px;
    height: 42px;
    border-radius: 10px;
    background: rgba(255, 255, 255, 0.12);
    font-size: 14px;
  }
  .panel .main.off,
  .panel .main.off:not(:disabled):hover {
    background: #c93440;
  }
  .chips {
    display: flex;
    flex-wrap: wrap;
    gap: 6px;
  }
  .chip {
    height: 30px;
    padding: 0 11px;
    border-radius: 15px;
    background: rgba(255, 255, 255, 0.09);
    font-size: 12px;
  }
  .money {
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    justify-content: center;
    height: 50px;
    padding: 0 12px;
    border-radius: 10px;
    background: rgba(255, 255, 255, 0.07);
  }
  .in {
    color: #8ff0b4;
  }
  .out {
    color: #ff9a9d;
  }
  details {
    margin-top: 14px;
    border-top: 1px solid rgba(255, 255, 255, 0.1);
  }
  details + details {
    margin-top: 0;
  }
  summary {
    padding: 11px 0;
    font-weight: 600;
    cursor: pointer;
  }
  label {
    display: grid;
    grid-template-columns: 1fr auto;
    padding: 5px 0;
  }
  label span::first-letter {
    text-transform: uppercase;
  }
  output {
    font-variant-numeric: tabular-nums;
    opacity: 0.7;
  }
  input {
    grid-column: 1 / -1;
    width: 100%;
    height: 22px;
    margin: 0;
    accent-color: var(--primary);
  }
</style>
