# TAREA 1 — Modelado SQL

**Enunciado:**
Diseña e implementa un modelo relacional en una base de datos local que permita a DataSphere calcular la exposición al riesgo de sus activos frente a distintos peligros naturales. El modelo debe incluir al menos 4–5 tablas (como las que Viktor ha descrito: activos, categorías, peligros y la relación entre activos y peligros, más condiciones si lo consideras necesario), de forma que sea posible responder preguntas como:
• “¿Cuál es el valor total expuesto ante un tipo de peligro concreto?”
• “¿Qué activos están más expuestos a tornados en una región determinada?”

---

## 1. Captura del modelo (tablas y relaciones)

![Diagrama ERD DataSphere](./img/db_007.png)

## 2. Captura de `init.sql`
Código SQL para estructurar la base de datos e insertar los datos iniciales:

![Script SQL Parte 1](./img/db_008.png)
![Script SQL Parte 2](./img/db_009.png)
![Script SQL Parte 3](./img/db_010.png)

## 3. Registros en las tablas
Registros de 10 activos reales de España con valores económicos y vulnerabilidades específicas:

![Registros Tabla Assets](./img/db_001.png)
![Registros Tabla AssetHazardExposure](./img/db_002.png)
![Registros Otras Tablas](./img/db_003.png)
![Registros Otras Tablas](./img/db_004.png)
![Registros Otras Tablas](./img/db_005.png)
![Registros Otras Tablas](./img/db_006.png)

---

## 4. Justificación Técnica de las Decisiones de Modelado

### A. Tipos de Datos: `Decimal` vs `Float`

- **`DOUBLE PRECISION` (`Float`) para Coordenadas:** Las columnas `latitude` y `longitude` utilizan precisión de coma flotante porque es el estándar en GIS para posicionamiento espacial.
- **`DECIMAL(15,2)` para Valores Económicos:** Para las columnas `base_value` y `exposure_value` (el dinero en riesgo), **nunca** se debe usar Float. Los procesadores aproximan los Floats, lo que puede causar errores en cálculos financieros. Se ha usado un numérico exacto de 15 dígitos y 2 decimales para asegurar una contabilidad estricta sin pérdidas de céntimos en agregaciones.

### B. Tablas de Relación (Muchos a Muchos)
Se ha implementado la tabla puente **`AssetHazardExposure`** porque un activo puede estar expuesto a múltiples peligros a la vez, y un mismo peligro puede afectar a muchos activos. Además, esta tabla incluye el campo **`exposure_value`**, permitiendo que un edificio de 100M€ tenga un riesgo de 20M€ por inundación y 50M€ por terremoto (la exposición cambia según el riesgo).

### C. Claves e Índices (`Constraints`)
1. **Restricción Única (`UNIQUE`)**: En la tabla `AssetHazardExposure` hemos añadido una restricción explícita `UNIQUE(asset_id, hazard_id)`. Esto garantiza a nivel estructural que sea informáticamente imposible asignar dos veces el mismo peligro natural al mismo activo, evitando que la suma de métricas se duplique por un error de inserción.
2. **Claves Foráneas (Foreign Keys) con Cascadas**: Se ha aplicado `ON DELETE CASCADE` en las relaciones. Si en el futuro un administrador decide borrar un activo, automáticamente se borrarán también todos sus registros de exposición de riesgo huérfanos, manteniendo la base de datos limpia.

---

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

---

# TAREA 3 — Seguridad aplicada

**Enunciado:**
Aplica autenticación y autorización a uno o más endpoints críticos, simulando la protección de información sensible dentro de DataSphere. Protege el endpoint con un rol específico (ej. RiskAnalyst) y demuestra con Postman una petición denegada seguida de una petición permitida.

---

## 1. Protección del Endpoint con JWT y Roles

Para proteger los valores económicos sensibles de la base de datos (como estipula el ingeniero de seguridad Samir), hemos implementado un middleware de autenticación por JWT (`authenticateJWT`) y un middleware de autorización estricta basada en roles (`requireRole`). 

