<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { withBase } from 'vitepress'
import Capsule from './Capsule.vue'
import { still } from './visitor'
import paused from '../../../docs/images/capsule-paused.webp'

/** It works until the reader moves the mouse, as in the app. Without a mouse it shows the end: stopped. */
const stopped = ref(true)
const el = ref<HTMLElement>()
let seen: IntersectionObserver | undefined
let visible = false
let mouse = false
/** Moves before this time don't count: the hand is still on its way from the button. */
let deaf = 0

function go() {
  stopped.value = false
  deaf = performance.now() + 1500
}
function moved(e: PointerEvent) {
  if (e.pointerType !== 'mouse' || !(e.movementX || e.movementY)) return
  if (!mouse) {
    mouse = true
    if (!visible) stopped.value = false
  }
  if (visible && performance.now() > deaf) stopped.value = true
}

onMounted(() => {
  if (still()) return
  addEventListener('pointermove', moved, { passive: true })
  seen = new IntersectionObserver(([e]) => {
    visible = e.isIntersecting
    // Long enough to see it work first.
    if (mouse) go()
  }, { threshold: 0.9 })
  seen.observe(el.value!)
})
onBeforeUnmount(() => { removeEventListener('pointermove', moved); seen?.disconnect() })
</script>

<template>
  <li ref="el">
    <div><h3>Mexeu no mouse, ele para</h3><p>A qualquer momento, encoste no mouse ou no teclado e ele solta tudo na hora. <a :href="withBase('/seguranca')">Como ele se mantém sob controle</a></p></div>
    <div class="both">
      <Transition name="stop">
        <div v-if="stopped" class="paused">
          <img :src="paused" width="420" height="108" loading="lazy" alt="Cápsula em pausa: You moved the mouse, com os botões Cancel e Continue">
          <button type="button" aria-label="Cancelar" @click="go" /><button type="button" aria-label="Continuar" @click="go" />
        </div>
        <Capsule v-else step="Opening Pull requests" />
      </Transition>
    </div>
  </li>
</template>

<style scoped>
h3 { font-size: 1.15rem; font-weight: 640; }
.both { display: grid; align-items: center; max-width: 420px; aspect-ratio: 420 / 108; }
.both > * { grid-area: 1 / 1; min-width: 0; }
.paused { position: relative; }
img { display: block; width: 100%; height: auto; }
/* Over the picture's own two buttons. */
button { position: absolute; top: 62%; bottom: 7%; left: 1.9%; width: 47%; border-radius: 6px; }
button + button { left: 51%; }
button:hover { background: #ffffff14; }
button + button:hover { background: #0000001f; }
button:focus-visible { outline: 2px solid #ff8a97; outline-offset: 2px; }
.stop-enter-active { transition: opacity .12s, transform .42s cubic-bezier(.3, 1.35, .5, 1); }
.stop-leave-active { transition: opacity .12s; }
.stop-enter-from { opacity: 0; transform: scaleY(.5); }
.stop-leave-to { opacity: 0; }
@media (prefers-reduced-motion: reduce) { .stop-enter-active, .stop-leave-active { transition: none; } }
</style>
