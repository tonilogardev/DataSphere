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

