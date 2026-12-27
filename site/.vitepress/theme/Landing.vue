<script setup lang="ts">
import { withBase } from 'vitepress'
import Hero from './Hero.vue'
import PluginGrid from './PluginGrid.vue'
import listening from '../../../docs/images/capsule-listening.webp'
import acting from '../../../docs/images/capsule-acting.webp'
import approval from '../../../docs/images/capsule-approval.webp'
import askBefore from '../../../docs/images/ask-before.webp'
import paused from '../../../docs/images/capsule-paused.webp'
import done from '../../../docs/images/capsule-done.webp'
import plugins from '../../../docs/images/plugins.webp'

const repo = 'https://github.com/nathabonfim59/bfazai'
</script>

<template>
  <div class="ld">
    <Hero :repo="repo" />

    <section>
      <h2>Um pedido, do começo ao fim</h2>
      <ol class="turn">
        <li><div><h3>Você fala</h3><p>Aperte o atalho e peça do seu jeito. O texto aparece enquanto você fala.</p></div><img :src="listening" width="420" height="40" loading="lazy" alt="Cápsula ouvindo o pedido"></li>
        <li><div><h3>Ele faz</h3><p>Cada passo aparece na cápsula, no alto ou embaixo da tela.</p></div><img :src="acting" width="310" height="40" loading="lazy" alt="Cápsula mostrando o passo “Opening Pull requests”"></li>
        <li><div><h3>Ele pergunta</h3><p>Antes de rodar um comando, mostra exatamente o que vai rodar e espera o seu sim.</p>
          <div class="ask">
            <h4>Você escolhe quando ele pergunta</h4>
            <img :src="askBefore" width="412" height="28" loading="lazy" alt="Opções de Ask before nas configurações: Important steps, Every change, Commands only e Yolo">
            <p>Nos passos importantes, a cada mudança, só antes de comandos ou, no Yolo, quase nunca.</p>
          </div></div><img :src="approval" width="420" height="229" loading="lazy" alt="Cápsula perguntando se pode rodar “gh pr merge 91 --squash”, com os botões Don't allow e Allow"></li>
        <li><div><h3>Ele responde</h3><p>A resposta fica na tela e, se você quiser, é lida em voz alta.</p></div><img :src="done" width="420" height="114" loading="lazy" alt="Cápsula com a resposta: São 13 PRs abertas, 12 podem entrar e uma é melhor esperar"></li>
      </ol>
    </section>

    <section class="split">
      <div>
        <h2>Mexeu no mouse, ele para</h2>
        <p>Encoste no mouse ou no teclado e o bfazai solta tudo na hora. Quando quiser, mande continuar.</p>
        <p><a :href="withBase('/seguranca')">Como ele se mantém sob controle</a></p>
      </div>
      <img :src="paused" width="420" height="108" loading="lazy" alt="Cápsula em pausa: You moved the mouse, com os botões Cancel e Continue">
    </section>

    <section>
      <h2>Sua voz não sai do computador</h2>
      <p class="intro">O Hex transcreve na sua máquina e o agente recebe texto. Como não há vídeo da tela sendo transmitido o tempo todo, você gasta menos tokens.</p>
      <dl class="data">
        <div><dt>Sua voz</dt><dd>Fica no computador. A transcrição é local.</dd></div>
        <div><dt>O texto do pedido</dt><dd>Vai para o agente que você escolheu.</dd></div>
        <div><dt>A tela</dt><dd>Vai como imagem parada, só quando o agente precisa olhar. No navegador, a extensão lê a página como texto.</dd></div>
      </dl>
    </section>

    <section>
      <h2>Use o agente que você já tem</h2>
      <p class="intro">O bfazai entra com o seu login. Troque de agente quando quiser, nas configurações.</p>
      <dl class="data">
        <div><dt>Claude Code</dt><dd>Com o seu plano do Claude. É o padrão.</dd></div>
        <div><dt>Codex</dt><dd>Com o seu plano do ChatGPT.</dd></div>
        <div><dt>OpenCode</dt><dd>Com os provedores em que você entrou, nos modelos que enxergam imagem.</dd></div>
        <div><dt>LLM local</dt><dd>Ligue o Ollama, ou outro programa, ao OpenCode e escolha o modelo na lista. <a :href="withBase('/instalar#llm-local')">Como fazer</a></dd></div>
      </dl>
    </section>

    <section>
      <h2>Do jeito do seu trabalho, com plugins em Lua</h2>
      <p class="intro">Sete plugins já vêm instalados. Faça o seu à mão ou diga “faz um plugin disso”.</p>
      <div class="plug">
        <div class="code vp-doc"><slot /></div>
        <img :src="plugins" width="980" height="760" loading="lazy" alt="Página Plugins do bfazai com os sete plugins que já vêm instalados">
      </div>
      <PluginGrid />
    </section>

    <section>
      <h2>Instale no seu sistema</h2>
      <ul class="os">
        <li><a :href="withBase('/instalar#linux')"><strong>Linux</strong><span>.deb, .rpm, pacote do Arch ou .tar.zst. Precisa de niri, sway ou outro compositor compatível.</span></a></li>
        <li><a :href="withBase('/instalar#macos')"><strong>macOS</strong><span>macOS 15 ou mais novo, Apple silicon ou Intel.</span></a></li>
        <li><a :href="withBase('/instalar#windows')"><strong>Windows</strong><span>Um zip, sem instalador. x64 ou ARM.</span></a></li>
      </ul>
    </section>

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
section { padding: 72px 0 0; }
section p a, .data a { color: var(--vp-c-brand-1); font-weight: 550; text-underline-offset: 4px; text-decoration: underline; }
.intro { margin: 14px 0 26px; color: var(--vp-c-text-2); font-size: 1.05rem; }
.turn { list-style: none; margin: 30px 0 0; padding: 0; }
.turn li { display: grid; grid-template-columns: 1fr 420px; gap: 40px; align-items: center; padding: 26px 0; border-top: 1px solid var(--vp-c-divider); }
.turn p { color: var(--vp-c-text-2); max-width: 46ch; margin-top: 4px; }
.ask { margin-top: 22px; }
.ask h4 { font-size: .94rem; font-weight: 600; }
.ask img { margin: 10px 0; }
.ask p { font-size: .94rem; }
.split { display: grid; grid-template-columns: 1fr 420px; gap: 40px; align-items: center; }
.split p { margin-top: 14px; color: var(--vp-c-text-2); }
.data > div { display: grid; grid-template-columns: 220px 1fr; gap: 24px; padding: 16px 0; border-top: 1px solid var(--vp-c-divider); }
.data dt { font-weight: 620; }
.data dd { margin: 0; color: var(--vp-c-text-2); max-width: 62ch; }
.plug { display: grid; grid-template-columns: minmax(0, 1fr) minmax(0, 1.15fr); gap: 28px; align-items: center; margin-bottom: 20px; }
.plug > img { border-radius: 12px; border: 1px solid #2a2d34; }
.os { list-style: none; padding: 0; margin: 26px 0 0; }
.os a { display: grid; grid-template-columns: 220px 1fr; gap: 24px; padding: 18px 0; border-top: 1px solid var(--vp-c-divider); }
.os strong { font-size: 1.15rem; color: var(--vp-c-brand-1); }
.os span { color: var(--vp-c-text-2); }
.os a:hover strong { text-decoration: underline; text-underline-offset: 4px; }
footer { display: flex; flex-wrap: wrap; gap: 24px; margin-top: 72px; padding: 28px 0 48px; border-top: 1px solid var(--vp-c-divider); color: var(--vp-c-text-2); }
footer a:hover { color: var(--vp-c-text-1); }
a:focus-visible { outline: 2px solid #ff8a97; outline-offset: 3px; border-radius: 6px; }
@media (max-width: 860px) {
  section { padding-top: 56px; }
  .turn li, .split, .plug { grid-template-columns: minmax(0, 1fr); gap: 18px; }
  .data > div, .os a { grid-template-columns: 1fr; gap: 4px; }
}
</style>
