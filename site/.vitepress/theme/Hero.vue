<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { withBase } from 'vitepress'
import telas from '../../../docs/images/canvas-prs.webp'
import navegador from '../../../docs/images/hero/navegador.webp'
import agentes from '../../../docs/images/hero/agentes.webp'
import anotacoes from '../../../docs/images/hero/anotacoes.webp'
import voz from '../../../docs/images/hero/voz.webp'
import lembretes from '../../../docs/images/hero/lembretes.webp'
import falaTelas from '../../../docs/images/hero/fala-telas.webp'
import falaNavegador from '../../../docs/images/hero/fala-navegador.webp'
import falaAgentes from '../../../docs/images/hero/fala-agentes.webp'
import falaAnotacoes from '../../../docs/images/hero/fala-anotacoes.webp'
import falaVoz from '../../../docs/images/hero/fala-voz.webp'
import falaLembretes from '../../../docs/images/hero/fala-lembretes.webp'
import resposta from '../../../docs/images/hero/resposta.webp'

defineProps<{ repo: string }>()

// `said` is a strip of the capsule while it hears the request: FRAMES pictures, one below the other.
const FRAMES = 6
const slides = [
  { name: 'Telas sob medida', screen: telas, said: falaTelas, ask: 'Pega as PRs abertas e cria uma tela para eu ver', alt: 'Tela criada pelo agente com 13 pull requests, uma recomendação para cada uma e botões de merge, esperar e fechar' },
  { name: 'Navegador', screen: navegador, said: falaNavegador, ask: 'Abre os dez primeiros artigos em abas novas', alt: 'Navegador no Hacker News com os dez primeiros artigos abertos em outras abas' },
  { name: 'Seus agentes', screen: agentes, said: falaAgentes, ask: 'Vê como está o agente no ttb e me mostra', alt: 'Painel com o que um agente rodando no ttb já fez, o que falta e um botão para autorizar o commit' },
  { name: 'Anotações na tela', screen: anotacoes, said: falaAnotacoes, ask: 'Marca onde eu vejo as conversas anteriores', alt: 'Janela do bfazai com um retângulo amarelo desenhado em volta de Conversations' },
  { name: 'Resposta em voz alta', screen: voz, said: falaVoz, ask: 'Resume esse artigo e me conta em voz alta', answer: resposta, alt: 'Resumo de um artigo em tela cheia, com a resposta que o bfazai lê em voz alta' },
  { name: 'Lembretes', screen: lembretes, said: falaLembretes, ask: 'Me lembra de ler esse artigo daqui a pouco', alt: 'Lembrete no canto da tela: hora de ler o artigo, com os botões Feito, Mais 10 minutos e Abrir' },
]

const shown = ref(0)
const heard = ref(0)
const frame = ref(FRAMES - 1)
const answering = ref(false)
const playing = ref(false)
let timer: ReturnType<typeof setTimeout> | undefined

function later(ms: number, then: () => void) {
  clearTimeout(timer)
  timer = setTimeout(then, ms)
}

/** The request is whole: its effect shows, then the answer, then the next request. */
function effect() {
  shown.value = heard.value
  const next = () => { if (playing.value) hear((heard.value + 1) % slides.length) }
  if (slides[shown.value].answer) later(1600, () => { answering.value = true; later(4400, next) })
  else later(4400, next)
}

function hear(i: number) {
  heard.value = i
  frame.value = 0
  answering.value = false
  const step = () => {
    if (frame.value === FRAMES - 1) return later(500, effect)
    frame.value++
    later(330, step)
  }
  later(330, step)
}

function pick(i: number) {
  playing.value = false
  heard.value = i
  frame.value = FRAMES - 1
  answering.value = false
  effect()
}

function toggle() {
  playing.value = !playing.value
  if (playing.value) return hear((shown.value + 1) % slides.length)
  // What was being heard goes back to what is on the screen.
  if (heard.value !== shown.value) pick(shown.value)
  else clearTimeout(timer)
}

