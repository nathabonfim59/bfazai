<script setup lang="ts">
import { withBase } from 'vitepress'
import AskRow from './AskRow.vue'
import Capsule from './Capsule.vue'
import Hero from './Hero.vue'
import Install from './Install.vue'
import PluginGrid from './PluginGrid.vue'
import SayRow from './SayRow.vue'
import StopRow from './StopRow.vue'
import { useWords } from './words'

const repo = 'https://github.com/nathabonfim59/bfazai'
const w = useWords()
</script>

<template>
  <div class="ld">
    <Hero :repo="repo" />

    <section>
      <h2>{{ w.agents.title }}</h2>
      <p class="intro">{{ w.agents.intro }}</p>
      <dl class="agents">
        <div><dt>Claude Code</dt><dd>{{ w.agents.claude }}</dd></div>
        <div><dt>Codex</dt><dd>{{ w.agents.codex }}</dd></div>
        <div><dt>OpenCode</dt><dd>{{ w.agents.opencode }}</dd></div>
        <div><dt>{{ w.agents.localName }}</dt><dd>{{ w.agents.local }} <a :href="withBase(w.to.local)">{{ w.agents.how }}</a></dd></div>
      </dl>
    </section>

    <section>
      <h2>{{ w.turn.title }}</h2>
      <ol class="turn">
        <SayRow />
        <li><div><h3>{{ w.turn.act }}</h3><p>{{ w.turn.actWhat }}</p></div><Capsule step="Opening Pull requests" /></li>
        <AskRow />
        <li><div><h3>{{ w.turn.answers }}</h3><p>{{ w.turn.answersWhat }}</p></div><img :src="w.turn.done" width="420" :height="w.turn.doneTall" loading="lazy" :alt="w.turn.doneAlt"></li>
        <StopRow />
      </ol>
    </section>

    <section>
      <h2>{{ w.plugins.title }}</h2>
      <p class="intro">{{ w.plugins.intro }}</p>
      <PluginGrid />
      <div class="own">
        <div>
          <h3>{{ w.plugins.own }}</h3>
          <p>{{ w.plugins.ownWhat }}</p>
          <p><a :href="`${repo}/blob/main/docs/plugins.md`">{{ w.plugins.guide }}</a></p>
        </div>
        <div class="code vp-doc"><slot /></div>
      </div>
    </section>

    <section class="private">
      <div>
        <h2>{{ w.data.title }}</h2>
        <p class="intro">{{ w.data.intro }}</p>
      </div>
      <dl class="data">
        <div v-for="[what, where] in w.data.rows" :key="what"><dt>{{ what }}</dt><dd>{{ where }}</dd></div>
      </dl>
    </section>

    <Install :repo="repo" />

    <footer>
      <a :href="repo">GitHub</a><a :href="`${repo}/releases`">{{ w.footer.releases }}</a><a :href="`${repo}/blob/main/LICENSE`">{{ w.footer.license }}</a>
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
section p a, .turn :deep(p a), .agents a { color: var(--vp-c-brand-1); font-weight: 550; text-underline-offset: 4px; text-decoration: underline; }
.intro { margin-top: 14px; text-wrap: pretty; color: var(--vp-c-text-2); font-size: 1.05rem; }
dl { margin: 0; }
dt { font-weight: 640; }
dd { margin: 0; color: var(--vp-c-text-2); }
.agents { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 28px; margin-top: 30px; }
.agents > div { padding-top: 16px; border-top: 1px solid #3a3e48; }
.agents a { white-space: nowrap; }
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
