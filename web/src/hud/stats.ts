import type { IconName } from '../lib/Icon.svelte'

export const STATS = [
  ['health', 'heart'],
  ['armour', 'shield'],
  ['food', 'silverware-fork-knife'],
  ['water', 'water'],
  ['stress', 'brain'],
  ['stamina', 'run-fast'],
] as const satisfies readonly (readonly [string, IconName])[]

export const clamp = (n: number) => Math.max(0, Math.min(100, n))
