<script setup lang="ts">
import { ref } from 'vue'
import '@fontsource-variable/noto-sans'
import { useWords } from './words'

// The names are the app's own, in Settings > Ask before.
const modes = ['Important steps', 'Every change', 'Commands only', 'Yolo']
const w = useWords()
const on = ref(0)
</script>

<template>
  <li>
    <div>
      <h3>{{ w.turn.asks }}</h3>
      <p aria-live="polite">{{ w.turn.modes[on] }}</p>
      <fieldset>
        <legend>{{ w.turn.when }}</legend>
        <label v-for="(m, i) in modes" :key="m"><input v-model="on" type="radio" name="ask" :value="i"><span>{{ m }}</span></label>
      </fieldset>
    </div>
    <img :class="{ off: on === 3 }" :src="w.turn.approval" width="420" height="229" loading="lazy" :alt="w.turn.approvalAlt">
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
