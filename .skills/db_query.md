---
name: db-query
description: Ejecutar consultas SQL directamente en el contenedor PostgreSQL en desarrollo. Útil para verificar el estado de la BD.
---

# db-query

## Contexto
Durante el desarrollo, a menudo es necesario verificar el estado de la base de datos de DataSphere (PostgreSQL) para asegurar que las mutaciones (Unit of Work, migraciones) han tenido efecto.

## Instrucciones
Para ejecutar una consulta SQL rápida en el contenedor `db` usando Docker Compose, utiliza el siguiente comando adaptándolo a tu consulta:

```bash
docker compose exec -T db psql -U postgres -d datasphere -c "TU_CONSULTA_AQUI;"
```

**Ejemplo:**
```bash
docker compose exec -T db psql -U postgres -d datasphere -c "SELECT * FROM Users;"
```

Si necesitas entrar a la terminal interactiva de postgres:
```bash
docker compose exec db psql -U postgres -d datasphere
```
