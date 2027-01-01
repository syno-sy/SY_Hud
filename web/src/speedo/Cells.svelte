<script lang="ts">
  import { DIM, seq } from '../lib/gauge'

  let { value, color }: { value: number; color: string } = $props()
</script>

<div style="display:flex;gap:5px;width:178px">
  {#each seq(4) as i (i)}
    <div style="flex:1;background:{DIM}"><div style="width:{Math.max(0, Math.min(100, value * 4 - i * 100))}%;height:8px;background:{color}"></div></div>
  {/each}
</div>
