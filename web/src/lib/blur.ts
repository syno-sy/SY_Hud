/**
 * Blurs the game behind every `.glass` panel. CSS backdrop-filter cannot do this: in FiveM the game
 * is not part of the page. Each panel's `--glass` (none, dark or light) comes from glass() in theme.ts.
 */

const VERTEX = `
attribute vec2 position;
void main() { gl_Position = vec4(position, 0.0, 1.0); }`

// The game sometimes hands over a picture it is still drawing, with the sky not there yet: pure black.
// Keep the previous picture in those spots. Alpha counts down, so a real fade to black comes through after 5 draws.
const HOLD = `
precision highp float;
uniform sampler2D image;
uniform sampler2D previous;
uniform vec2 size;
void main() {
  vec2 uv = gl_FragCoord.xy / size;
  vec3 color = texture2D(image, uv).rgb;
  vec4 old = texture2D(previous, uv);
  bool missing = max(color.r, max(color.g, color.b)) < 0.006;
  gl_FragColor = missing ? vec4(old.a > 0.05 ? old.rgb : color, max(old.a - 0.2, 0.0)) : vec4(color, 1.0);
}`

// A Gaussian along `direction`; it runs once across and once down, at half the screen size
const BLUR = `
precision highp float;
uniform sampler2D image;
uniform vec2 size;
uniform vec2 direction;
void main() {
  vec2 uv = gl_FragCoord.xy / size;
  vec3 sum = vec3(0.0);
  float total = 0.0;
  for (int i = -8; i <= 8; i++) {
    float weight = exp(-float(i * i) / 25.0);
    sum += texture2D(image, uv + direction * float(i)).rgb * weight;
    total += weight;
  }
  gl_FragColor = vec4(sum / total, 1.0);
}`

// One panel: rounded box with an optional round hole, tinted so text on it stays readable
const PANEL = `
precision highp float;
uniform sampler2D image;
uniform vec2 size;
uniform vec4 box;
uniform vec4 radii;
uniform float hole;
uniform float slant;
uniform float light;
void main() {
  vec2 p = gl_FragCoord.xy - box.xy;
  // Slanted sides: push the pixel outwards the lower it is
  p.x += sign(p.x) * slant * (0.5 - p.y / box.w * 0.5);
  vec2 side = step(vec2(0.0), p);
  float r = mix(mix(radii.w, radii.z, side.x), mix(radii.x, radii.y, side.x), side.y);
  vec2 q = abs(p) - box.zw + r;
  float edge = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
  float alpha = clamp(0.5 - edge, 0.0, 1.0) * clamp(length(p) - hole + 0.5, 0.0, 1.0);
  vec3 color = texture2D(image, gl_FragCoord.xy / size).rgb;
  color = mix(color * 0.42 + 0.01, color * 0.6 + 0.12, light);
  gl_FragColor = vec4(color * alpha, alpha);
}`

interface Look {
  light: boolean
  /** Corners in CSS pixels before scaling: top left, top right, bottom right, bottom left */
  radii: number[]
  hole: number
  /** How far each side leans in towards the bottom */
  slant: number
}

function build(gl: WebGLRenderingContext, fragment: string) {
  const program = gl.createProgram()!
  for (const [type, source] of [[gl.VERTEX_SHADER, VERTEX], [gl.FRAGMENT_SHADER, fragment]] as const) {
    const shader = gl.createShader(type)!
    gl.shaderSource(shader, source)
    gl.compileShader(shader)
    gl.attachShader(program, shader)
  }
  gl.bindAttribLocation(program, 0, 'position')
  gl.linkProgram(program)
  if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw new Error(`Blur shader failed: ${gl.getProgramInfoLog(program)}`)
  const places = new Map<string, WebGLUniformLocation | null>()
  const at = (name: string) => {
    if (!places.has(name)) places.set(name, gl.getUniformLocation(program, name))
    return places.get(name)!
  }
  return { program, at }
}

