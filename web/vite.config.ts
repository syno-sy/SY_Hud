import { svelte } from '@sveltejs/vite-plugin-svelte'
import { defineConfig } from 'vite'

export default defineConfig({
  plugins: [svelte()],
  base: './', // FiveM loads the page from nui://, so asset paths must be relative
  build: { target: 'chrome103' }, // FiveM's built-in browser is older than desktop Chrome
})
