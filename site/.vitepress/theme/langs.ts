import { computed } from 'vue'
import { useData } from 'vitepress'
import { both } from '../pages'

/** In place of VitePress' own, whose language menu needs a page to have the same address in every language. */
export function useLangs({ correspondingLink = false } = {}) {
  const { site, localeIndex, page } = useData()
  const home = (key: string) => key === 'root' ? '/' : `/${key}/`
  const currentLang = computed(() => ({ label: site.value.locales[localeIndex.value]?.label, link: home(localeIndex.value) }))
  const localeLinks = computed(() => {
    const there = correspondingLink ? both(page.value.relativePath) : undefined
    return Object.entries(site.value.locales).filter(([key]) => key !== localeIndex.value)
      .map(([key, l]) => ({ text: l.label, link: there ? there[key === 'root' ? 'pt' : 'en'] : home(key) }))
  })
  return { localeLinks, currentLang }
}
