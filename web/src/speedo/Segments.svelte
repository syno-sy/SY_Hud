<script lang="ts">
  // Seven-segment digits drawn as strokes. `dim` digits are placed first and faded.
  const ON: Record<string, string> = { 0: 'abcdef', 1: 'bc', 2: 'abged', 3: 'abgcd', 4: 'fgbc', 5: 'afgcd', 6: 'afgedc', 7: 'abc', 8: 'abcdefg', 9: 'abcdfg' }
  let { text, dim = '', height: h, color }: { text: string; dim?: string; height: number; color: string } = $props()

  const drawing = $derived.by(() => {
    const w = h * 0.54
    const t = h * 0.095
    const gap = h * 0.2
    const q = t * 0.75
    const m = h / 2
    const paths = ['', '']
    let x = t / 2
    for (const [i, ch] of [...(dim + text)].entries()) {
      const layer = i < dim.length ? 0 : 1
      if (ch === ',') {
        x += t * 0.6
        paths[layer] += `M${x - gap / 2} ${h - t / 2}l${-t * 0.7} ${t * 1.3}`
        x += t * 0.6
      } else if (ch === '°') {
        paths[layer] += `M${x} ${t / 2}h${w * 0.5}v${w * 0.5}h${-w * 0.5}z`
        x += w * 0.5 + gap
      } else {
        const lines: Record<string, number[]> = {
          a: [x + q, t / 2, x + w - q, t / 2],
          b: [x + w, t / 2 + q, x + w, m - q],
          c: [x + w, m + q, x + w, h - t / 2 - q],
          d: [x + q, h - t / 2, x + w - q, h - t / 2],
          e: [x, m + q, x, h - t / 2 - q],
          f: [x, t / 2 + q, x, m - q],
          g: [x + q, m, x + w - q, m],
        }
        for (const s of ON[ch] ?? 'g') paths[layer] += `M${lines[s][0]} ${lines[s][1]}L${lines[s][2]} ${lines[s][3]}`
        x += w + gap
      }
    }
    return { paths, width: Math.ceil(x - gap + t) }
  })
</script>

<svg aria-hidden="true" width={drawing.width} height={h + 4} fill="none" stroke={color} stroke-width={h * 0.095} stroke-linecap="round">
  <path d={drawing.paths[0]} opacity=".3" /><path d={drawing.paths[1]} />
</svg>
