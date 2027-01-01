<script lang="ts">
  import { untrack } from "svelte";
  import Icon, { type IconName } from "../lib/Icon.svelte";
  import { direction, unwrap } from "../lib/logic";
  import { heading, settings } from "../lib/settings.svelte";
  import { hud } from "../lib/state.svelte";
  import { glass } from "../lib/theme";

  // Weather names as client/player.lua sends them
  const WEATHER: Record<string, IconName> = {
    "Extra sunny": "sun",
    Clear: "sun",
    Clearing: "sun-behind-cloud",
    Cloudy: "sun-behind-cloud",
    Overcast: "cloud",
    Smog: "cloud",
    Fog: "cloud",
    Rain: "cloud-with-rain",
    Thunder: "cloud-with-lightning-and-rain",
    Snow: "cloud-with-snow",
    "Light snow": "cloud-with-snow",
    Blizzard: "cloud-with-snow",
    Halloween: "crescent-moon",
  };

  const clock = () => new Date().toLocaleTimeString("en-GB");
  let local = $state(clock());
  $effect(() => {
    if (settings.clock !== "Local time") return;
    local = clock();
    const timer = setInterval(() => (local = clock()), 1000);
    return () => clearInterval(timer);
  });
  const theme = $derived(
    glass(settings.infoTheme, settings.infoFill, settings.infoBlur),
  );
  const widget = $derived(
    settings.compass && settings.compassType === "Widget",
  );
  let last = untrack(() => heading(hud.location));
  const facing = $derived((last = unwrap(last, heading(hud.location))));
  const hour = $derived(parseInt(hud.location.time));
  const weather = $derived.by(() => {
    const icon = WEATHER[hud.location.weather];
    return icon === "sun" && (hour < 6 || hour >= 21)
      ? "crescent-moon"
      : icon;
  });
</script>

<div class="glass location" style={theme.css}>
  {#if widget}
    <div class="dial" role="img" aria-label="Heading {direction(facing)}">
      <svg width="38" height="38" viewBox="-19 -19 38 38">
        <g class="turn" style="transform:rotate({-facing}deg)">
          {#each { length: 24 }, i}<rect
              x="-.75"
              y="-18"
              width="1.5"
              height={i % 6 ? 3 : 5}
              transform="rotate({i * 15})"
              fill={i ? "var(--soft)" : "#FF4B45"}
              opacity={i % 6 ? 0.55 : 1} />{/each}
        </g>
      </svg>
      <b>{direction(facing)}</b>
    </div>
  {:else}
    <div class="placeIcon"><Icon name="globe-location" /></div>
  {/if}
  <div class="place">
    <b>{hud.location.area}</b><span>{hud.location.street}</span>
  </div>
  <b class="time">{settings.clock === "Local time" ? local : hud.location.time}</b>
  {#if weather}<div class="weather" role="img" aria-label={hud.location.weather}>
      <Icon name={weather} size={26} />
    </div>{/if}
</div>

<style>
  .location {
    display: flex;
    align-items: center;
    gap: 10px;
    width: 340px;
    padding: 6px 14px 6px 8px;
    border-radius: 18px;
  }
  .dial {
    position: relative;
    flex: none;
  }
  .turn {
    transition: transform 0.15s linear;
  }
  .dial b {
    position: absolute;
    inset: 0;
    font-size: 12px;
    line-height: 38px;
    text-align: center;
  }
  .placeIcon {
    display: grid;
    flex: none;
    place-items: center;
    width: 38px;
    height: 38px;
    border-radius: 50%;
    background: color-mix(in srgb, currentColor 8%, transparent);
  }
  .place {
    flex: 1;
    min-width: 0;
  }
  .weather {
    display: flex;
    flex: none;
  }
  b,
  span {
    display: block;
    overflow: hidden;
    font-size: 14px;
    line-height: 19px;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  b {
    font-weight: 600;
  }
  span {
    font-size: 13px;
    color: var(--soft);
  }
  .time {
    flex: none;
    font-variant-numeric: tabular-nums;
  }
</style>
