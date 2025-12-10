import { Router } from 'express';
import { getInventory, addInventoryMovement, getInventoryReport } from '../controllers/inventory.controller';
import { authMiddleware, roleMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.get('/', authMiddleware, roleMiddleware(['GERENTE']), getInventory);
router.post('/movement', authMiddleware, roleMiddleware(['GERENTE']), addInventoryMovement);
router.get('/report', authMiddleware, roleMiddleware(['GERENTE']), getInventoryReport);

export default router;
