<script setup lang="ts">
import { ref } from 'vue'
import '@fontsource-variable/noto-sans'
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
/* The app's own switch: the sizes and colors of hud/theme.blood. */
fieldset { display: inline-flex; margin: 16px 0 0; padding: 1px; border: 1px solid #2e2e2e; border-radius: 6px; background: #242424; }
legend { position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); }
label { position: relative; cursor: pointer; }
/* Easier to hit than it looks. */
input { position: absolute; inset: -8px 0; width: 100%; height: calc(100% + 16px); margin: 0; opacity: 0; cursor: pointer; }
span { display: block; padding: 0 11px; border: 1px solid transparent; border-radius: 4px; font: 500 13px/22px 'Noto Sans Variable', 'Noto Sans', sans-serif; white-space: nowrap; color: #aeaeae; transition: color .15s; }
label:hover span { color: #fafafa; }
input:checked + span { color: #fafafa; background: #161616; border-color: #505050; }
input:focus-visible + span { outline: 2px solid #7d9bff; outline-offset: 1px; }
img { height: auto; max-width: 100%; transition: opacity .25s; }
.off { opacity: .22; }
@media (max-width: 500px), (min-width: 861px) and (max-width: 990px) { p { min-height: 4.8em; } }
/* Where the four don't fit in one line: beside the picture, and on a phone. */
@media (max-width: 470px), (min-width: 861px) and (max-width: 930px) {
  fieldset { display: inline-grid; grid-template-columns: auto auto; row-gap: 6px; }
  input { inset: -3px 0; height: calc(100% + 6px); }
  span { text-align: center; }
}
@media (prefers-reduced-motion: reduce) { span, img { transition: none; } }
</style>
