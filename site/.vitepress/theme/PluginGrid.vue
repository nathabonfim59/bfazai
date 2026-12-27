<script setup lang="ts">
import { withBase } from 'vitepress'
</script>

<template>
  <ul class="grid">
    <li>
      <svg viewBox="0 0 48 48" aria-hidden="true">
        <rect x="5" y="8" width="38" height="32" rx="5" /><path d="M5 16h38" />
        <g class="hot"><rect class="fill" x="11" y="22" width="12" height="12" rx="2" /><path d="M29 23h8M29 28h8M29 33h5" /></g>
      </svg>
      <h3>Canvas</h3>
      <p>O agente monta uma tela em HTML para o seu pedido, com gráficos, botões e formulários.</p>
      <q>Cria uma tela para eu ver</q>
    </li>
    <li>
      <svg viewBox="0 0 48 48" aria-hidden="true">
        <rect x="5" y="8" width="38" height="32" rx="5" /><path d="M25 8v32M25 24h18" />
        <g class="hot"><path d="m11 19 5 5-5 5" /><circle class="fill" cx="34" cy="16" r="2.6" /><circle class="fill" cx="34" cy="32" r="2.6" /></g>
      </svg>
      <h3>ttb</h3>
      <p>Acompanha e dirige seus agentes de código e terminais no <a href="https://github.com/nathabonfim59/ttb">ttb</a>.</p>
      <q>Quais agentes precisam de mim?</q>
    </li>
    <li>
      <svg viewBox="0 0 48 48" aria-hidden="true">
        <path d="M43 23V13a5 5 0 0 0-5-5H10a5 5 0 0 0-5 5v22a5 5 0 0 0 5 5h12M5 16h38" />
        <path class="hot fill" d="m27 23 5 18 3.6-7.4L43 30z" />
      </svg>
      <h3>Navegador</h3>
      <p>Lê e usa as páginas abertas no seu navegador, pela extensão do bfazai.</p>
      <q>Abre esses artigos em abas novas</q>
    </li>
    <li>
      <svg viewBox="0 0 48 48" aria-hidden="true">
        <path d="M13 8h25a5 5 0 0 1 5 5v19" /><rect x="5" y="15" width="31" height="25" rx="5" />
        <g class="hot"><circle class="fill" cx="14" cy="23" r="2.6" /><path d="m9 36 8-8 5 5 4-4 6 6" /></g>
      </svg>
      <h3>Galeria</h3>
      <p>Mostra os arquivos de uma pasta em tela cheia, para revisar por voz.</p>
      <q>Mostra os arquivos em downloads</q>
    </li>
    <li>
      <svg viewBox="0 0 48 48" aria-hidden="true">
        <path d="M38 22V11a5 5 0 0 0-5-5H13a5 5 0 0 0-5 5v26a5 5 0 0 0 5 5h8M15 15h16M15 22h10" />
        <path class="hot fill" d="m27 42 1.4-6.4L39 25l5 5-10.6 10.6z" />
      </svg>
      <h3>Notas por app</h3>
      <p>Lembra como você gosta das coisas em cada app e segue isso da próxima vez.</p>
      <q>No Slack sempre responde na thread</q>
    </li>
    <li class="more">
      <h3>E muito mais</h3>
      <p><strong>Lembretes</strong> na hora marcada ou quando um agente termina.</p>
      <p><strong>Automações</strong> que repetem pelo nome um fluxo que deu certo.</p>
      <p><strong>O seu</strong>, escrito à mão ou por voz.</p>
      <a :href="withBase('/plugins')">Conhecer os plugins</a>
    </li>
  </ul>
</template>

<style scoped>
/* The lines between cells are the list's own ground showing through. */
.grid { list-style: none; margin: 28px 0 0; padding: 0; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 1px; background: var(--vp-c-divider); border: 1px solid var(--vp-c-divider); border-radius: 14px; overflow: hidden; }
li { display: flex; flex-direction: column; padding: 26px 24px 24px; background: #101216; transition: background .2s; }
li:hover { background: #14171c; }
svg { width: 48px; height: 48px; margin: 0 0 18px -5px; fill: none; stroke: #8b909b; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; }
.hot { stroke: #ff5c6e; transition: transform .25s cubic-bezier(.3, 1.4, .5, 1); transform-origin: center; }
.fill { fill: #e5142b59; }
li:hover .hot { transform: translateY(-1.5px); }
h3 { font-size: 1.15rem; font-weight: 640; }
p { margin-top: 6px; color: var(--vp-c-text-2); }
q { margin-top: auto; padding-top: 16px; color: var(--vp-c-text-1); font-size: .94rem; quotes: '“' '”'; }
.more p { margin-top: 10px; }
.more strong { color: var(--vp-c-text-1); font-weight: 600; }
.more > a { margin-top: auto; padding-top: 16px; }
a { color: var(--vp-c-brand-1); font-weight: 550; text-decoration: underline; text-underline-offset: 4px; }
a:focus-visible { outline: 2px solid #ff8a97; outline-offset: 3px; border-radius: 6px; }
@media (max-width: 860px) { .grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
/* On a phone the picture sits beside the words, to be shorter. */
@media (max-width: 560px) {
  .grid { grid-template-columns: minmax(0, 1fr); }
  li:not(.more) { display: grid; grid-template-columns: 40px minmax(0, 1fr); column-gap: 14px; }
  li { padding: 18px 16px; }
  svg { width: 40px; height: 40px; margin: 0; grid-row: 1 / 4; }
  p { margin-top: 2px; }
  q { padding-top: 8px; }
}
@media (prefers-reduced-motion: reduce) { li, .hot { transition: none; } li:hover .hot { transform: none; } }
</style>
