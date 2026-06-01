# TAREA 4 — Git Strategy corporativa y ciclo de despliegue

**Enunciado:**
Diseñar una estrategia de ramas en Git que permita a varios desarrolladores trabajar en paralelo, integrar cambios de forma controlada y realizar despliegues mensuales de la aplicación.

---

## 1. Diagrama de la Estrategia Git

*Autor del diagrama: **[TU NOMBRE AQUÍ]***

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
