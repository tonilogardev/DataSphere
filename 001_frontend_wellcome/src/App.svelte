<script lang="ts">
  let username = '';
  let password = '';
  let error = '';
  let loading = false;

  async function handleLogin() {
    error = '';
    loading = true;

    try {
      const response = await fetch('/api/auth/login', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ username, password }),
      });

      const data = await response.json();

      if (!response.ok) {
        throw new Error(data.error || 'Error al iniciar sesión');
      }

      // Guardamos el token (en un entorno real se usaría sessionStorage o stores de Svelte)
      localStorage.setItem('token', data.token);
      
      // Mostrar alerta de éxito por ahora
      alert(`¡Bienvenido ${data.user.username}! Rol: ${data.user.roles.join(', ')}`);
      
    } catch (err: any) {
      error = err.message;
    } finally {
      loading = false;
    }
  }
</script>

<main>
  <div class="login-container">
    <h1>DataSphere</h1>
    
    {#if error}
      <div class="error-message">{error}</div>
    {/if}

    <form on:submit|preventDefault={handleLogin}>
      <div class="input-group">
        <label for="username">Usuario</label>
        <input 
          id="username" 
          type="text" 
          bind:value={username} 
          required 
          autocomplete="username"
          placeholder="ej: user_read"
        />
      </div>

      <div class="input-group">
        <label for="password">Contraseña</label>
        <input 
          id="password" 
          type="password" 
          bind:value={password} 
          required 
          autocomplete="current-password"
          placeholder="••••••"
        />
      </div>

      <button type="submit" disabled={loading}>
        {loading ? 'Iniciando sesión...' : 'Entrar'}
      </button>
    </form>
  </div>
</main>
