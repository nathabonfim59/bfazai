<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'

/** The capsule's dotted voice, wide: two strands that cross, taller while it is `loud`. */
const props = defineProps<{ loud: boolean }>()
const el = ref<HTMLCanvasElement>()
const GAP = 9
const ROWS = 5
let raf = 0
let seen: IntersectionObserver | undefined
let sized: ResizeObserver | undefined

onMounted(() => {
  const canvas = el.value!
  const c = canvas.getContext('2d')!
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches
  let w = 0, h = 0, level = 0.45, last = 0

  function draw(t: number) {
    c.clearRect(0, 0, w, h)
    for (let x = GAP; x < w; x += GAP) {
      const edge = Math.min(1, x / (w * 0.3), (w - x) / 60)
      const swell = level * (0.65 + 0.35 * Math.sin(x * 0.006 - t * 0.9))
      const y = Math.sin(x * 0.014 + t * 1.1) * swell * h * 0.36
      for (const side of [1, -1]) {
        for (let r = 0; r < ROWS; r++) {
          const far = Math.abs(r - (ROWS - 1) / 2) / ROWS
          c.globalAlpha = edge * (0.85 - far * 1.5) * (side === 1 ? 1 : 0.5)
          c.fillStyle = far === 0 ? '#ff7484' : '#e5142b'
          c.beginPath()
          c.arc(x, h / 2 + side * y + (r - (ROWS - 1) / 2) * GAP * 0.8, 1.7 - far * 1.6, 0, 7)
          c.fill()
        }
      }
    }
  }
  function loop(now: number) {
    raf = requestAnimationFrame(loop)
    const dt = Math.min(0.1, (now - last) / 1000)
    last = now
    level += ((props.loud ? 1 : 0.45) - level) * (1 - Math.exp(-dt * 2.2))
    draw(now / 1000)
  }
  sized = new ResizeObserver(() => {
    const k = Math.min(2, devicePixelRatio)
    w = canvas.clientWidth
    h = canvas.clientHeight
    canvas.width = w * k
    canvas.height = h * k
    c.scale(k, k)
    draw(last / 1000)
  })
  sized.observe(canvas)
  if (still) return
  seen = new IntersectionObserver(([e]) => {
    cancelAnimationFrame(raf)
    if (e.isIntersecting) raf = requestAnimationFrame(loop)
  })
  seen.observe(canvas)
})
onBeforeUnmount(() => {
  cancelAnimationFrame(raf)
  seen?.disconnect()
  sized?.disconnect()
})
</script>

<template><canvas ref="el" aria-hidden="true" /></template>
