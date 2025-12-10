import { Router } from 'express';
import { createCashCut, getTodayCashCut, closeCashCut } from '../controllers/cashcut.controller';
import { authMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.post('/', authMiddleware, createCashCut);
router.get('/today', authMiddleware, getTodayCashCut);
router.put('/:id/close', authMiddleware, closeCashCut);

export default router;
