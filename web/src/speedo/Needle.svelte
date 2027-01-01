<script lang="ts">
  // Pointer of the 300x300 dials, drawn at 0 degrees and turned to `angle`
  let { angle, length, color, tail = 0 }: { angle: number; length: number; color: string; tail?: number } = $props()
</script>

<svelte:options namespace="svg" />
<g style="transform:rotate({angle}deg);transform-origin:150px 150px;transition:transform .12s linear" stroke-linecap="round">
  {#if tail}<path d="M{150 - tail} 150H150" stroke="#12242C" stroke-width="7" />{/if}
  <path d="M150 150H{150 + length}" stroke={color} stroke-width="6" />
</g>
