/**
 * CSS variables for a `.glass` panel. `fill` paints it with a colour; `blur` is drawn by blur.ts.
 * Text is white on both themes: light is a thin frosted layer, not a white panel.
 */
export function glass(theme = 'Dark', fill = false, blur = true) {
  const light = theme === 'Light'
  const panel = fill ? `rgba(${light ? '104,104,112' : '14,29,36'},${blur ? 0.58 : 0.82})` : 'transparent'
  const shadow = fill || blur ? '0 1px 2px rgba(8,18,24,.6)' : '0 1px 3px rgba(8,18,24,.9),0 0 10px rgba(8,18,24,.6)'
  const edge = fill || blur ? `inset 0 0 0 1px rgba(255,255,255,.12)${light ? '' : ',inset 0 0 7px rgba(255,255,255,.16)'}` : 'none'
  return {
    light,
    css: `--panel:${panel};--glass:${blur ? (light ? 'light' : 'dark') : 'none'};--ink:#F5F3EC;--soft:${light ? '#DDE3E5' : '#C3CED2'};--shadow:${shadow};--edge:${edge}`,
  }
}
