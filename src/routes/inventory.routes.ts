import { Router } from 'express';
import { 
  getInventory, 
  addInventoryMovement, 
  getInventoryReport,
  deductRecipeIngredients,
  getLowStockAlerts,
  getIngredientExplosion
} from '../controllers/inventory.controller';
import { authMiddleware, roleMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.get('/', authMiddleware, roleMiddleware(['GERENTE']), getInventory);
router.post('/movement', authMiddleware, roleMiddleware(['GERENTE']), addInventoryMovement);
router.get('/report', authMiddleware, roleMiddleware(['GERENTE']), getInventoryReport);

// 🆕 Nuevas rutas de explosión de ingredientes
router.post('/deduct', authMiddleware, deductRecipeIngredients); // Deducir ingredientes por receta
router.get('/alerts', authMiddleware, roleMiddleware(['GERENTE']), getLowStockAlerts); // Alertas de stock bajo
router.get('/explosion/:productId', authMiddleware, getIngredientExplosion); // Ver explosión de un producto

export default router;
