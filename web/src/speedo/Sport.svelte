<script lang="ts">
  import { arc, INK, point, seq, tick, WH } from "../lib/gauge";
  import Icon from "../lib/Icon.svelte";
  import { hud } from "../lib/state.svelte";
  import Lamp from "./Lamp.svelte";
  import Needle from "./Needle.svelte";
  import { car } from "./values.svelte";

  const at = (thousands: number) => 90 + thousands * 29.4;
  const FUEL = arc(150, 150, 72, 110, 330);
  const ENGINE = arc(150, 150, 64, 110, 330);
</script>

<div
  class="at"
  style="left:80px;top:0;width:300px;height:300px;text-shadow:none">
  <svg class="at" width="300" height="300" fill="none">
    <circle cx="150" cy="150" r="148" fill={INK} /><circle
      cx="150"
      cy="150"
      r="119"
      fill="#FFD23F" />
    <path
      d={seq(46)
        .map((i) => tick(125, 135, at(i / 5)))
        .join("")}
      stroke={WH}
      stroke-width="1.5"
      stroke-opacity=".6" />
    <path
      d={seq(10)
        .map((i) => tick(121, 141, at(i)))
        .join("")}
      stroke={WH}
      stroke-width="4" />
    <path d={FUEL} stroke={INK} stroke-width="5" stroke-opacity=".18" />
    <path
      d={FUEL}
      pathLength="100"
      stroke="#B3151D"
      stroke-width="5"
      stroke-dasharray="{car.fuel} 200" />
    <path d={ENGINE} stroke={INK} stroke-width="5" stroke-opacity=".18" />
    <path
      d={ENGINE}
      pathLength="100"
      stroke="#1B6B38"
      stroke-width="5"
      stroke-dasharray="{car.engine} 200" />
  </svg>
  {#each seq(10) as i (i)}
    {const [x, y] = $derived(point(150, 150, 98, at(i)))}
    <div
      class="at t b mid"
      style="left:{x - 20}px;top:{y -
        13}px;width:40px;font-size:26px;color:{i >= 8 ? '#B3151D' : INK}">
      {i}
    </div>
  {/each}
  <div
    class="at"
    style="left:98px;top:142px"
    role="img"
    aria-label="Fuel {Math.round(car.fuel)}%">
    <Icon name="gas-station" size={22} color={INK} />
  </div>
  <div
    class="at"
    style="left:104px;top:172px"
    role="img"
    aria-label="Engine health {car.engine}%">
    <Icon name="engine" size={20} color="#1B6B38" />
  </div>
  <svg class="at" width="300" height="300" fill="none">
    <path
      d="M170 166H255Q250 208 222 232H178Q170 232 170 224z"
      fill={INK}
      stroke={WH}
      stroke-width="3"
      stroke-linejoin="round" />
    <Needle angle={at(car.rpm * 8)} length={96} color="#C8202A" tail={30} />
    <circle cx="150" cy="150" r="19" fill={INK} /><circle
      cx="192"
      cy="230"
      r="21"
      fill={INK}
      stroke={WH}
      stroke-width="3" />
  </svg>
  <div
    class="at t speed mid"
    style="left:173px;top:168px;width:78px;font-size:29px;color:#FF6A6E">
    {car.speed}
  </div>
  <div class="at t mid" style="left:202px;top:199px;width:44px;font-size:13px">
    {car.unit}
  </div>
  <div
    class="at t b mid"
    style="left:172px;top:221px;width:40px;font-size:20px">
    {hud.vehicle.gear}
  </div>
</div>
<div class="at" style="left:62px;top:4px"><Lamp kind="left" size={24} /></div>
<div class="at" style="left:92px;top:4px"><Lamp kind="right" size={24} /></div>
<div class="at" style="left:62px;top:34px">
  <Lamp kind="lights" size={24} />
</div>
<div class="at" style="left:48px;top:270px">
  <Lamp kind="handbrake" size={28} />
</div>
<div class="at" style="left:350px;top:270px">
  <Lamp kind="engine" size={30} />
</div>
<div class="at" style="left:78px;top:270px"><Lamp kind="belt" size={28} /></div>
