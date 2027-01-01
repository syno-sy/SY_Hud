<script lang="ts">
  import { untrack } from 'svelte'
  import { fly } from 'svelte/transition'
  import Icon, { type IconName } from '../lib/Icon.svelte'

  /** One balance. A change slides out a tag such as "+$5,000" and flashes the number. */
  let { label, icon, prefix, amount, style, square = false }: { square?: boolean; label: string; icon: IconName; prefix: string; amount: number; style: string } = $props()

  const STAY = 2500
  const format = (value: number) => prefix + value.toLocaleString('en-US')

  let last = untrack(() => amount)
  let count = 0
  /** At most one; a list so that each new tag gets its own slide */
  let tags = $state.raw<{ id: number; by: number }[]>([])
  let flashes = $state(0)

  $effect(() => {
    const by = amount - last
    last = amount
    if (!by) return
    tags = [{ id: ++count, by }]
    flashes = count
    const timer = setTimeout(() => (tags = []), STAY)
    return () => clearTimeout(timer)
  })
</script>

<div class={['glass money', { square }]} {style}>
  {#each tags as { id, by } (id)}
    <div class={['tag', { spent: by < 0 }]} in:fly={{ x: 28, duration: 350 }} out:fly={{ x: 28, duration: 220 }}>
      {by > 0 ? '+' : '−'}{format(Math.abs(by))}
    </div>
  {/each}
  <Icon name={icon} /><span class={{ label: square }}>{label}</span>
  {#key flashes}<b class={{ flash: flashes > 0 }}>{format(amount)}</b>{/key}
</div>

<style>
  .money {
    position: relative;
    height: 52px;
    border-radius: 26px;
    border: 1px solid transparent;
    padding: 0 20px 0 16px;
    display: flex;
    align-items: center;
    gap: 12px;
  }
  span {
    flex: 1;
    font-size: 18px;
    font-weight: 700;
  }
  b {
    font-size: 21px;
    font-weight: 800;
    font-variant-numeric: tabular-nums;
    transform-origin: 100% 50%;
  }
  .flash {
    animation: flash 0.6s ease-out;
  }
  @keyframes flash {
    30% {
      transform: scale(1.12);
      filter: brightness(1.45);
    }
  }
  .tag {
    position: absolute;
    right: calc(100% + 14px);
    top: 7px;
    height: 36px;
    padding: 0 12px;
    border: 1px solid color-mix(in srgb, currentColor 33%, transparent);
    border-radius: 7px;
    background: color-mix(in srgb, currentColor 28%, rgba(14, 22, 30, 0.88));
    font-size: 17px;
    line-height: 34px;
    font-weight: 800;
    white-space: nowrap;
  }
  .square {
    height: 38px;
    padding: 0 14px;
    border-radius: 8px;
  }
  .square b {
    font-size: 17px;
    transform-origin: 0 50%;
  }
  /* The icon says it; the name stays for screen readers */
  .label {
    position: absolute;
    opacity: 0;
  }
  /* An odd one out, normally coin, fills its row */
  .square:last-child:nth-child(odd) {
    grid-column: 1 / -1;
    justify-content: center;
  }
  /* Two balances share a row, so their tags stack left of the block: left one above, right one below */
  .square .tag {
    top: -5px;
    height: 22px;
    padding: 0 9px;
    font-size: 14px;
    line-height: 20px;
  }
  .square:nth-child(even) .tag {
    top: 19px;
    right: calc(200% + 24px);
  }
  .spent {
    border-color: rgba(255, 93, 98, 0.5);
    background: rgba(214, 40, 52, 0.62);
    color: #ffc9cb;
  }
</style>
