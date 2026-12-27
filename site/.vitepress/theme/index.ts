import DefaultTheme from 'vitepress/theme-without-fonts'
import '@fontsource-variable/inter'
import './style.css'
import Landing from './Landing.vue'

export default {
  extends: DefaultTheme,
  enhanceApp({ app, router }) {
    app.component('Landing', Landing)
    if (import.meta.env.SSR) return
    // Only the language menu leads to the other language, so such a link is the reader's choice, for config.mts.
    const keep = (e: Event) => {
      const a = (e.target as Element).closest?.('a')
      if (!a || a.origin !== location.origin) return
      const to = /\/en(\/|$)/.test(a.pathname) ? 'en' : 'pt'
      if (to === (/\/en(\/|$)/.test(router.route.path) ? 'en' : 'pt')) return
      try { localStorage.setItem('bfazai-language', to) } catch {}
    }
    addEventListener('click', keep, true)
    addEventListener('auxclick', keep, true)
  },
}
