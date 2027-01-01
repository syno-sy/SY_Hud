<script lang="ts">
  import map from '../lib/map-placeholder.webp'
  import { settings } from '../lib/settings.svelte'

  let { circular = false }: { circular?: boolean } = $props()
  const radius = $derived(circular ? '50%' : !settings.rounded ? '0' : settings.attach ? '12px 12px 0 0' : '12px')
</script>

<div style="border-radius:{radius}"><img src={map} alt="" /></div>

<style>
  div {
    position: absolute;
    inset: 0;
    overflow: hidden;
  }
  img {
    width: 100%;
    height: 100%;
    display: block;
    object-fit: cover;
  }
</style>