Específicamente, hemos restringido la creación, actualización y borrado de activos al rol especializado **`RiskAnalyst`**. El código en nuestro enrutador (`asset.routes.ts`) ha sido blindado de la siguiente manera:

```typescript
// Rutas protegidas con alta seguridad para operaciones de escritura
router.get('/', assetController.getAll);
router.post('/', requireRole('RiskAnalyst'), assetController.create);
router.get('/:id', assetController.getById);
router.put('/:id', requireRole('RiskAnalyst'), assetController.update);
router.delete('/:id', requireRole('RiskAnalyst'), assetController.delete);
```

## 2. Demostración del flujo de seguridad (Postman)

A continuación se demuestra el funcionamiento real de esta capa de seguridad en la API mediante dos peticiones consecutivas al endpoint protegido `POST /api/assets`.

### A. Petición Denegada (403 Forbidden) ❌
Se intenta insertar un activo utilizando un token JWT estructuralmente válido, pero que pertenece a un usuario que **no tiene** el rol de `RiskAnalyst` (un usuario estándar). La API bloquea la transacción instantáneamente por seguridad y devuelve el error de permisos insuficientes.

![Petición Denegada](./img/tarea_03_postman_01.png)

### B. Petición Permitida (201 Created) ✅
Tras iniciar sesión con un usuario que **sí posee** el rol de `RiskAnalyst`, el sistema expide un nuevo JWT con los "claims" autorizados. Al inyectar este nuevo token en las cabeceras (*Bearer Token*), el middleware aprueba la validación y permite la ejecución del controlador. El activo se registra exitosamente.

![Petición Permitida](./img/tarea_03_postman_02.png)

---

# TAREA 4 — Git Strategy corporativa y ciclo de despliegue

**Enunciado:**
Diseñar una estrategia de ramas en Git que permita a varios desarrolladores trabajar en paralelo, integrar cambios de forma controlada y realizar despliegues mensuales de la aplicación.

---

## 1. Diagrama de la Estrategia Git

```mermaid
%%{init: { 'theme': 'default', 'gitGraph': {'mainBranchName': 'main'}} }%%
gitGraph
    commit id: "v1.0 (Producción)"
    branch dev
    checkout dev
    commit id: "Inicio ciclo mensual"
    
    %% Desarrollador A trabajando en una Feature
    branch feature/nuevo-modelo
    checkout feature/nuevo-modelo
    commit id: "Añade tabla"
    commit id: "Añade API"
    
    %% Desarrollador B trabajando en un Bugfix en paralelo
    checkout dev
    branch bugfix/error-auth
    checkout bugfix/error-auth
    commit id: "Arregla JWT"
    
    %% Integración en entorno de desarrollo
    checkout dev
    merge bugfix/error-auth id: "Merge Bugfix"
    merge feature/nuevo-modelo id: "Merge Feature"
    
    commit id: "Pruebas QA y Estabilización"
    
    %% Fin de mes: Despliegue a Producción
    checkout main
    merge dev tag: "v1.1 (DESPLIEGUE MENSUAL)"
```


## 2. Explicación del Flujo de Trabajo

Este flujo de trabajo se basa en un modelo de ramas tipo *GitFlow* simplificado, ideal para equipos que requieren un entorno de pruebas compartido y despliegues programados en fechas concretas.

- **Dónde trabajan los desarrolladores:** Nunca se trabaja directamente sobre `main` ni `dev`. Cuando un programador recibe una tarea, crea una rama efímera basada en `dev` (por ejemplo, `feature/nuevo-modelo` para una nueva funcionalidad, o `bugfix/error-auth` para solucionar un error urgente de código). Aquí es donde ocurre la programación en paralelo sin bloquear a los demás compañeros.
- **Dónde se integran los cambios:** Una vez finalizada la tarea, el código no se empuja directamente. El desarrollador abre un **Pull Request (PR)** hacia la rama `dev`. Esto permite que otros miembros del equipo revisen el código (Code Review). Si todo es correcto, se acepta el PR y el código se fusiona (`merge`) de vuelta hacia la rama `dev`. La rama `dev` actúa como un entorno de **Integración Continua (CI)**, donde se junta el código de todos los miembros del equipo y se realizan las pruebas internas.
- **Cuándo se libera una versión estable y qué ocurre con main:** Al finalizar el ciclo de 30 días, se fusiona el código estabilizado de `dev` hacia la rama **`main`**. En ese instante se genera un "Tag" (etiqueta de versión, ej. `v1.1`), lo que acciona el sistema automático para enviar el código a los servidores en vivo.

