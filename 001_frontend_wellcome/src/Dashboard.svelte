<script lang="ts">
  export let userRoles: string[] = [];
  export let username: string = '';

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
      <span>{username} ({userRoles.join(', ')})</span>
      <button class="logout-btn" on:click={handleLogout}>Salir</button>
    </div>
  </header>

  <main class="dashboard-content">
    <h1>Panel de Control</h1>
    <p>Bienvenido al sistema. Aquí gestionaremos los activos y riesgos.</p>

    <!-- Placeholder para el futuro mapa o tabla -->
    <div class="placeholder-box">
      <em>Espacio reservado para el mapa de Sentinel-2 / Visor de Activos</em>
    </div>
  </main>
</div>

<style>
  .dashboard-container {
    display: flex;
    flex-direction: column;
    min-height: 100vh;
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
  }

  .logo {
    font-size: 1.5rem;
    font-weight: bold;
    color: var(--accent);
  }

  .user-info {
    display: flex;
    align-items: center;
    gap: 1rem;
    font-size: 0.9rem;
    font-weight: 500;
  }

  .logout-btn {
    padding: 0.4rem 0.8rem;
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
    padding: 2rem;
    flex: 1;
  }

  .placeholder-box {
    margin-top: 2rem;
    padding: 4rem;
    background: white;
    border: 2px dashed var(--border);
    border-radius: 8px;
    text-align: center;
    color: #718096;
  }
</style>
