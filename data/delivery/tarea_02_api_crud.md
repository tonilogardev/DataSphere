# TAREA 2 — Construcción de la API CRUD de activos

**Enunciado:**
Construir una API REST mínima que permita gestionar activos del sistema (CRUD) y responder una consulta agregada de exposición. El diseño debe reflejar el uso profesional de una capa de acceso a datos mediante Repository Pattern + Unit of Work, y debe incluir 1–2 tests unitarios sencillos.

---

## 1. Código de los endpoints (AssetController)
Se ha implementado un controlador (`AssetController.ts`) que expone los endpoints requeridos para el CRUD básico y la consulta agregada, delegando toda la lógica de persistencia al `UnitOfWork`.

![Asset Controller 1](./img/AssetController_001.png)
![Asset Controller 2](./img/AssetController_002.png)
![Asset Controller 3](./img/AssetController_003.png)

## 2. Patrón de Repositorio y Unit of Work
Para abstraer el acceso a datos y asegurar consistencia transaccional, se ha implementado el **Repository Pattern** junto con el **Unit of Work**. 

- **Repository Pattern:** Centraliza las consultas a la base de datos (mediante Prisma ORM), aislando la capa de presentación de la capa de datos.
- **Unit of Work:** Actúa como coordinador, permitiendo agrupar múltiples operaciones transaccionales y asegurar que se completen atómicamente antes de hacer `commit()`.

![Unit of Work](./img/UnitOfWorks_001.png)
![Asset Repository](./img/AssetRepository_001.png)

## 3. Pruebas Unitarias (Jest)
Se han desarrollado pruebas unitarias automatizadas (utilizando el entorno Jest con mocks) para validar de manera aislada la lógica del repositorio:
1. Prueba de que la consulta de agregación matemática (`getTotalExposure`) calcula correctamente la exposición acumulada usando el agregador de Prisma.
2. Prueba de la búsqueda estructurada de activos por ID único (`findById`).

![Test Automatizados](./img/test_001.png)

## 4. Pruebas de funcionamiento en Vivo (Postman)

**"Este CRUD permite gestionar activos y calcular métricas básicas de exposición en DataSphere."** 

Se demuestra su correcto funcionamiento en un entorno vivo mediante la creación de un nuevo activo (POST) y la consulta analítica de la métrica agregada (GET):

### A. Operación CRUD: Creación de un activo (POST)
Petición a `/api/assets` devolviendo una respuesta HTTP `201 Created` tras insertar correctamente un activo (ficticio) superando las validaciones del backend.

![Postman POST](./img/postman_001.png)

### B. Consulta Agregada: Exposición Total (GET)
El endpoint `/api/assets/total-exposure` devuelve correctamente la suma de todos los valores de riesgo, delegando la agregación matemática directamente a nivel de base de datos para máxima eficiencia.

![Postman GET](./img/postman_002.png)
