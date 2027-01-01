<script module lang="ts">
  // Iconify icons, stored offline: Material Design Icons (Apache 2.0), Fluent UI System Icons (MIT) and,
  // as { body } with their own colours, Fluent Emoji Flat (MIT). To add one, copy its path
  // from https://api.iconify.design/mdi.json?icons=<name> into icons.json.
  import icons from './icons.json'
  export type IconName = keyof typeof icons
</script>

<script lang="ts">
  let { name, size = 24, color = 'currentColor' }: { name: IconName; size?: number; color?: string } = $props()
  const icon = $derived(icons[name])
</script>

{#if typeof icon === 'string'}
  <svg aria-hidden="true" width={size} height={size} viewBox="0 0 24 24"><path fill={color} d={icon} /></svg>
{:else}
  <svg aria-hidden="true" width={size} height={size} viewBox="0 0 32 32">{@html icon.body}</svg>
{/if}
