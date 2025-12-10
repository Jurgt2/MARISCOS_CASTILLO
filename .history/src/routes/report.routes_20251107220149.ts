import { Router } from 'express';
import { getSalesReport, getTopProducts, getDashboardStats } from '../controllers/report.controller';
import { authMiddleware, roleMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.get('/sales', authMiddleware, roleMiddleware(['GERENTE']), getSalesReport);
router.get('/top-products', authMiddleware, roleMiddleware(['GERENTE']), getTopProducts);
router.get('/dashboard', authMiddleware, getDashboardStats);

export default router;
