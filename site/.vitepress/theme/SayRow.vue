<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import Capsule from './Capsule.vue'
import { saying, still } from './visitor'

const ask = 'Pega as PRs abertas e cria uma tela para eu ver'
const words = ask.split(' ')
const said = ref(words.length)
const speaking = ref(false)
const el = ref<HTMLElement>()
let timer: ReturnType<typeof setTimeout> | undefined
let seen: IntersectionObserver | undefined

/** The request is said once each time the row comes into view. */
function say() {
  said.value = 0
  speaking.value = true
  const step = () => {
    if (said.value === words.length) { speaking.value = false; return }
    timer = setTimeout(step, saying(words[said.value++]))
  }
  timer = setTimeout(step, 500)
}

onMounted(() => {
  if (still()) return
  seen = new IntersectionObserver(([e]) => {
    clearTimeout(timer)
    if (e.isIntersecting) say()
  }, { threshold: 0.8 })
  seen.observe(el.value!)
})
onBeforeUnmount(() => { clearTimeout(timer); seen?.disconnect() })
</script>

<template>
  <li ref="el">
    <div><h3>Você fala</h3><p>Aperte o atalho e peça do seu jeito. O texto aparece enquanto você fala.</p></div>
    <Capsule :ask="ask" :heard="said" :speaking="speaking" />
  </li>
</template>

<style scoped>h3 { font-size: 1.15rem; font-weight: 640; }</style>
