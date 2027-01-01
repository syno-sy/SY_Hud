<script lang="ts">
  import { DIM } from '../lib/gauge'

  let { width, height = 7, value, color }: { width: number; height?: number; value: number; color: string } = $props()
</script>

<div style="width:{width}px;height:{height}px;border-radius:{height / 2}px;background:{DIM};overflow:hidden">
  <div style="width:{value}%;height:100%;background:{color};transition:width .2s"></div>
</div>
