import { Router } from 'express';
import { 
  getProducts, 
  getProductRecipe, 
  getCategories, 
  getProductById 
} from '../controllers/product.controller';
import { authMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.get('/', authMiddleware, getProducts); // Soporta ?category=Camarones&search=diabla
router.get('/categories', authMiddleware, getCategories); // 🆕 Lista de categorías
router.get('/:id', authMiddleware, getProductById); // 🆕 Producto con receta
router.get('/:id/recipe', authMiddleware, getProductRecipe);

export default router;
