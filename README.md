# DataSphere

Plataforma full-stack para la gestión de activos físicos y el cálculo de su exposición a peligros naturales.

## Index

1. [Requisitos](#1-requisitos)
2. [Estructura del Proyecto](#2-estructura-del-proyecto)
3. [Inicialización](#3-inicializacion)
4. [Next steps](#4-next-steps)

---

## 1 Requisitos

- Instala Docker y Docker Compose.
- Instala Node.js (con tipado estricto en TypeScript).

[←Index](#index)

## 2 Estructura del Proyecto

- Revisa el esquema SQL en [db/init.sql](./db/init.sql).
- Modifica los contenedores en [docker-compose.yml](./docker-compose.yml).
- Desarrolla la API REST en [backend/](./backend/).
- Desarrolla la SPA en [001_frontend_wellcome/](./001_frontend_wellcome/).
- Lee las reglas de programación en [.project_rules/01_global_rules.md](./.project_rules/01_global_rules.md).

[←Index](#index)

## 3 Inicialización

- Levanta la base de datos PostgreSQL 16:
  ```bash
  docker compose up -d db
  ```
- Consulta el estado usando el skill de BD: [.skills/db_query.md](./.skills/db_query.md).
- Usa el flujo de trabajo de control de versiones definido en [.skills/git_workflow.md](./.skills/git_workflow.md).

[←Index](#index)

## 4 Next steps

- Iniciar el desarrollo del servidor en [backend/](./backend/).
- Iniciar el desarrollo del cliente en [001_frontend_wellcome/](./001_frontend_wellcome/).
- Configurar orquestación en [000_documentation/000_docker_compose.md](./000_documentation/000_docker_compose.md).

