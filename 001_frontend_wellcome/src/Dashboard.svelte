<script lang="ts">
  import { onMount } from 'svelte';
  import MapComponent from './lib/Map.svelte';

  export let userRoles: string[] = [];
  export let username: string = '';

  let assets: any[] = [];
  let totalExposure: number = 0;
  let loading = true;
  let error = '';

  onMount(async () => {
    await fetchAssets();
  });

  async function fetchAssets() {
    const token = localStorage.getItem('token');
    if (!token) return;

    try {
      // 1. Fetch de la lista de activos
      const res = await fetch('/api/assets', {
        headers: { 'Authorization': `Bearer ${token}` }
      });
      if (!res.ok) throw new Error('Error al cargar activos (401)');
      assets = await res.json();

      // 2. Fetch de la agregación de exposición
      const resTotal = await fetch('/api/assets/total-exposure', {
        headers: { 'Authorization': `Bearer ${token}` }
      });
      if (resTotal.ok) {
        const dataTotal = await resTotal.json();
        totalExposure = dataTotal.totalExposure;
      }
    } catch (e: any) {
      error = e.message;
    } finally {
      loading = false;
    }
  }

  function handleLogout() {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    window.location.hash = '#login';
  }
</script>

<div class="dashboard-container">
  <header>
    <div class="logo">DataSphere</div>
    <div class="user-info">
      <span class="user-badge">{username} <small>({userRoles.join(', ')})</small></span>
      <button class="logout-btn" on:click={handleLogout}>Salir</button>
    </div>
  </header>

  <main class="dashboard-content">
    
    <!-- WIDGET IZQUIERDO -->
    <aside class="assets-widget">
      <div class="widget-header">
        <h2>Cartera de Activos</h2>
        <div class="exposure-badge">
          <span>Exposición Total</span>
          <strong>{totalExposure.toLocaleString()} €</strong>
        </div>
      </div>

      <div class="assets-list">
        {#if loading}
          <div class="loading-state">Cargando datos seguros...</div>
        {:else if error}
          <div class="error-state">{error}</div>
        {:else if assets.length === 0}
          <div class="empty-state">No hay activos registrados.</div>
        {:else}
          {#each assets as asset}
            <div class="asset-card">
              <div class="asset-category">{asset.Category?.name}</div>
              <div class="asset-value">Base: {asset.base_value.toLocaleString()} €</div>
              
              {#if asset.AssetHazardExposure?.length > 0}
                <div class="asset-hazards">
                  {#each asset.AssetHazardExposure as exp}
                    <span class="hazard-tag">⚠️ {exp.Hazard.name} ({exp.exposure_value.toLocaleString()}€)</span>
                  {/each}
                </div>
              {/if}
              
              {#if asset.AssetConditions?.length > 0}
                <div class="asset-conditions">
                  {#each asset.AssetConditions as cond}
                    <span class="condition-tag">{cond.Condition.name}</span>
                  {/each}
                </div>
              {/if}
            </div>
          {/each}
        {/if}
      </div>
    </aside>

    <!-- MAPA DERECHO -->
    <section class="map-section">
      {#if !loading && !error}
        <MapComponent {assets} />
      {/if}
    </section>

  </main>
</div>

<style>
  .dashboard-container {
    display: flex;
    flex-direction: column;
    height: 100vh; /* Fijo para que el mapa ocupe 100% y no haga scroll la página */
    width: 100%;
    background-color: var(--bg-color);
  }

  header {
    background-color: var(--card-bg);
    padding: 1rem 2rem;
    display: flex;
    justify-content: space-between;
    align-items: center;
    box-shadow: 0 1px 3px rgba(0,0,0,0.1);
    z-index: 10;
  }

  .logo {
    font-size: 1.5rem;
    font-weight: bold;
    color: var(--accent);
  }

  .user-info {
    display: flex;
    align-items: center;
    gap: 1.5rem;
  }

  .user-badge {
    font-size: 0.95rem;
    font-weight: 600;
  }
  .user-badge small {
    font-weight: normal;
    color: #718096;
  }

  .logout-btn {
    padding: 0.4rem 1rem;
    background-color: transparent;
    color: var(--accent);
    border: 1px solid var(--accent);
    width: auto;
  }

  .logout-btn:hover {
    background-color: var(--accent);
    color: white;
  }

  .dashboard-content {
    display: flex;
    flex: 1;
    overflow: hidden; /* Evita que el contenedor crezca más del 100vh */
  }

  /* WIDGET LATERAL */
  .assets-widget {
    width: 380px;
    background-color: var(--card-bg);
    border-right: 1px solid var(--border);
    display: flex;
    flex-direction: column;
    box-shadow: 2px 0 5px rgba(0,0,0,0.02);
    z-index: 5;
  }

  .widget-header {
    padding: 1.5rem;
    border-bottom: 1px solid var(--border);
  }

  .widget-header h2 {
    margin: 0 0 1rem 0;
    font-size: 1.25rem;
    color: #1a202c;
  }

  .exposure-badge {
    background: linear-gradient(135deg, #e53e3e 0%, #c53030 100%);
    color: white;
    padding: 1rem;
    border-radius: 8px;
    display: flex;
    flex-direction: column;
  }
  .exposure-badge span {
    font-size: 0.8rem;
    text-transform: uppercase;
    letter-spacing: 0.5px;
    opacity: 0.9;
  }
  .exposure-badge strong {
    font-size: 1.5rem;
    margin-top: 0.25rem;
  }

  .assets-list {
    flex: 1;
    overflow-y: auto;
    padding: 1.5rem;
    display: flex;
    flex-direction: column;
    gap: 1rem;
  }

  .asset-card {
    background: #f7fafc;
    border: 1px solid var(--border);
    border-radius: 8px;
    padding: 1rem;
    transition: transform 0.2s, box-shadow 0.2s;
  }
  .asset-card:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 6px rgba(0,0,0,0.05);
  }

  .asset-category {
    font-weight: 600;
    font-size: 1.1rem;
    color: #2d3748;
    margin-bottom: 0.25rem;
  }

  .asset-value {
    font-size: 0.9rem;
    color: #4a5568;
    margin-bottom: 0.75rem;
  }

  .asset-hazards {
    display: flex;
    flex-direction: column;
    gap: 0.25rem;
    margin-bottom: 0.5rem;
  }

  .hazard-tag {
    font-size: 0.75rem;
    background: #fed7d7;
    color: #c53030;
    padding: 0.2rem 0.5rem;
    border-radius: 4px;
    display: inline-block;
  }

  .asset-conditions {
    display: flex;
    flex-wrap: wrap;
    gap: 0.25rem;
  }

  .condition-tag {
    font-size: 0.75rem;
    background: #e2e8f0;
    color: #4a5568;
    padding: 0.2rem 0.5rem;
    border-radius: 4px;
  }

  .loading-state, .error-state, .empty-state {
    text-align: center;
    padding: 2rem 0;
    color: #718096;
    font-size: 0.95rem;
  }
  .error-state { color: #e53e3e; }

  /* MAPA */
  .map-section {
    flex: 1;
    background-color: #e2e8f0; /* fallback color */
    position: relative;
    padding: 1rem;
  }
</style>
