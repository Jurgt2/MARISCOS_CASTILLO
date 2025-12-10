import { Router } from 'express';
import { getTables, createTable, updateTable } from '../controllers/table.controller';
import { authMiddleware, roleMiddleware } from '../middleware/auth.middleware';

const router = Router();

router.get('/', authMiddleware, getTables);
router.post('/', authMiddleware, roleMiddleware(['GERENTE']), createTable);
router.put('/:id', authMiddleware, updateTable);

export default router;
