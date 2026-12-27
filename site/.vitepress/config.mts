import { fileURLToPath } from 'node:url'
import { defineConfig } from 'vitepress'
import { both } from './pages'

const base = '/bfazai/'
const site = 'https://nathabonfim59.github.io/bfazai/'
const repo = 'https://github.com/nathabonfim59/bfazai'

// Portuguese has the addresses without a prefix, which it had before there was English.
const about = {
  pt: { title: 'bfazai: controle o computador por voz', description: 'Controle o computador por voz com Claude Code, Codex ou OpenCode. Grátis e de código aberto, para Windows, macOS e Linux.', image: 'og.png', locale: 'pt_BR' },
  en: { title: 'bfazai: control your computer by voice', description: 'Control your computer by voice with Claude Code, Codex or OpenCode. Free and open source, for Windows, macOS and Linux.', image: 'og-en.png', locale: 'en_US' },
}

// The address without a language opens in the reader's: the one chosen in the menu (theme/index.ts), else the
// browser's, else English. Every other address says its language and stays. Search engines read it as it is.
const choose = `(function () {
  if (/bot|crawl|spider|slurp/i.test(navigator.userAgent)) return
  var l
  try { l = localStorage.getItem('bfazai-language') } catch (e) {}
  if (l !== 'pt' && l !== 'en') l = ((navigator.languages || [navigator.language]).find(function (x) { return /^(pt|en)\\b/i.test(x) }) || 'en').slice(0, 2).toLowerCase()
  if (l === 'en') location.replace('${base}en/' + location.search + location.hash)
})()`

export default defineConfig({
  title: 'bfazai',
  base,
  cleanUrls: true,
  appearance: 'force-dark',
  sitemap: { hostname: site },
  head: [
    ['link', { rel: 'icon', type: 'image/svg+xml', href: `${base}logo.svg` }],
    ['meta', { name: 'theme-color', content: '#0c0d10' }],
    ['meta', { name: 'twitter:card', content: 'summary_large_image' }],
  ],
  transformHead({ pageData }) {
    const a = pageData.relativePath.startsWith('en/') ? about.en : about.pt
    const there = both(pageData.relativePath)
    const at = (path: string) => site + path.slice(1)
    return [
      ...(pageData.relativePath === 'index.md' ? [['script', {}, choose]] as [string, Record<string, string>, string][] : []),
      ['meta', { property: 'og:title', content: a.title }],
      ['meta', { property: 'og:description', content: a.description }],
      ['meta', { property: 'og:image', content: site + a.image }],
      ['meta', { property: 'og:locale', content: a.locale }],
      ...(there ? [
        ['link', { rel: 'alternate', hreflang: 'pt-BR', href: at(there.pt) }],
        ['link', { rel: 'alternate', hreflang: 'en', href: at(there.en) }],
        ['link', { rel: 'alternate', hreflang: 'x-default', href: at(there.pt === '/' ? there.pt : there.en) }],
      ] as [string, Record<string, string>][] : []),
    ]
  },
  vite: {
    // The pictures are the repository's own, in docs/images.
    server: { fs: { allow: ['../..'] } },
    resolve: { alias: [{ find: /^\.\.?\/composables\/langs$/, replacement: fileURLToPath(new URL('./theme/langs.ts', import.meta.url)) }] },
  },
  markdown: { theme: 'github-dark-dimmed' },
  locales: {
    root: {
      label: 'Português',
      lang: 'pt-BR',
      description: about.pt.description,
      themeConfig: {
        nav: [
          { text: 'Instalar', link: '/instalar' },
          { text: 'Usar', link: '/usar' },
          { text: 'Atalhos', link: '/atalhos' },
          { text: 'Plugins', link: '/plugins' },
        ],
        sidebar: [
          { text: 'Começar', items: [{ text: 'Instalar', link: '/instalar' }, { text: 'Usar', link: '/usar' }, { text: 'Atalhos', link: '/atalhos' }, { text: 'Respostas em voz alta', link: '/voz' }] },
          { text: 'Ir além', items: [{ text: 'Plugins', link: '/plugins' }, { text: 'Segurança e privacidade', link: '/seguranca' }] },
          { text: 'Referência (em inglês)', items: [
            { text: 'Guia de plugins', link: `${repo}/blob/main/docs/plugins.md` },
            { text: 'API de plugins', link: `${repo}/blob/main/docs/plugins-api.md` },
            { text: 'O que foi testado em cada sistema', link: `${repo}/blob/main/docs/parity.md` },
          ] },
        ],
        notFound: { title: 'Página não encontrada', quote: 'Este endereço não existe ou mudou.', linkText: 'Ir para o início', linkLabel: 'Ir para o início' },
        outline: { label: 'Nesta página', level: [2, 3] },
        docFooter: { prev: 'Anterior', next: 'Próxima' },
        sidebarMenuLabel: 'Menu',
        returnToTopLabel: 'Voltar ao topo',
        langMenuLabel: 'Mudar de idioma',
        skipToContentLabel: 'Ir para o conteúdo',
      },
    },
    en: {
      label: 'English',
      lang: 'en',
      description: about.en.description,
      themeConfig: {
        nav: [
          { text: 'Install', link: '/en/install' },
          { text: 'Use', link: '/en/use' },
          { text: 'Shortcuts', link: '/en/shortcuts' },
          { text: 'Plugins', link: '/en/plugins' },
        ],
        sidebar: [
          { text: 'Get started', items: [{ text: 'Install', link: '/en/install' }, { text: 'Use', link: '/en/use' }, { text: 'Shortcuts', link: '/en/shortcuts' }, { text: 'Spoken answers', link: '/en/voice' }] },
          { text: 'Go further', items: [{ text: 'Plugins', link: '/en/plugins' }, { text: 'Security and privacy', link: '/en/security' }] },
          { text: 'Reference', items: [
            { text: 'Plugin guide', link: `${repo}/blob/main/docs/plugins.md` },
            { text: 'Plugin API', link: `${repo}/blob/main/docs/plugins-api.md` },
            { text: 'What was tested on each system', link: `${repo}/blob/main/docs/parity.md` },
          ] },
        ],
        notFound: { quote: 'This address doesn\'t exist, or it has moved.', linkText: 'Go to the start', linkLabel: 'Go to the start' },
        outline: { label: 'On this page', level: [2, 3] },
      },
    },
  },
  themeConfig: {
    logo: { src: '/logo.svg', alt: '' },
    socialLinks: [{ icon: 'github', link: repo }],
    search: { provider: 'local', options: { locales: { root: { translations: {
      button: { buttonText: 'Buscar', buttonAriaLabel: 'Buscar' },
      modal: { noResultsText: 'Nada encontrado para', resetButtonTitle: 'Limpar', footer: { selectText: 'abrir', navigateText: 'navegar', closeText: 'fechar' } },
    } } } } },
  },
})
