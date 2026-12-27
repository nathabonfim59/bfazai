import DefaultTheme from 'vitepress/theme-without-fonts'
import '@fontsource-variable/inter'
import './style.css'
import Landing from './Landing.vue'

export default {
  extends: DefaultTheme,
  enhanceApp({ app }) { app.component('Landing', Landing) },
}
