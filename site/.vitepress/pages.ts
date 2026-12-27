/** Each page's address in Portuguese and in English. */
export const pages: [string, string][] = [
  ['', ''],
  ['instalar', 'install'],
  ['usar', 'use'],
  ['atalhos', 'shortcuts'],
  ['voz', 'voice'],
  ['plugins', 'plugins'],
  ['seguranca', 'security'],
]

/** The addresses of a page in both languages, from the path of its file; none when it has only one. */
export function both(file: string): { pt: string, en: string } | undefined {
  const english = file.startsWith('en/')
  const name = file.replace(/^en\//, '').replace(/(^index)?\.md$/, '')
  const found = pages.find(([pt, en]) => (english ? en : pt) === name)
  return found && { pt: `/${found[0]}`, en: `/en/${found[1]}` }
}
