<script setup lang="ts">
import { withBase } from 'vitepress'
import AskRow from './AskRow.vue'
import Hero from './Hero.vue'
import Install from './Install.vue'
import PluginGrid from './PluginGrid.vue'
import listening from '../../../docs/images/capsule-listening.webp'
import acting from '../../../docs/images/capsule-acting.webp'
import paused from '../../../docs/images/capsule-paused.webp'
import done from '../../../docs/images/capsule-done.webp'

const repo = 'https://github.com/nathabonfim59/bfazai'
</script>

<template>
  <div class="ld">
    <Hero :repo="repo" />

    <section>
      <h2>Use o agente que você já tem</h2>
      <p class="intro">O bfazai entra com o seu login, sem assinatura nova. Dá para trocar a qualquer hora.</p>
      <dl class="agents">
        <div><dt>Claude Code</dt><dd>Com o seu plano do Claude. É o padrão.</dd></div>
        <div><dt>Codex</dt><dd>Com o seu plano do ChatGPT.</dd></div>
        <div><dt>OpenCode</dt><dd>Com os provedores em que você entrou.</dd></div>
        <div><dt>LLM local</dt><dd>Com o Ollama, o LM Studio ou outro. <a :href="withBase('/instalar#llm-local')">Como ligar</a></dd></div>
      </dl>
    </section>

    <section>
      <h2>Um pedido, do começo ao fim</h2>
      <ol class="turn">
        <li><div><h3>Você fala</h3><p>Aperte o atalho e peça do seu jeito. O texto aparece enquanto você fala.</p></div><img :src="listening" width="420" height="40" loading="lazy" alt="Cápsula ouvindo o pedido"></li>
        <li><div><h3>Ele faz</h3><p>Cada passo aparece na cápsula, no alto ou embaixo da tela.</p></div><img :src="acting" width="310" height="40" loading="lazy" alt="Cápsula mostrando o passo “Opening Pull requests”"></li>
        <AskRow />
        <li><div><h3>Ele responde</h3><p>A resposta fica na tela e, se você quiser, é lida em voz alta.</p></div><img :src="done" width="420" height="114" loading="lazy" alt="Cápsula com a resposta: São 13 PRs abertas, 12 podem entrar e uma é melhor esperar"></li>
        <li><div><h3>Mexeu no mouse, ele para</h3><p>A qualquer momento, encoste no mouse ou no teclado e ele solta tudo na hora. <a :href="withBase('/seguranca')">Como ele se mantém sob controle</a></p></div><img :src="paused" width="420" height="108" loading="lazy" alt="Cápsula em pausa: You moved the mouse, com os botões Cancel e Continue"></li>
      </ol>
    </section>

    <section>
      <h2>Do jeito do seu trabalho, com plugins</h2>
      <p class="intro">Sete já vêm instalados, e você pode criar os seus.</p>
      <PluginGrid />
      <div class="own">
        <div>
          <h3>Faça o seu em Lua</h3>
          <p>Resolveu algo com o agente? Diga “faz um plugin disso” e ele escreve. Ou escreva você: este abre qualquer projeto pelo nome.</p>
          <p><a :href="`${repo}/blob/main/docs/plugins.md`">Guia de plugins, em inglês</a></p>
        </div>
        <div class="code vp-doc"><slot /></div>
      </div>
    </section>

    <section class="private">
      <div>
        <h2>Sua voz não sai do computador</h2>
        <p class="intro">O Hex transcreve na sua máquina e o agente recebe texto. A tela não é transmitida o tempo todo, então você também gasta menos tokens.</p>
      </div>
      <dl class="data">
        <div><dt>Sua voz</dt><dd>Fica no computador.</dd></div>
        <div><dt>O texto do pedido</dt><dd>Vai para o agente que você escolheu.</dd></div>
        <div><dt>A tela</dt><dd>Vai como imagem parada, só quando o agente precisa olhar. No navegador, a extensão lê a página como texto.</dd></div>
      </dl>
    </section>

    <Install :repo="repo" />

    <footer>
      <a :href="repo">GitHub</a><a :href="`${repo}/releases`">Versões</a><a :href="`${repo}/blob/main/LICENSE`">Licença MIT</a>
    </footer>
  </div>
</template>

<style scoped>
.ld { max-width: 1120px; margin: 0 auto; padding: 0 24px; color: var(--vp-c-text-1); line-height: 1.6; }
img { height: auto; max-width: 100%; }
h2 { font-size: clamp(1.6rem, 3vw, 2.2rem); line-height: 1.15; letter-spacing: -.02em; font-weight: 680; text-wrap: balance; }
h3 { font-size: 1.15rem; font-weight: 640; }
p { max-width: 62ch; }
.ld > section { padding: 96px 0 0; }
.ld > .hero + section { padding-top: 56px; }
section p a, .agents a { color: var(--vp-c-brand-1); font-weight: 550; text-underline-offset: 4px; text-decoration: underline; }
.intro { margin-top: 14px; text-wrap: pretty; color: var(--vp-c-text-2); font-size: 1.05rem; }
dl { margin: 0; }
dt { font-weight: 640; }
dd { margin: 0; color: var(--vp-c-text-2); }
.agents { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 28px; margin-top: 30px; }
.agents > div { padding-top: 16px; border-top: 1px solid #3a3e48; }
.agents dt { font-size: 1.15rem; margin-bottom: 4px; }
.turn { list-style: none; margin: 30px 0 0; padding: 0; }
.turn :deep(li) { display: grid; grid-template-columns: 1fr 420px; gap: 40px; align-items: center; padding: 26px 0; border-top: 1px solid var(--vp-c-divider); }
.turn :deep(p) { color: var(--vp-c-text-2); max-width: 46ch; margin-top: 4px; }
.own { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.15fr); gap: 48px; align-items: center; margin-top: 40px; }
.own p { margin-top: 8px; color: var(--vp-c-text-2); max-width: 46ch; }
.private { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.15fr); gap: 48px; align-items: start; }
.data > div { display: grid; grid-template-columns: 160px 1fr; gap: 24px; padding: 16px 0; border-top: 1px solid var(--vp-c-divider); }
.data > div:first-child { border-top: 0; padding-top: 6px; }
footer { display: flex; flex-wrap: wrap; gap: 24px; margin-top: 72px; padding: 28px 0 48px; border-top: 1px solid var(--vp-c-divider); color: var(--vp-c-text-2); }
footer a:hover { color: var(--vp-c-text-1); }
a:focus-visible { outline: 2px solid #ff8a97; outline-offset: 3px; border-radius: 6px; }
@media (max-width: 860px) {
  .ld > section { padding-top: 68px; }
  .turn :deep(li), .own, .private { grid-template-columns: minmax(0, 1fr); gap: 18px; }
  .agents { grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 24px 20px; }
}
@media (max-width: 560px) { .data > div { grid-template-columns: 1fr; gap: 2px; } }
</style>