function readLook(element: HTMLElement): Look | null {
  const style = getComputedStyle(element)
  const kind = style.getPropertyValue('--glass').trim()
  if (kind !== 'dark' && kind !== 'light') return null
  const corners = [style.borderTopLeftRadius, style.borderTopRightRadius, style.borderBottomRightRadius, style.borderBottomLeftRadius]
  return {
    light: kind === 'light',
    radii: corners.map((corner) => (corner.includes('%') ? (parseFloat(corner) / 100) * element.offsetWidth : parseFloat(corner))),
    hole: parseFloat(style.getPropertyValue('--hole')) || 0,
    slant: parseFloat(style.getPropertyValue('--slant')) || 0,
  }
}

/** Redraws a second. FiveM runs pages at up to 148 or more, and drawing that often starved other resources' pages. */
const RATE = 30

/** `strength` gives 0 to 100. `picture` stands in for the game in a normal browser. */
export function startBlur(canvas: HTMLCanvasElement, strength: () => number, picture?: HTMLCanvasElement) {
  const gl = canvas.getContext('webgl', { alpha: true, antialias: false })
  if (!gl) {
    console.error('WebGL is unavailable, so panels have no blur')
    return { restyle() {}, stop() {} }
  }
  const hold = build(gl, HOLD)
  const blur = build(gl, BLUR)
  const panel = build(gl, PANEL)
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer())
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW)
  gl.enableVertexAttribArray(0)
  gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0)

  const texture = () => {
    const made = gl.createTexture()
    gl.bindTexture(gl.TEXTURE_2D, made)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE)
    return made
  }

  const game = texture()
  if (picture) {
    gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true)
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, picture)
  } else {
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 1, 1, 0, gl.RGBA, gl.UNSIGNED_BYTE, new Uint8Array([128, 128, 128, 255]))
    // FiveM recognises exactly this sequence and puts the live game picture in the texture
    for (const wrap of [gl.CLAMP_TO_EDGE, gl.MIRRORED_REPEAT, gl.REPEAT, gl.CLAMP_TO_EDGE]) gl.texParameterf(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, wrap)
  }

  const target = () => ({ texture: texture(), frame: gl.createFramebuffer() })
  const steps = [target(), target()]
  // The newest complete picture first, the one before it second
  const held = [target(), target()]
  let small = [0, 0]
  function resize() {
    canvas.width = window.innerWidth
    canvas.height = window.innerHeight
    small = [Math.ceil(canvas.width / 2), Math.ceil(canvas.height / 2)]
    for (const step of [...steps, ...held]) {
      gl!.bindTexture(gl!.TEXTURE_2D, step.texture)
      gl!.texImage2D(gl!.TEXTURE_2D, 0, gl!.RGBA, small[0], small[1], 0, gl!.RGBA, gl!.UNSIGNED_BYTE, null)
      gl!.bindFramebuffer(gl!.FRAMEBUFFER, step.frame)
      gl!.framebufferTexture2D(gl!.FRAMEBUFFER, gl!.COLOR_ATTACHMENT0, gl!.TEXTURE_2D, step.texture, 0)
    }
  }
  resize()
  window.addEventListener('resize', resize)

  function pass(from: WebGLTexture | null, to: WebGLFramebuffer | null, x: number, y: number) {
    gl!.bindTexture(gl!.TEXTURE_2D, from)
    gl!.bindFramebuffer(gl!.FRAMEBUFFER, to)
    gl!.viewport(0, 0, small[0], small[1])
    gl!.uniform2f(blur.at('size'), small[0], small[1])
    gl!.uniform2f(blur.at('direction'), x, y)
    gl!.drawArrays(gl!.TRIANGLES, 0, 3)
  }

  const panels = document.getElementsByClassName('glass') as HTMLCollectionOf<HTMLElement>
  let looks = new WeakMap<HTMLElement, { look: Look | null }>()
  let empty = true
  let request = 0
  let timer = 0

  function draw() {
    // A timer between the frames: asking for every frame keeps the page busy even when nothing is drawn
    timer = window.setTimeout(() => (request = requestAnimationFrame(draw)), 1000 / RATE)
    const visible: [DOMRect, Look, number][] = []
    for (const element of panels) {
      let known = looks.get(element)
      if (!known) looks.set(element, (known = { look: readLook(element) }))
      if (!known.look) continue
      const rect = element.getBoundingClientRect()
      if (rect.width > 0) visible.push([rect, known.look, rect.width / element.offsetWidth])
    }
    if (!visible.length && empty) return
    empty = !visible.length

    // How far apart the samples are, in pixels of the half-size picture. The same look on every resolution.
    const spread = (strength() / 50) * (canvas.height / 1080)
    if (!empty) {
      held.reverse()
      gl!.disable(gl!.BLEND)
      gl!.useProgram(hold.program)
      gl!.uniform1i(hold.at('previous'), 1)
      gl!.uniform2f(hold.at('size'), small[0], small[1])
      gl!.activeTexture(gl!.TEXTURE1)
      gl!.bindTexture(gl!.TEXTURE_2D, held[1].texture)
      gl!.activeTexture(gl!.TEXTURE0)
      gl!.bindTexture(gl!.TEXTURE_2D, game)
      gl!.bindFramebuffer(gl!.FRAMEBUFFER, held[0].frame)
      gl!.viewport(0, 0, small[0], small[1])
      gl!.drawArrays(gl!.TRIANGLES, 0, 3)
      // Free it again: the next frame draws into this texture
      gl!.activeTexture(gl!.TEXTURE1)
      gl!.bindTexture(gl!.TEXTURE_2D, null)
      gl!.activeTexture(gl!.TEXTURE0)
    }
    if (!empty && spread > 0) {
      gl!.useProgram(blur.program)
      pass(held[0].texture, steps[0].frame, spread / small[0], 0)
      pass(steps[0].texture, steps[1].frame, 0, spread / small[1])
    }
    gl!.bindFramebuffer(gl!.FRAMEBUFFER, null)
    gl!.viewport(0, 0, canvas.width, canvas.height)
    gl!.clear(gl!.COLOR_BUFFER_BIT)
    if (empty) return

    gl!.useProgram(panel.program)
    gl!.enable(gl!.BLEND)
    gl!.blendFunc(gl!.ONE, gl!.ONE_MINUS_SRC_ALPHA)
    gl!.bindTexture(gl!.TEXTURE_2D, spread > 0 ? steps[1].texture : held[0].texture)
    gl!.uniform2f(panel.at('size'), canvas.width, canvas.height)
    for (const [rect, look, scale] of visible) {
      const bottom = canvas.height - rect.bottom
      const half = Math.min(rect.width, rect.height) / 2
      gl!.viewport(Math.floor(rect.left) - 1, Math.floor(bottom) - 1, Math.ceil(rect.width) + 3, Math.ceil(rect.height) + 3)
      gl!.uniform4f(panel.at('box'), rect.left + rect.width / 2, bottom + rect.height / 2, rect.width / 2, rect.height / 2)
      gl!.uniform4fv(panel.at('radii'), look.radii.map((radius) => Math.min(radius * scale, half)))
      gl!.uniform1f(panel.at('hole'), look.hole * scale)
      gl!.uniform1f(panel.at('slant'), look.slant * scale)
      gl!.uniform1f(panel.at('light'), look.light ? 1 : 0)
      gl!.drawArrays(gl!.TRIANGLES, 0, 3)
    }
  }
  draw()

  return {
    /** Call after a settings change: panel styles are read once and kept. */
    restyle() {
      looks = new WeakMap()
    },
    stop() {
      clearTimeout(timer)
      cancelAnimationFrame(request)
      window.removeEventListener('resize', resize)
    },
  }
}
