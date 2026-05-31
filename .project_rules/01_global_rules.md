# Reglas Globales del Proyecto DataSphere

## Filosofía Principal
1. **Método Científico en Código:** 
   - **Hipótesis:** Diseña mentalmente o en papel la capa/endpoint.
   - **Experimento:** Implementa la funcionalidad mínima viable.
   - **Observación:** Ejecuta tests unitarios (aislando dependencias).
   - **Conclusión:** Si pasa, refactoriza para cumplir clean code; si no, replantea la hipótesis.
2. **Menos es Más:** 
   - Sin abstracciones prematuras (YAGNI).
   - Código auto-explicativo con nombres semánticos.
   - Comentarios solo cuando el *por qué* no es obvio (no comentes el *qué*).

## Arquitectura y Diseño (Clean Architecture / DDD)
- **Controladores (Presentation):** Su única responsabilidad es manejar la petición HTTP (req, res), llamar al servicio y retornar códigos de estado HTTP correctos. Prohibida la lógica de negocio aquí.
- **Servicios/Casos de Uso (Application):** Contienen la lógica de negocio. Coordinan validaciones y llamadas a repositorios.
- **Repositorios (Infrastructure):** Único lugar donde se interactúa con el ORM (TypeORM/Prisma) y la Base de Datos.
- **Contratos (DTOs):** Validación estricta en la entrada (payloads) y mapeo seguro en la salida (ocultando passwords o IDs internos).
- **Unit of Work:** Operaciones de escritura múltiples deben estar en transacciones.

## Testing (Arrange-Act-Assert)
- Usa el patrón AAA en Jest.
- Aísla la base de datos mockeando el repositorio en tests de Servicios/Controladores.
