<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from 'vue'
import Wave from './Wave.vue'
import { withBase } from 'vitepress'
import telas from '../../../docs/images/canvas-prs.webp'
import navegador from '../../../docs/images/hero/navegador.webp'
import raioX from '../../../docs/images/hero/navegador-raio-x.webp'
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
  { name: 'Controle do navegador', screen: navegador, xray: raioX, said: falaNavegador, ask: 'Abre os dez primeiros artigos em abas novas', alt: 'Hacker News no navegador, com os artigos abertos em outras abas. Um corte na diagonal mostra o que o agente recebe da página: a lista de links, cada um com seu número' },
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
  else later(slides[shown.value].xray ? 6000 : 4400, next)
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

function move(by: number) { pick((heard.value + by + slides.length) % slides.length) }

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
    <div class="words">
      <h1><span class="past">Digitar código já ficou para trás.</span> <span>Mexer no computador é o próximo.</span></h1>
      <p class="lead">Você fala e o bfazai faz: olha a tela, clica, digita e roda comandos no seu computador. Grátis, de código aberto, para Windows, macOS e Linux.</p>
      <p class="actions">
        <a class="btn main" :href="withBase('/instalar')">Instalar</a>
        <a class="btn" :href="repo">Ver o código</a>
      </p>
    </div>
    <figure class="stage">
      <Wave class="wave" :loud="frame < FRAMES - 1" />
      <figcaption>
        <Transition name="name" mode="out-in"><span :key="shown">{{ slides[shown].name }}</span></Transition>
        <span class="keys">
          <button type="button" aria-label="Exemplo anterior" @click="move(-1)"><svg viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 5 8l5 5" /></svg></button>
          <button type="button" :aria-label="playing ? 'Pausar os exemplos' : 'Passar os exemplos'" @click="toggle"><svg viewBox="0 0 16 16" aria-hidden="true"><path :d="playing ? 'M5.5 3.5v9M10.5 3.5v9' : 'M5 3v10l8-5z'" /></svg></button>
          <button type="button" aria-label="Próximo exemplo" @click="move(1)"><svg viewBox="0 0 16 16" aria-hidden="true"><path d="m6 3 5 5-5 5" /></svg></button>
        </span>
      </figcaption>
      <div class="screens">
        <div v-for="(s, i) in slides" :key="s.name" class="screen" :class="{ on: shown === i }" :aria-hidden="shown !== i">
          <img :src="s.screen" width="956" height="580" :alt="s.alt">
          <div v-if="s.xray" class="xray"><i class="cut" /><img class="cut" :src="s.xray" width="956" height="506" alt=""></div>
        </div>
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

<style>
/* How far from the left the cut of the x-ray meets the bottom of the page. */
@property --cut { syntax: '<percentage>'; inherits: true; initial-value: 100%; }
</style>

<style scoped>
.hero {
  display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 2fr); gap: 52px; align-items: center;
  margin-inline: calc(50% - min(688px, 50vw - 32px)); padding: 26px 0 44px;
}
.words { position: relative; z-index: 1; }
h1 { font-size: clamp(2.2rem, 3.3vw, 3.3rem); line-height: 1.06; letter-spacing: -.035em; font-weight: 700; }
h1 span { display: block; text-wrap: balance; }
h1 .past { color: #7f848f; margin-bottom: .22em; }
.lead { font-size: 1.12rem; color: var(--vp-c-text-2); max-width: 46ch; margin-top: 22px; }
.actions { display: flex; flex-wrap: wrap; gap: 12px; margin-top: 26px; }
.btn { padding: 11px 22px; border-radius: 10px; font-weight: 620; background: #23262d; color: #fff; transition: background .15s; }
.btn:hover { background: #2f333c; }
.btn.main { background: #d8122a; }
.btn.main:hover { background: #b90e22; }
a:focus-visible, button:focus-visible { outline: 2px solid #ff8a97; outline-offset: 3px; }
/* As wide as its column, and never so tall that the capsule leaves the first screen. */
.stage { position: relative; margin: 0 0 0 auto; width: min(100%, max(520px, (100svh - 190px) * 956 / 580)); }
figcaption { position: relative; display: flex; justify-content: space-between; align-items: center; height: 32px; margin-bottom: 6px; font-size: .875rem; font-weight: 550; color: #c9ccd3; }
.name-enter-active, .name-leave-active { transition: opacity .16s, transform .16s; }
.name-enter-from { opacity: 0; transform: translateY(5px); }
.name-leave-to { opacity: 0; transform: translateY(-5px); }
.keys { display: flex; gap: 2px; transition: opacity .15s; }
.keys button { display: grid; place-items: center; width: 32px; height: 32px; border-radius: 8px; color: var(--vp-c-text-2); }
.keys button:hover { color: #fff; background: #23262d; }
.keys svg { width: 16px; height: 16px; fill: none; stroke: currentColor; stroke-width: 1.7; stroke-linecap: round; stroke-linejoin: round; }
@media (hover: hover) {
  .keys { opacity: 0; }
  .stage:hover .keys, .stage:focus-within .keys { opacity: 1; }
}
.screens { position: relative; aspect-ratio: 956 / 580; border-radius: 14px; border: 1px solid #34373f; overflow: hidden; background: #080808; box-shadow: 0 24px 70px #000a; }
.screen { position: absolute; inset: 0; opacity: 0; transition: opacity .35s; }
.screen.on { opacity: 1; }
.screen > img { width: 100%; height: 100%; object-fit: cover; }
.xray { position: absolute; inset: 12.76% 0 0; container-type: size; --cut: 100%; }
.on .xray { --cut: 16%; transition: --cut 1.3s cubic-bezier(.2, .8, .2, 1) .7s; }
/* Going up by the page's height while going right by the same is 45 degrees. */
.cut { position: absolute; inset: 0; width: 100%; height: 100%; max-width: none; clip-path: polygon(calc(var(--cut) + var(--in, 0px) + 100cqh) 0, 200% 0, 200% 100%, calc(var(--cut) + var(--in, 0px)) 100%); }
i.cut { background: #ff4d62; }
img.cut { --in: 4px; }
.hud { position: absolute; left: 50%; bottom: -20px; transform: translateX(-50%); width: min(480px, 88%); filter: drop-shadow(0 10px 28px #000c); }
.hud > img { display: block; width: 100%; height: auto; }
.said { aspect-ratio: 840 / 80; overflow: hidden; }
.said img { display: block; width: 100%; height: auto; max-width: none; }
.wave { position: absolute; right: -24px; bottom: -84px; width: calc(100% + 60vw); max-width: 1448px; height: 170px; pointer-events: none; }
@media (max-width: 960px) {
  .hero { grid-template-columns: minmax(0, 1fr); gap: 26px; margin-inline: 0; }
  .stage { margin: 0 auto; width: 100%; }
  .wave { width: calc(100% + 48px); }
}
@media (prefers-reduced-motion: reduce) { .screen, .on .xray, .name-enter-active, .name-leave-active { transition: none; } }
</style>
