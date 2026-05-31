---
name: api-test
description: Probar endpoints autenticados de la API manejando el ciclo de vida del JWT.
---

# api-test

## Contexto
Los endpoints privados de la API de DataSphere (como `GET /api/assets/total-exposure`) requieren un JWT válido en las cabeceras. Este skill documenta cómo obtener y usar el token usando `curl`.

## Instrucciones
1. **Obtener el token:**
   Ejecuta una petición POST al endpoint de login para obtener el JWT.
   ```bash
   TOKEN=$(curl -s -X POST http://localhost:3000/api/auth/login \
     -H "Content-Type: application/json" \
     -d '{"email":"analyst@datasphere.com", "password":"password123"}' | jq -r '.token')
   ```

2. **Realizar petición autenticada:**
   Usa la variable `$TOKEN` en el header de Autorización.
   ```bash
   curl -X GET http://localhost:3000/api/assets/total-exposure \
     -H "Authorization: Bearer $TOKEN"
   ```
