<script lang="ts">
  import Compass from '../hud/Compass.svelte'
  import Location from '../hud/Location.svelte'
  import Info from '../hud/Info.svelte'
  import Keys from '../hud/Keys.svelte'
  import MapFrame from '../hud/MapFrame.svelte'
  import Icon from '../lib/Icon.svelte'
  import { OPTIONS, reset, settings, type SettingKey } from '../lib/settings.svelte'
  import Speedo from '../speedo/Speedo.svelte'

  let { onclose }: { onclose: () => void } = $props()

  type Row = [SettingKey, string, string]
  const TABS: Record<string, Row[]> = {
    General: [
      ['shape', 'Minimap shape', 'Square or circular'],
      ['rounded', 'Rounded corners', 'Applies to the square map'],
      ['mapOnFoot', 'Show map on foot', 'Off shows it only in vehicles'],
      ['postal', 'Postal code', 'Nearest postal on the map'],
      ['marker', '3D waypoint marker', 'Shows your waypoint in the world'],
      ['blur', 'Blur strength', '0% turns the blur off, 100% is the strongest'],
      ['refresh', 'Refresh rate', 'Slower rates use less CPU'],
      ['streamer', 'Streamer mode', 'Hides your ID and job'],
      ['cinematic', 'Cinematic mode', 'Hides the HUD and adds black bars'],
      ['hideIdle', 'Hide when idle', 'Brings the HUD back when you act'],
    ],
    'Status bars': [
      ['statusStyle', 'Style', 'How each stat is drawn'],
      ['statusTheme', 'Theme', 'Dark or light glass'],
      ['statusFill', 'Background colour', 'Off leaves only the blur'],
      ['statusBlur', 'Background blur', 'Uses more GPU'],
      ['attach', 'Attach to minimap', 'Removes the gap under the square map'],
    ],
    Speedometer: [
      ['speedo', 'Style', 'Automatic picks one for the vehicle. Boats, aircraft and bicycles have their own'],
      ['beltSound', 'Seatbelt sounds', 'Volume of the buckle and the warning. 0% is silent'],
      ['unit', 'Speed unit', 'KMH or MPH'],
    ],
    'Info bars': [
      ['infoStyle', 'Type', 'Round pills, or square panels with two balances per row'],
      ['infoTheme', 'Theme', 'Dark or light glass'],
      ['infoFill', 'Background colour', 'Off leaves only the blur'],
      ['infoBlur', 'Background blur', 'Uses more GPU'],
      ['compass', 'Compass', 'Shows which way you are heading'],
      ['compassType', 'Compass type', 'Strip at the top, or a dial by the street name'],
      ['compassFollows', 'Compass follows', 'Where you look, or where you face'],
      ['clock', 'Clock', 'Server time, or your own'],
      ['cash', 'Cash', 'Show this balance'],
      ['bank', 'Bank', 'Show this balance'],
      ['marked', 'Marked', 'Show this balance'],
      ['society', 'Society', 'Show this balance'],
      ['coin', 'Coin', 'Show this balance'],
    ],
    Hotkeys: [
      ['keysShow', 'Show hotkeys', 'List of keys on the right'],
      ['keysStyle', 'Type', 'Round icons, or square boxes with the name'],
      ['keysTheme', 'Theme', 'Dark or light glass'],
      ['keysFill', 'Background colour', 'Off leaves only the blur'],
      ['keysBlur', 'Background blur', 'Uses more GPU'],
    ],
  }
  const COLORS = Object.keys(settings.colors) as (keyof typeof settings.colors)[]

  let tab = $state('General')
  let previewWidth = $state(860)
  const fit = $derived(Math.min(1, previewWidth / 780))

  function step(key: keyof typeof OPTIONS, by: number) {
    const list: readonly string[] = OPTIONS[key]
    settings[key] = list[(list.indexOf(settings[key]) + by + list.length) % list.length]
  }
</script>

<svelte:window onkeydown={(e) => e.key === 'Escape' && onclose()} />

