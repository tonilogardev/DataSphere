<script lang="ts">
  import { onMount, onDestroy } from 'svelte';
  import maplibregl from 'maplibre-gl';

  export let assets: any[] = [];
  
  let mapContainer: HTMLDivElement;
  let map: maplibregl.Map;
  let markers: maplibregl.Marker[] = [];

  onMount(() => {
    // Inicializar el mapa con CartoDB Positron (ligero y elegante)
    map = new maplibregl.Map({
      container: mapContainer,
      style: 'https://basemaps.cartocdn.com/gl/positron-gl-style/style.json', // Estilo claro Menos es Mas
      center: [-3.7038, 40.4168], // Centro en Madrid por defecto
      zoom: 5
    });

    map.on('load', () => {
      renderMarkers();
    });
  });

  // Reaccionar cuando cambian los assets
  $: if (map && assets.length > 0) {
    renderMarkers();
  }

  function renderMarkers() {
    // Limpiar marcadores viejos
    markers.forEach(m => m.remove());
    markers = [];

    // Dibujar nuevos marcadores
    assets.forEach(asset => {
      // Formatear el popup
      let popupHtml = `
        <div style="font-family: inherit;">
          <h3 style="margin: 0 0 5px; color: #1a202c;">${asset.name}</h3>
          <p style="margin: 0; color: #4a5568; font-size: 0.85rem; font-weight: 600;">${asset.Category?.name || 'Activo'}</p>
          <p style="margin: 2px 0 0; color: #4a5568;">Valor Base: ${asset.base_value.toLocaleString()}€</p>
        </div>
      `;

      if (asset.AssetHazardExposure && asset.AssetHazardExposure.length > 0) {
        popupHtml += `<div style="margin-top: 8px; border-top: 1px solid #e2e8f0; padding-top: 8px;">`;
        popupHtml += `<strong style="font-size: 0.8rem; color: #e53e3e;">Riesgos:</strong><ul style="margin: 4px 0; padding-left: 15px; font-size: 0.8rem;">`;
        asset.AssetHazardExposure.forEach((exp: any) => {
          popupHtml += `<li>${exp.Hazard.name}: ${exp.exposure_value.toLocaleString()}€</li>`;
        });
        popupHtml += `</ul></div>`;
      }

      const popup = new maplibregl.Popup({ offset: 25 }).setHTML(popupHtml);

      const marker = new maplibregl.Marker({ color: '#4a90e2' })
        .setLngLat([asset.longitude, asset.latitude])
        .setPopup(popup)
        .addTo(map);
      
      markers.push(marker);
    });

    // Ajustar vista para encuadrar todos los marcadores si hay varios
    if (assets.length > 1 && map) {
      const bounds = new maplibregl.LngLatBounds();
      assets.forEach(a => bounds.extend([a.longitude, a.latitude]));
      map.fitBounds(bounds, { padding: 50 });
    }
  }

  onDestroy(() => {
    if (map) {
      map.remove();
    }
  });
</script>

<div bind:this={mapContainer} class="map-container"></div>

<style>
  .map-container {
    width: 100%;
    height: 100%;
    border-radius: 12px;
    overflow: hidden;
    box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
  }
</style>
