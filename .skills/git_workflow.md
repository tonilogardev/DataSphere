---
name: git-workflow
description: Flujo de trabajo estándar con Git/GitHub basado en la documentación (Bloque 1.4).
---

# git-workflow

## Contexto
Flujo de trabajo oficial para control de versiones en DataSphere. Se siguen las mejores prácticas de la documentación del proyecto (Bloque 1.4).

## 1. Comprobar Estado (Working Directory)
Antes de nada, verifica el estado de tus archivos:
```bash
git status
```

## 2. Añadir Cambios (Staging Area)
Añade los archivos modificados al área de staging:
```bash
git add ruta/al/archivo.ext
# O para añadir todo:
git add .
```

## 3. Crear el Commit
Guarda los cambios usando la convención de Commits Semánticos:
```bash
git commit -m "tipo(alcance): mensaje descriptivo"
```
*Ejemplos de tipo:* `feat` (nueva característica), `fix` (corrección), `docs` (documentación), `chore` (mantenimiento/estructura).

## 4. Visualizar Historial
Revisa la evolución del proyecto de forma limpia:
```bash
git log --oneline --graph
```

## 5. Sincronización (Remote)
Subir cambios (Push):
```bash
git push
```
Traer cambios (Pull):
```bash
git pull
```
