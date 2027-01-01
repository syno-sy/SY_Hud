/** Path helpers for round gauges. Angles are in degrees: 0 is right, 90 is down. */
export const CY = '#4FE3EE'
export const GR = '#7FE0A0'
export const RD = '#FF4A50'
export const WH = '#F5F3EC'
export const INK = '#12242C'
export const DIM = 'rgba(245,243,236,.28)'

export function point(cx: number, cy: number, r: number, angle: number): [number, number] {
  const a = (angle * Math.PI) / 180
  return [+(cx + r * Math.cos(a)).toFixed(2), +(cy + r * Math.sin(a)).toFixed(2)]
}

export const arc = (cx: number, cy: number, r: number, from: number, to: number) =>
  `M${point(cx, cy, r, from).join(' ')}A${r} ${r} 0 ${to - from > 180 ? 1 : 0} 1 ${point(cx, cy, r, to).join(' ')}`

/** Radial tick on the 300x300 dials, from radius r1 to r2 */
export const tick = (r1: number, r2: number, angle: number) => `M${point(150, 150, r1, angle).join(' ')}L${point(150, 150, r2, angle).join(' ')}`

export const seq = (n: number) => Array.from({ length: n }, (_, i) => i)