onMounted(() => {
  if (matchMedia('(prefers-reduced-motion: reduce)').matches) return
  playing.value = true
  effect()
})
onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
  <header class="hero">
    <h1><span>Digitar código já ficou para trás.</span> <span>Mexer no computador é o próximo.</span></h1>
    <div>
      <p class="lead">Você fala e o bfazai faz: olha a tela, clica, digita e roda comandos no seu computador. Grátis, de código aberto, para Windows, macOS e Linux.</p>
      <p class="actions">
        <a class="btn main" :href="withBase('/instalar')">Instalar</a>
        <a class="btn" :href="repo">Ver o código</a>
      </p>
      <div class="picks" role="group" aria-label="Exemplos do que dá para pedir">
        <button v-for="(s, i) in slides" :key="s.name" type="button" :aria-pressed="heard === i" @click="pick(i)">{{ s.name }}</button>
        <button type="button" class="play" :aria-label="playing ? 'Pausar os exemplos' : 'Passar os exemplos'" @click="toggle">
          <svg viewBox="0 0 16 16" width="14" height="14" fill="currentColor" aria-hidden="true"><path :d="playing ? 'M4 3h3v10H4zM9 3h3v10H9z' : 'M4.5 2.5v11l9-5.5z'" /></svg>
        </button>
      </div>
    </div>
    <figure class="stage">
      <div class="screens">
        <img v-for="(s, i) in slides" :key="s.name" :class="{ on: shown === i }" :src="s.screen" width="956" height="580" :alt="s.alt" :aria-hidden="shown !== i">
      </div>
      <div class="hud">
        <img v-if="answering" :src="slides[heard].answer" width="420" height="94" alt="Cápsula com a resposta que é lida em voz alta">
        <div v-else class="said" role="img" :aria-label="`Cápsula do bfazai ouvindo: “${slides[heard].ask}”`">
          <img v-for="(s, i) in slides" v-show="heard === i" :key="s.name" :src="s.said" :style="{ transform: `translateY(${-100 * frame / FRAMES}%)` }" width="420" height="240" alt="">
        </div>
      </div>
    </figure>
  </header>
</template>

<style scoped>
.hero { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 2.1fr); gap: 34px 48px; align-items: start; padding-top: 38px; }
h1 { grid-column: 1 / -1; font-size: clamp(2.1rem, 5.5vw, 4rem); line-height: 1.08; letter-spacing: -.035em; font-weight: 700; text-wrap: balance; }
h1 span { display: block; }
.lead { font-size: 1.2rem; color: var(--vp-c-text-2); max-width: 54ch; }
.actions { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 26px; }
.btn { padding: 11px 22px; border-radius: 10px; font-weight: 620; background: #23262d; color: #fff; transition: background .15s; }
.btn:hover { background: #2f333c; }
.btn.main { background: #d8122a; }
.btn.main:hover { background: #b90e22; }
.picks { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 28px; }
.picks button { min-height: 32px; padding: 4px 11px; border: 1px solid #2f333c; border-radius: 8px; font-size: .875rem; color: var(--vp-c-text-2); transition: color .15s, background .15s; }
.picks button:hover { color: #fff; }
.picks button[aria-pressed='true'] { color: #fff; background: #23262d; border-color: #5a606c; }
.picks .play { display: grid; place-items: center; width: 34px; padding: 0; }
a:focus-visible, button:focus-visible { outline: 2px solid #ff8a97; outline-offset: 3px; }
.stage { position: relative; margin: 0; }
.screens { position: relative; aspect-ratio: 956 / 580; border-radius: 14px; border: 1px solid #2a2d34; overflow: hidden; background: #080808; }
.screens img { position: absolute; inset: 0; width: 100%; height: 100%; object-fit: cover; opacity: 0; transition: opacity .35s; }
.screens img.on { opacity: 1; }
.hud { position: absolute; left: 50%; bottom: -20px; transform: translateX(-50%); width: min(460px, 88%); filter: drop-shadow(0 10px 28px #000c); }
.hud > img { display: block; width: 100%; height: auto; }
.said { aspect-ratio: 840 / 80; overflow: hidden; }
.said img { display: block; width: 100%; height: auto; max-width: none; }
@media (max-width: 860px) {
  .hero { grid-template-columns: minmax(0, 1fr); gap: 24px; }
}
@media (prefers-reduced-motion: reduce) { .screens img { transition: none; } }
</style>
