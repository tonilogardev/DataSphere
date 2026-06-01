import { Router } from 'express';
import { AssetController } from '../controllers/AssetController';
import { authenticateJWT, requireRole } from '../../infrastructure/middleware/authMiddleware';

const router = Router();
const assetController = new AssetController();

// Aplicamos el middleware de autenticación a todas las rutas de activos
router.use(authenticateJWT);

// Endpoint agregado (debe ir antes que /:id para no confundir rutas)
router.get('/total-exposure', assetController.getTotalExposure);

// CRUD básico (Permisos Restaurados a Alta Seguridad)
router.get('/', assetController.getAll);
router.post('/', requireRole('RiskAnalyst'), assetController.create);
router.get('/:id', assetController.getById);
router.put('/:id', requireRole('RiskAnalyst'), assetController.update);
router.delete('/:id', requireRole('RiskAnalyst'), assetController.delete);

export default router;
