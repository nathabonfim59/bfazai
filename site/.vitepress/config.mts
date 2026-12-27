import { defineConfig } from 'vitepress'

const base = '/bfazai/'
const site = 'https://nathabonfim59.github.io/bfazai/'
const repo = 'https://github.com/nathabonfim59/bfazai'
const description = 'Controle o computador por voz com Claude Code, Codex ou OpenCode. Grátis e de código aberto, para Windows, macOS e Linux.'

export default defineConfig({
  title: 'bfazai',
  description,
  lang: 'pt-BR',
  base,
  cleanUrls: true,
  appearance: 'force-dark',
  sitemap: { hostname: site },
  head: [
    ['link', { rel: 'icon', type: 'image/svg+xml', href: `${base}logo.svg` }],
    ['meta', { name: 'theme-color', content: '#0c0d10' }],
    ['meta', { property: 'og:title', content: 'bfazai: controle o computador por voz' }],
    ['meta', { property: 'og:description', content: description }],
    ['meta', { property: 'og:image', content: `${site}og.png` }],
    ['meta', { name: 'twitter:card', content: 'summary_large_image' }],
  ],
  // The pictures are the repository's own, in docs/images.
  vite: { server: { fs: { allow: ['../..'] } } },
  markdown: { theme: 'github-dark-dimmed' },
  themeConfig: {
    logo: { src: '/logo.svg', alt: '' },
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
    socialLinks: [{ icon: 'github', link: repo }],
    notFound: { title: 'Página não encontrada', quote: 'Este endereço não existe ou mudou.', linkText: 'Ir para o início', linkLabel: 'Ir para o início' },
    outline: { label: 'Nesta página', level: [2, 3] },
    docFooter: { prev: 'Anterior', next: 'Próxima' },
    sidebarMenuLabel: 'Menu',
    returnToTopLabel: 'Voltar ao topo',
    skipToContentLabel: 'Ir para o conteúdo',
    search: { provider: 'local', options: { translations: {
      button: { buttonText: 'Buscar', buttonAriaLabel: 'Buscar' },
      modal: { noResultsText: 'Nada encontrado para', resetButtonTitle: 'Limpar', footer: { selectText: 'abrir', navigateText: 'navegar', closeText: 'fechar' } },
    } } },
  },
})
