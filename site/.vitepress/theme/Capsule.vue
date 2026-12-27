<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import '@fontsource-variable/noto-sans'

/** The capsule while it listens, drawn live with the numbers of `hud/view.blood` and `hud/theme.blood`. */
const props = defineProps<{ ask: string, heard: number, speaking: boolean }>()

const words = computed(() => props.ask.split(' '))
// The newest words may still change, so they are muted until the request ends.
const sure = computed(() => props.speaking ? Math.max(0, props.heard - 3) : props.heard)

const COLS = 21
const ROWS = 9
const PITCH = 2.6
const HALF = COLS * PITCH / 2
const TALL = 40
/** Seconds the voice takes from the middle to the ends. */
const TRAVEL = 0.45
const BASE = [255, 42, 45]
const CORE = [255, 179, 168]

const el = ref<HTMLCanvasElement>()
let raf = 0
let seen: IntersectionObserver | undefined
let sized: ResizeObserver | undefined

const bump = (d: number, w: number) => Math.exp(-(d / w) * (d / w))
function smoothstep(a: number, b: number, x: number) {
  const k = Math.min(1, Math.max(0, (x - a) / (b - a)))
  return k * k * (3 - 2 * k)
}
/** How loud somebody talking is at `t`: syllables inside slower phrases. */
function voice(t: number) {
  const syllable = 0.5 + 0.5 * Math.sin(t * 17 + 2.2 * Math.sin(t * 3.1))
  const phrase = 0.62 + 0.38 * Math.sin(t * 2.3 + 1.4 * Math.sin(t * 1.3))
  return (0.15 + 0.85 * syllable) * phrase
}

onMounted(() => {
  const canvas = el.value!
  const c = canvas.getContext('2d')!
  // Levels with their times, newest last.
  const past: [number, number][] = []
  let gain = props.speaking ? 1 : 0.12
  let before = 0

  function loud(t: number) {
    let i = past.length - 1
    while (i > 0 && past[i][0] > t) i--
    if (i < 0) return 0
    const [a, x] = past[i]
    const [b, y] = past[Math.min(i + 1, past.length - 1)]
    return b > a ? x + (y - x) * Math.min(1, Math.max(0, (t - a) / (b - a))) : x
  }

  function draw(t: number) {
    c.clearRect(0, 0, HALF * 2, TALL)
    const turn = t * Math.PI * 2 * 0.9
    const mid = (ROWS - 1) / 2
    for (let i = 0; i < COLS; i++) {
      const x = (i + 0.5) * PITCH - HALF
      const far = Math.abs(x) / HALF
      const taper = 1 - smoothstep(0.45, 1, far)
      const level = Math.sqrt(loud(t - far * TRAVEL))
      const swing = (0.55 + 3.3 * level) * (0.25 + 0.75 * taper)
      const angle = x / 21 * Math.PI + turn
      const wave = Math.sin(angle) + 0.32 * Math.sin(2.3 * angle - 1.7 * turn)
      for (let j = 0; j < ROWS; j++) {
        const row = j - mid
        const near = Math.min(1, bump(row - swing * wave, 0.72) + 0.8 * bump(row + swing * wave, 0.72))
        const power = near * (0.42 + 0.58 * level) * (0.45 + 0.55 * taper)
        const rest = 0.1 * (1 - 0.7 * smoothstep(0.35, 0.95, Math.abs(row) / mid)) * (1 - 0.6 * far)
        const k = Math.min(1, power * power * 0.9)
        const [r, g, b] = BASE.map((v, n) => Math.round(v + (CORE[n] - v) * k))
        c.fillStyle = `rgba(${r},${g},${b},${rest + (0.96 - rest) * power ** 0.9})`
        c.beginPath()
        c.arc(HALF + x, TALL / 2 + row * PITCH, (0.3 + 0.16 * power ** 0.6) * PITCH, 0, 7)
        c.fill()
      }
    }
  }

  function step(t: number) {
    const dt = Math.min(0.1, t - before)
    before = t
    gain += ((props.speaking ? 1 : 0.12) - gain) * (1 - Math.exp(-dt * 7))
    past.push([t, voice(t) * gain])
    while (past.length > 2 && past[1][0] < t - TRAVEL) past.shift()
    draw(t)
  }
  function loop(now: number) {
    raf = requestAnimationFrame(loop)
    step(now / 1000)
  }

  // One picture that stands still, until the first frame or for good.
  for (let t = 0; t <= 1; t += 0.02) { past.push([t, voice(t) * 0.6]) }
  before = 1
  sized = new ResizeObserver(() => {
    const k = canvas.clientWidth / (HALF * 2) * Math.min(3, devicePixelRatio)
    canvas.width = Math.round(HALF * 2 * k)
    canvas.height = Math.round(TALL * k)
    c.setTransform(k, 0, 0, k, 0, 0)
    draw(before)
  })
  sized.observe(canvas)
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return
  seen = new IntersectionObserver((all) => {
    cancelAnimationFrame(raf)
    if (!all[all.length - 1].isIntersecting) return
    past.length = 0
    raf = requestAnimationFrame(loop)
  })
  seen.observe(canvas)
})
onBeforeUnmount(() => {
  cancelAnimationFrame(raf)
  seen?.disconnect()
  sized?.disconnect()
})
</script>

<template>
  <div class="size">
    <div class="capsule" role="img" :aria-label="`Cápsula do bfazai ouvindo: “${ask}”`">
      <canvas ref="el" />
      <span class="words"><span v-for="(w, i) in words.slice(0, heard)" :key="ask + i" :class="{ sure: i < sure }">{{ w }}{{ ' ' }}</span></span>
      <svg viewBox="0 0 16 16"><path d="m4 4 8 8M12 4l-8 8" /></svg>
    </div>
  </div>
</template>

<style scoped>
/* --u is one logical pixel of the app's 420 by 40 capsule. */
.size { container-type: inline-size; }
.capsule { --u: calc(100cqw / 420); position: relative; height: calc(40 * var(--u)); border-radius: calc(14 * var(--u)); background: #161616; box-shadow: inset 0 0 0 1px #3a3a3a; }
canvas { position: absolute; left: calc(12 * var(--u)); top: 0; width: calc(54.6 * var(--u)); height: 100%; }
.words { position: absolute; left: calc(76 * var(--u)); top: 0; white-space: pre; font: 400 calc(13 * var(--u)) / calc(40 * var(--u)) 'Noto Sans Variable', 'Noto Sans', sans-serif; }
.words span { color: #aeaeae; transition: color .25s; animation: word .18s ease-out; }
.words .sure { color: #fafafa; }
@keyframes word { from { opacity: 0; } }
svg { position: absolute; right: calc(12 * var(--u)); top: calc(12 * var(--u)); width: calc(16 * var(--u)); fill: none; stroke: #aeaeae; stroke-width: 1.3; stroke-linecap: round; }
@media (prefers-reduced-motion: reduce) { .words span { animation: none; transition: none; } }
</style>
