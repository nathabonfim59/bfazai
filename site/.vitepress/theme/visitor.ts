/** The reader's desktop system by its id in the install page, "" on a phone or when it isn't known. */
export function system(): string {
  const ua = navigator.userAgent
  if (/Android|iPhone|iPad/.test(ua)) return ''
  return /Windows/.test(ua) ? 'windows' : /Mac OS X/.test(ua) ? 'macos' : /Linux/.test(ua) ? 'linux' : ''
}

/** Milliseconds it takes to say a word. */
export function saying(word: string): number { return 110 + 26 * word.length }

export function still(): boolean { return matchMedia('(prefers-reduced-motion: reduce)').matches }
