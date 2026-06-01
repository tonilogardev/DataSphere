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
