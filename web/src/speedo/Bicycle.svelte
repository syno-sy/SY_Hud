<script lang="ts">
  import { car } from './values.svelte'
</script>

<div class="at t">
  <b class="speed">{car.speed}</b>
  {car.unit}
</div>

<style>
  div {
    right: 0;
    bottom: 0;
    width: 104px;
    height: 104px;
    border-radius: 18px;
    background: rgba(14, 29, 36, 0.78);
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: 6px;
    font-size: 17px;
  }
  b {
    font-size: 42px;
  }
</style>
