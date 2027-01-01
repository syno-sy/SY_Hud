import { settings } from './settings.svelte'

/** Seatbelt sounds, made with Web Audio so there are no files to load or license. */
let audio: AudioContext | undefined
let waiting = false

async function play(draw: (audio: AudioContext, out: AudioNode, at: number) => void) {
  if (waiting || settings.beltSound === 0) return
  audio ??= new AudioContext()
  // A browser holds sound back until the first click; keep one sound at most until then
  waiting = true
  await audio.resume()
  waiting = false
  const out = audio.createGain()
  out.gain.value = settings.beltSound / 100
  out.connect(audio.destination)
  draw(audio, out, audio.currentTime + 0.01)
}

/** Sound that starts at `level` and dies away over `length` seconds */
function fade(audio: AudioContext, out: AudioNode, at: number, length: number, level: number) {
  const gain = audio.createGain()
  gain.gain.setValueAtTime(level, at)
  gain.gain.exponentialRampToValueAtTime(0.0001, at + length)
  gain.connect(out)
  return gain
}

function tone(audio: AudioContext, out: AudioNode, at: number, length: number, level: number, from: number, to = from) {
  const source = audio.createOscillator()
  source.frequency.setValueAtTime(from, at)
  source.frequency.exponentialRampToValueAtTime(to, at + length)
  source.connect(fade(audio, out, at, length, level))
  source.start(at)
  source.stop(at + length)
}

function noise(audio: AudioContext, out: AudioNode, at: number, length: number, level: number, from: number, to = from) {
  const buffer = audio.createBuffer(1, Math.ceil(audio.sampleRate * length), audio.sampleRate)
  const data = buffer.getChannelData(0)
  for (let i = 0; i < data.length; i++) data[i] = Math.random() * 2 - 1
  const source = audio.createBufferSource()
  source.buffer = buffer
  const filter = audio.createBiquadFilter()
  filter.type = 'bandpass'
  filter.Q.value = 1.6
  filter.frequency.setValueAtTime(from, at)
  filter.frequency.exponentialRampToValueAtTime(to, at + length)
  source.connect(filter).connect(fade(audio, out, at, length, level))
  source.start(at)
}

/** The tongue slides in, then locks with a solid click */
export const buckle = () =>
  play((audio, out, at) => {
    noise(audio, out, at, 0.09, 0.25, 1800, 3200)
    noise(audio, out, at + 0.1, 0.035, 1, 3400)
    tone(audio, out, at + 0.1, 0.07, 0.6, 260, 110)
    noise(audio, out, at + 0.135, 0.05, 0.7, 5200)
  })

/** The button clicks, then the belt winds back */
export const unbuckle = () =>
  play((audio, out, at) => {
    noise(audio, out, at, 0.03, 0.9, 2600)
    tone(audio, out, at, 0.05, 0.45, 190, 90)
    noise(audio, out, at + 0.07, 0.42, 0.22, 900, 2600)
    noise(audio, out, at + 0.48, 0.04, 0.4, 1700)
  })

/** One soft "ding" of the dashboard */
export const chime = () =>
  play((audio, out, at) => {
    tone(audio, out, at, 0.7, 0.4, 1046)
    tone(audio, out, at, 0.45, 0.16, 2093)
  })
