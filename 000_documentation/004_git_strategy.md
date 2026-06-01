# Tarea 4: Estrategia de Ramas en Git para DataSphere

Para garantizar que el desarrollo de **DataSphere** sea ágil, ordenado y libre de conflictos en el equipo de la startup, adoptaremos una metodología basada en **GitHub Flow**. 

Esta estrategia es más moderna, ligera e ideal para startups y despliegue continuo (Continuous Deployment) en comparación con el antiguo *Git Flow*.

## 1. Reglas Generales

- **`main` es sagrada**: La rama `main` siempre debe contener código estable, funcional y listo para subir a producción (Hetzner). Nadie hace commits directamente en `main`.
- **Todo pasa por Pull Requests (PR)**: Cualquier funcionalidad, arreglo o prueba se hace en una rama separada y se revisa antes de unirla a `main`.
- **Nomenclatura semántica**: Usaremos prefijos estándar para nombrar tanto las ramas como los commits.

---

## 2. Tipos de Ramas de Trabajo

Cuando un programador vaya a empezar una tarea, debe crear una rama a partir de `main` usando estos prefijos:

| Prefijo | Uso | Ejemplo de nombre de rama |
|---|---|---|
| `feat/` | Nuevas características | `feat/añadir-buscador-mapa` |
| `fix/` | Solución de errores en producción | `fix/error-coordenadas-nan` |
| `docs/` | Documentación técnica | `docs/actualizar-readme` |
| `refactor/` | Mejoras de código sin añadir funciones | `refactor/limpieza-css-dashboard` |

---

## 3. Flujo de Trabajo del Día a Día (Paso a Paso)

Este es el ciclo de vida de una nueva característica (por ejemplo, cuando añadimos la exposición total).

### Paso 1: Sincronizar y crear rama
Antes de empezar, el desarrollador se asegura de tener la última versión del servidor y crea su propia rama:
```bash
git checkout main
git pull origin main
git checkout -b feat/exposure-total
```

### Paso 2: Programar y hacer Commits atómicos
A medida que programa, guarda su progreso en paquetes pequeños y lógicos (commits atómicos). Los mensajes deben ser descriptivos:
```bash
git add .
git commit -m "feat: añadir componente UI de exposición total"
git commit -m "fix: corregir cálculo de base_value nulo en PostgreSQL"
```

### Paso 3: Subir al servidor y abrir Pull Request
Cuando termina la funcionalidad, la sube al repositorio remoto:
```bash
git push origin feat/exposure-total
```
A continuación, va a GitHub y pulsa en **"New Pull Request"**. En la descripción del PR, explica qué ha hecho (ej. *"Añadida métrica de riesgo total al Dashboard"*).

### Paso 4: Revisión de Código (Code Review)
Otro desarrollador del equipo debe revisar el código. Si todo está correcto (la app compila y cumple los requisitos de seguridad), aprueba el Pull Request.

### Paso 5: Merge y Despliegue
Se fusiona (Merge) el Pull Request en `main`. 
Ese código ya forma parte de la aplicación oficial y se despliega automáticamente en el servidor de producción mediante GitHub Actions o de forma manual con Docker Compose.

---

## 4. Resolución de Conflictos

Si dos desarrolladores tocan el mismo archivo (por ejemplo `Dashboard.svelte`), el último en intentar fusionar su PR tendrá un **conflicto**.
Para solucionarlo:
1. El desarrollador hace `git pull origin main` en su propia rama `feat/`.
2. Abre VSCode, que resaltará las líneas en conflicto.
3. Elige qué código prevalece, guarda y vuelve a hacer un `commit`.
4. Su PR se actualizará y ya podrá unirse a `main`.
