<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { withBase } from 'vitepress'

defineProps<{ repo: string }>()

const systems = [
  { id: 'linux', name: 'Linux', what: '.deb, .rpm, pacote do Arch ou .tar.zst. Precisa de niri, sway ou outro compositor compatível; GNOME e KDE não servem.' },
  { id: 'macos', name: 'macOS', what: 'macOS 15 ou mais novo, Apple silicon ou Intel.' },
  { id: 'windows', name: 'Windows', what: 'Um zip, sem instalador. x64 ou ARM.' },
]
/** The reader's own system, whose button stands out. */
const mine = ref('')
onMounted(() => {
  const ua = navigator.userAgent
  if (/Android|iPhone|iPad/.test(ua)) return
  mine.value = /Windows/.test(ua) ? 'windows' : /Mac OS X/.test(ua) ? 'macos' : /Linux/.test(ua) ? 'linux' : ''
})
</script>

<template>
  <section class="install">
    <h2>Instale e faça o primeiro pedido</h2>
    <p class="need">Você precisa de um agente logado, do <a href="https://github.com/anomalyco/hex/releases/latest">Hex</a> para falar e do bfazai. No fim, <code>bfazai doctor</code> diz se falta alguma coisa.</p>
    <ul>
      <li v-for="s in systems" :key="s.id">
        <h3>{{ s.name }}</h3>
        <p>{{ s.what }}</p>
        <a class="btn" :class="{ main: mine === s.id }" :href="withBase(`/instalar#${s.id}`)">Instalar no {{ s.name }}</a>
      </li>
    </ul>
    <div class="code">
      <p><strong>Prefere olhar por dentro antes?</strong> O código é aberto, com licença MIT.</p>
      <a class="btn" :href="repo">
        <svg viewBox="0 0 16 16" width="18" height="18" fill="currentColor" aria-hidden="true"><path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82a7.6 7.6 0 0 1 4 0c1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.01 8.01 0 0 0 16 8c0-4.42-3.58-8-8-8" /></svg>
        Ver no GitHub
      </a>
    </div>
  </section>
</template>

<style scoped>
h2 { font-size: clamp(1.9rem, 4vw, 2.9rem); line-height: 1.1; letter-spacing: -.03em; font-weight: 700; text-wrap: balance; }
h3 { font-size: 1.3rem; font-weight: 660; }
.need { margin-top: 14px; max-width: 62ch; color: var(--vp-c-text-2); font-size: 1.05rem; }
.need a { color: var(--vp-c-brand-1); font-weight: 550; text-decoration: underline; text-underline-offset: 4px; }
code { white-space: nowrap; padding: 2px 6px; border-radius: 5px; background: #1b1d22; color: var(--vp-c-text-1); font: .9em var(--vp-font-family-mono); }
ul { list-style: none; margin: 32px 0 0; padding: 0; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 16px; }
li { display: flex; flex-direction: column; align-items: flex-start; padding: 24px; border: 1px solid var(--vp-c-divider); border-radius: 14px; background: #101216; }
li p { margin: 6px 0 22px; color: var(--vp-c-text-2); }
.btn { display: inline-flex; align-items: center; gap: 9px; margin-top: auto; padding: 11px 20px; border-radius: 10px; font-weight: 620; background: #23262d; color: #fff; transition: background .15s; }
.btn:hover { background: #2f333c; }
.btn.main { background: #d8122a; }
.btn.main:hover { background: #b90e22; }
a:focus-visible { outline: 2px solid #ff8a97; outline-offset: 3px; }
.code { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 16px 32px; margin-top: 32px; }
.code p { color: var(--vp-c-text-2); }
.code strong { color: var(--vp-c-text-1); font-weight: 600; }
@media (max-width: 860px) {
  ul { grid-template-columns: minmax(0, 1fr); gap: 12px; }
  li { padding: 20px; }
  li p { margin-bottom: 16px; }
}
</style>
