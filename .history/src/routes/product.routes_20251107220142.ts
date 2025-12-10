import { Router } from 'express';
import { getProducts, getProductRecipe } from '../controllers/product.controller';
import { authMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.get('/', authMiddleware, getProducts);
router.get('/:id/recipe', authMiddleware, getProductRecipe);

export default router;