## 3. Relación con el Despliegue Mensual

- **Cuándo se decide cerrar una versión:** Se produce un "Code Freeze" a final de mes. Todo el código que haya logrado ser integrado y probado en `dev` para esa fecha formará parte de la nueva versión. Lo que no esté terminado se quedará en su rama `feature/` esperando al ciclo del mes siguiente.
- **Qué rama se considera "lista para producción":** La rama **`main`** es estrictamente un reflejo del código que están usando los clientes reales. Todo lo que entra a `main` se considera 100% probado y listo.
- **Por qué este modelo facilita los despliegues controlados:** Al separar `main` de `dev`, el equipo puede seguir programando el Día 1 del mes siguiente sin miedo a romper el servidor de producción. Toda la inestabilidad propia del desarrollo ocurre lejos de los clientes, garantizando una liberación mensual segura y sin estrés.

---

> **“Esta estrategia Git permite a varios equipos trabajar en paralelo y realizar despliegues mensuales de forma controlada.”**

---

## ANEXO: Guía de Uso y Roles de Seguridad de la API (Para la Evaluación)

Esta API (DataSphere) está diseñada como un backend profesional para gestionar el riesgo de infraestructuras físicas frente a peligros naturales (terremotos, inundaciones, etc.). Cuenta con un sistema de autorización enrutado mediante JSON Web Tokens (JWT) que filtra las acciones según el nivel de privilegios del usuario autenticado:

- **Rol de Lectura (`user_read` / `READ_ONLY`):** 
  Representa a los usuarios estándar que necesitan consultar información y generar reportes. Tienen acceso permitido a todos los métodos HTTP **`GET`** de la API. Pueden listar activos, buscar activos específicos por ID y solicitar consultas matemáticas agregadas (como el cálculo total del valor expuesto al riesgo en tiempo real).
  
- **Rol de Escritura / Analista de Riesgo (`user_write` / `RiskAnalyst`):** 
  Representa a los administradores y analistas de datos. Son los únicos usuarios autorizados por el sistema para utilizar endpoints que alteren el estado de la base de datos relacional: **`POST`** (crear), **`PUT`** (actualizar) y **`DELETE`** (borrar). Si un usuario intenta inyectar un nuevo activo de riesgo sin este rol explícito en su token, el middleware interceptará la petición devolviendo instantáneamente un error de seguridad `403 Forbidden`.

### Comportamiento en la Herramienta Web (Frontend)

Para facilitar la evaluación del proyecto, hemos preparado dos usuarios de prueba que demuestran este control de acceso directamente en la interfaz gráfica de usuario (`http://localhost:5173/#login`):

1. **Iniciando sesión como `user_read` (Contraseña: `321`):** 
   El dashboard se adapta al modo "Solo Lectura". El profesor podrá navegar por la aplicación, visualizar el inventario de activos, consultar métricas y cruzar datos de exposición de riesgos sin alterar la base de datos.
   
2. **Iniciando sesión como `user_write` (Contraseña: `123`):** 
   Se desbloquea el modo "Administrador". Además de visualizar datos, la interfaz web habilita las opciones y botones necesarios para **Añadir** y **Borrar** activos del sistema. Las acciones realizadas aquí se envían de forma segura a nuestra API utilizando el Token JWT validado con el rol `RiskAnalyst`.

*Nota de uso funcional:* Para interactuar de forma completa con los flujos de creación o borrado, realice primero una petición `POST` al endpoint `/api/auth/login` con credenciales de administrador, obtenga el *Bearer Token* resultante y configúrelo como cabecera de autorización en sus peticiones subsecuentes.
