<script setup lang="ts">
import { ref } from 'vue'
import approval from '../../../docs/images/capsule-approval.webp'

// The names are the app's own, in Settings > Ask before.
const modes = [
  { name: 'Important steps', when: 'Antes de rodar comandos e de passos importantes, como enviar, apagar ou comprar.' },
  { name: 'Every change', when: 'Antes de cada passo que muda alguma coisa no seu computador.' },
  { name: 'Commands only', when: 'Só antes de rodar comandos. O resto ele faz direto.' },
  { name: 'Yolo', when: 'Quase nunca. Ele faz tudo direto, até rodar comandos.' },
]
const on = ref(0)
</script>

<template>
  <li>
    <div>
      <h3>Ele pergunta</h3>
      <p aria-live="polite">{{ modes[on].when }}</p>
      <fieldset>
        <legend>Quando ele pergunta</legend>
        <label v-for="(m, i) in modes" :key="m.name"><input v-model="on" type="radio" name="ask" :value="i"><span>{{ m.name }}</span></label>
      </fieldset>
    </div>
    <img :class="{ off: on === 3 }" :src="approval" width="420" height="229" loading="lazy" alt="Cápsula perguntando se pode rodar “gh pr merge 91 --squash”, com os botões Don't allow e Allow">
  </li>
</template>

<style scoped>
h3 { font-size: 1.15rem; font-weight: 640; }
/* Room for two lines, so that nothing moves when the words change. */
p { min-height: 3.2em; }
fieldset { display: inline-flex; margin: 18px 0 0; padding: 3px; border: 1px solid #34373f; border-radius: 10px; background: #1b1d22; }
legend { position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); }
label { position: relative; cursor: pointer; }
input { position: absolute; inset: 0; opacity: 0; cursor: pointer; }
span { display: block; padding: 6px 13px; border: 1px solid transparent; border-radius: 7px; font-size: .94rem; font-weight: 550; white-space: nowrap; color: var(--vp-c-text-2); transition: color .15s, background .15s; }
label:hover span { color: #fff; }
input:checked + span { color: #fff; background: #0c0d10; border-color: #4a4e58; }
input:focus-visible + span { outline: 2px solid #ff8a97; outline-offset: 2px; }
img { height: auto; max-width: 100%; transition: opacity .25s; }
.off { opacity: .22; }
/* Where the four don't fit in one line: beside the picture, and on a phone. */
@media (max-width: 500px), (min-width: 861px) and (max-width: 990px) {
  p { min-height: 4.8em; }
  fieldset { display: grid; grid-template-columns: 1fr 1fr; }
  span { text-align: center; }
}
@media (prefers-reduced-motion: reduce) { span, img { transition: none; } }
</style>
