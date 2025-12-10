import { Router } from 'express';
import { createOrder, getActiveOrders, updateOrderStatus, payOrder } from '../controllers/order.controller';
import { authMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.post('/', authMiddleware, createOrder);
router.get('/active', authMiddleware, getActiveOrders);
router.put('/:id/status', authMiddleware, updateOrderStatus);
router.put('/:id/pay', authMiddleware, payOrder);

export default router;
