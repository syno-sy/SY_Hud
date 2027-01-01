<script lang="ts">
  import Icon from '../lib/Icon.svelte'
  import { settings } from '../lib/settings.svelte'
  import { hud } from '../lib/state.svelte'
  import { glass } from '../lib/theme'
  import Money from './Money.svelte'

  // key, label, icon, colour, prefix
  const MONEY = [
    ['cash', 'Cash', 'cash', '#8FE3A5', '$'],
    ['bank', 'Bank', 'bank', '#9CC7FF', '$'],
    ['marked', 'Marked', 'cash-remove', '#FF9C9C', '$'],
    ['society', 'Society', 'briefcase', '#F2A6EA', '$'],
    ['coin', 'Coin', 'circle-multiple', '#FFD23F', ''],
  ] as const
  const theme = $derived(glass(settings.infoTheme, settings.infoFill, settings.infoBlur))
  const ONLINE = '#BBE64A'
  /** How much of its own colour a balance shows, as hex alpha */
  const tint = $derived(theme.light ? '1F' : '2E')
  const today = new Date()
  const date = today.toLocaleDateString('en-GB', { day: 'numeric', month: 'short' })
  const square = $derived(settings.infoStyle === 'Square')
  /** Bank, cash, society, marked: two per row, then coin across the full width */
  const SQUARE_ORDER = [1, 0, 3, 2, 4]
</script>

{#snippet logo()}
  <!-- Placeholder logo -->
  <Icon name="rhombus" size={40} color="var(--primary)" />
{/snippet}
{#snippet balances(list: readonly (typeof MONEY)[number][])}
  {#each list as [key, label, icon, color, prefix] (key)}
    {#if settings[key] && hud.money[key] !== false}
      <Money
        {label}
        {square}
        {icon}
        {prefix}
        amount={hud.money[key] || 0}
        style="color:{color};border-color:{color}33;{settings.infoFill || settings.infoBlur ? `background:linear-gradient(${color}${tint},${color}${tint}) border-box,var(--panel)` : ''}"
      />
    {/if}
  {/each}
{/snippet}

{#if square}
  <div class="info wide" style={theme.css}>
    <div class="glass top">
      <div class="cell grow"><b class="clip">{hud.player.server}</b><span>{date}, {hud.location.time.slice(0, 5)}</span></div>
      <div class="cell"><b>{hud.player.online}</b><span>Online</span></div>
      <div class="cell">{@render logo()}</div>
    </div>
    {#if !settings.streamer}
      <div class="glass name"><b class="clip">{hud.player.name} - {hud.player.id}</b><span class="clip">{hud.player.job}</span></div>
    {/if}
    <div class="grid">{@render balances(SQUARE_ORDER.map((i) => MONEY[i]))}</div>
  </div>
{:else}
  <div class="info" style={theme.css}>
    <div class="line">
      <div class="glass disc" style="border:3px solid {ONLINE};color:{ONLINE}" role="img" aria-label="{hud.player.online} players online">
        <b style="font-size:{hud.player.online > 999 ? 14 : 17}px;line-height:17px">{hud.player.online}</b><Icon name="account-group" size={18} />
      </div>
      <div class="glass pill server">
        <span class="clip">{hud.player.server}</span>
        {@render logo()}
      </div>
    </div>
    <div class="line">
      <div class="glass disc">
        <span class="day">{today.toLocaleDateString('en-GB', { weekday: 'short' })}</span><b style="font-size:20px;line-height:21px">{today.getDate()}</b>
      </div>
      {#if !settings.streamer}
        <div class="glass pill">
          <div class="id" role="img" aria-label="Player ID {hud.player.id}">{hud.player.id}</div>
          <div class="who"><b class="clip">{hud.player.name}</b><span class="clip">{hud.player.job}</span></div>
        </div>
      {/if}
    </div>
    {@render balances(MONEY)}
  </div>
{/if}

<style>
  .info {
    width: 284px;
    display: flex;
    flex-direction: column;
    gap: 8px;
  }
  .wide {
    width: 372px;
  }
  /* Hangs from the top of the screen: undoes the 20px margin, which App.svelte scales by 0.84 */
  .top {
    display: flex;
    height: 60px;
    margin-top: -24px;
    padding: 9px 0;
    border-radius: 0 0 12px 12px;
  }
  .cell {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 3px;
    min-width: 0;
    padding: 0 18px;
  }
  .cell + .cell {
    border-left: 1px solid rgba(255, 255, 255, 0.16);
  }
  .grow {
    flex: 1;
  }
  .cell b {
    max-width: 100%;
    font-size: 17px;
    line-height: 20px;
  }
  .cell span,
  .name span {
    font-size: 14px;
    line-height: 17px;
    color: var(--soft);
  }
  .name {
    height: 38px;
    padding: 0 14px;
    border-radius: 8px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 14px;
    font-size: 17px;
  }
  .grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 8px;
  }
  .line {
    display: flex;
    gap: 8px;
  }
  .disc {
    width: 52px;
    height: 52px;
    flex: none;
    border-radius: 50%;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
  }
  .pill {
    flex: 1;
    min-width: 0;
    height: 52px;
    border-radius: 26px;
    padding: 0 20px 0 6px;
    display: flex;
    align-items: center;
    gap: 14px;
  }
  .server {
    padding: 0 6px 0 22px;
    justify-content: space-between;
    font-size: 18px;
    line-height: 22px;
    font-weight: 700;
  }
  .clip {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  b {
    font-weight: 800;
  }
  .day {
    font-size: 13px;
    line-height: 14px;
    font-weight: 700;
    color: var(--soft);
  }
  .id {
    min-width: 40px;
    height: 40px;
    padding: 0 6px;
    flex: none;
    border-radius: 20px;
    border: 2px solid var(--soft);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 16px;
    font-weight: 800;
  }
  .who {
    min-width: 0;
  }
  .who b {
    font-size: 19px;
    line-height: 22px;
  }
  .who span {
    font-size: 15px;
    line-height: 18px;
    color: var(--soft);
  }
</style>
