<script lang="ts">
  let email = '';
  let password = '';

  const handleLogin = () => {
    // Placeholder login action
    console.log(`Intentando acceso con ${email}`);
  };
</script>

<main class="container">
  <h1>DataSphere</h1>
  <p>Gestión de Activos y Riesgos</p>
  
  <form on:submit|preventDefault={handleLogin}>
    <input type="email" bind:value={email} placeholder="Correo electrónico" required />
    <input type="password" bind:value={password} placeholder="Contraseña" required />
    <button type="submit">Ingresar</button>
  </form>
</main>
