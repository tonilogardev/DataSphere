# Orquestación con Docker Compose

## Index

1. [Configuración de Base de Datos](#1-configuracion-de-base-de-datos)
2. [Configuración de Backend](#2-configuracion-de-backend)
3. [Configuración de Frontend](#3-configuracion-de-frontend)
4. [Next steps](#4-next-steps)

---

## 1 Configuración de Base de Datos

- Edita [docker-compose.yml](../docker-compose.yml).
- Mantén el servicio `db` basado en `postgres:16-alpine`.
- Revisa el script de inicialización montado desde [db/init.sql](../db/init.sql).

[←Index](#index)

## 2 Configuración de Backend

- Prepara el servicio de Node.js mapeando la carpeta [backend/](../backend/).
- Configura las variables de entorno para conectar con la base de datos `db`.

[←Index](#index)

## 3 Configuración de Frontend

- Prepara el servicio de Svelte mapeando la carpeta [001_frontend_wellcome/](../001_frontend_wellcome/).
- Configura el puerto expuesto para el servidor Vite.

[←Index](#index)

## 4 Next steps

- Revisa las reglas globales en [.project_rules/01_global_rules.md](../.project_rules/01_global_rules.md).