<div class="glass menu" role="dialog" aria-label="HUD settings">
  <header>
    <h1>HUD settings</h1>
    <button class="soft" onclick={onclose}>Close</button>
  </header>
  <div class="body">
    <nav>
      {#each Object.keys(TABS) as name (name)}
        <button class={{ on: name === tab }} aria-pressed={name === tab} onclick={() => (tab = name)}>{name}</button>
      {/each}
    </nav>
    <div class="rows">
      {#each TABS[tab] as [key, name, help] (key)}
        <div class="row">
          <div><b>{name}</b><small>{help}</small></div>
          {#if key in OPTIONS}
            {const choice = $derived(key as keyof typeof OPTIONS)}
            <div class="choice">
              <button aria-label="Previous {name}" onclick={() => step(choice, -1)}><Icon name="chevron-left" size={28} /></button>
              <span aria-live="polite">{settings[key]}</span>
              <button aria-label="Next {name}" onclick={() => step(choice, 1)}><Icon name="chevron-right" size={28} /></button>
            </div>
          {:else if key === 'blur' || key === 'beltSound'}
            <div class="range"><input type="range" min="0" max="100" step="5" aria-label={name} bind:value={settings[key]} /><span>{settings[key]}%</span></div>
          {:else}
            {const on = $derived(settings[key] === true)}
            <button class={['switch', { on }]} role="switch" aria-checked={on} aria-label={name} onclick={() => ((settings[key] as boolean) = !on)}><i></i></button>
          {/if}
        </div>
      {/each}
      {#if tab === 'Status bars'}
        <h2>Stat colours</h2>
        <div class="colors">
          {#each COLORS as key (key)}
            <label class="soft"><input type="color" bind:value={settings.colors[key]} />{key[0].toUpperCase() + key.slice(1)}</label>
          {/each}
        </div>
      {/if}
    </div>
  </div>
  <footer><button class="reset" onclick={reset}>Reset all</button></footer>
</div>

<div class="preview" bind:clientWidth={previewWidth}>
  <div class="fit" style="transform:scale({fit})">
    {#if tab === 'Speedometer'}
      <div style="transform:scale(1.7)"><Speedo preview /></div>
    {:else if tab === 'Info bars'}
      {#if settings.compass && settings.compassType === 'Detailed'}<div style="transform:scale(1.25);margin-bottom:40px"><Compass /></div>{/if}
      <div style="transform:scale(1.4);margin-bottom:130px"><Location /></div>
      <div style="transform:scale(1.4)"><Info /></div>
    {:else if tab === 'Hotkeys'}
      {#if settings.keysShow}<div style="transform:scale(1.8)"><Keys /></div>{/if}
    {:else}
      <div style="transform:scale(1.7)"><MapFrame preview /></div>
    {/if}
  </div>
</div>

<style>
  .menu {
    position: absolute;
    left: 0;
    top: 0;
    bottom: 0;
    width: 1060px;
    display: flex;
    flex-direction: column;
    --glass: dark;
    --panel: rgba(14, 29, 36, 0.5);
  }
  header {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 34px 40px 26px;
  }
  h1 {
    margin: 0;
    font-size: 44px;
    line-height: 48px;
    font-weight: 900;
  }
  h2 {
    margin: 26px 0 14px;
    font-size: 20px;
    line-height: 25px;
  }
  .soft {
    border-radius: 8px;
    background: rgba(245, 243, 236, 0.12);
  }
  header button {
    height: 44px;
    padding: 0 20px;
    font-size: 18px;
    font-weight: 700;
  }
  .body {
    flex: 1;
    min-height: 0;
    display: flex;
    gap: 36px;
    padding: 0 40px;
  }
  nav {
    width: 210px;
    flex: none;
    display: flex;
    flex-direction: column;
    gap: 6px;
  }
  nav button {
    height: 52px;
    padding: 0 18px;
    border-radius: 8px;
    text-align: left;
    font-size: 20px;
    font-weight: 700;
  }
  nav button:hover {
    background: rgba(245, 243, 236, 0.12);
  }
  nav .on,
  nav .on:hover {
    background: var(--primary);
    color: var(--on-primary);
  }
  .rows {
    flex: 1;
    min-width: 0;
  }
  .row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 24px;
    height: 74px;
    border-bottom: 1px solid rgba(245, 243, 236, 0.16);
  }
  .row b {
    display: block;
    font-size: 20px;
    line-height: 25px;
    font-weight: 700;
  }
  .row small {
    font-size: 16px;
    line-height: 21px;
    color: #c3ced2;
  }
  .choice {
    flex: none;
    display: flex;
    align-items: center;
    width: 300px;
    border-radius: 8px;
    background: rgba(245, 243, 236, 0.12);
  }
  .choice button {
    width: 44px;
    height: 44px;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .choice span {
    flex: 1;
    text-align: center;
    font-size: 18px;
    font-weight: 700;
  }
  .range {
    flex: none;
    display: flex;
    align-items: center;
    gap: 14px;
    width: 300px;
  }
  .range input {
    flex: 1;
    min-width: 0;
    accent-color: var(--primary);
  }
  .range span {
    width: 52px;
    text-align: right;
    font-size: 18px;
    font-weight: 700;
    font-variant-numeric: tabular-nums;
  }
  .switch {
    flex: none;
    width: 64px;
    height: 34px;
    padding: 4px;
    border-radius: 17px;
    background: #41565f;
  }
  .switch i {
    display: block;
    width: 26px;
    height: 26px;
    border-radius: 50%;
    background: #f5f3ec;
    transition: transform 0.15s;
  }
  .switch.on {
    background: var(--primary);
  }
  .switch.on i {
    background: var(--on-primary);
    transform: translateX(30px);
  }
  .colors {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: 12px;
  }
  label {
    display: flex;
    align-items: center;
    gap: 12px;
    height: 56px;
    padding: 0 12px;
    font-size: 18px;
    font-weight: 600;
    cursor: pointer;
  }
  input {
    width: 44px;
    height: 44px;
    padding: 0;
    border: 0;
    background: none;
    cursor: pointer;
  }
  footer {
    display: flex;
    justify-content: flex-end;
    padding: 20px 40px 30px;
  }
  .reset {
    height: 48px;
    padding: 0 24px;
    font-size: 20px;
    font-weight: 700;
    color: #ff9c9c;
  }
  .preview {
    position: absolute;
    left: 1060px;
    right: 0;
    top: 0;
    bottom: 0;
    overflow: hidden;
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .fit {
    flex: none;
    display: flex;
    flex-direction: column;
    align-items: center;
  }
</style>
