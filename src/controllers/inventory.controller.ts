import { Request, Response } from 'express';
import pool from '../config/db';
import { AuthRequest } from '../types';
import { RowDataPacket, ResultSetHeader } from 'mysql2';
import { io } from '../server';

export const getInventory = async (req: Request, res: Response): Promise<void> => {
  try {
    const [rows] = await pool.query<RowDataPacket[]>(
      `SELECT *, 
              CASE 
                WHEN current_stock <= min_stock THEN 'LOW'
                WHEN current_stock <= min_stock * 1.5 THEN 'MEDIUM'
                ELSE 'OK'
              END as stock_status
       FROM ingredients 
       ORDER BY current_stock / min_stock ASC`
    );

    res.json(rows);
  } catch (error) {
    console.error('Error al obtener inventario:', error);
    res.status(500).json({ message: 'Error al obtener inventario' });
  }
};

export const addInventoryMovement = async (req: Request, res: Response): Promise<void> => {
  const connection = await pool.getConnection();
  
  try {
    await connection.beginTransaction();

    const authReq = req as AuthRequest;
    const { ingredient_id, movement_type, quantity, cost, reason } = req.body;

    if (!ingredient_id || !movement_type || !quantity) {
      res.status(400).json({ message: 'Datos incompletos' });
      return;
    }

    // Registrar movimiento
    await connection.query(
      'INSERT INTO inventory_movements (ingredient_id, movement_type, quantity, cost, reason, user_id) VALUES (?, ?, ?, ?, ?, ?)',
      [ingredient_id, movement_type, quantity, cost || 0, reason || '', authReq.user?.id]
    );

    // Actualizar stock
    const stockChange = movement_type === 'IN' ? quantity : movement_type === 'OUT' ? -quantity : 0;
    
    if (movement_type === 'ADJUSTMENT') {
      await connection.query('UPDATE ingredients SET current_stock = ? WHERE id = ?', [quantity, ingredient_id]);
    } else {
      await connection.query('UPDATE ingredients SET current_stock = current_stock + ? WHERE id = ?', [stockChange, ingredient_id]);
    }

    await connection.commit();

    res.json({ message: 'Movimiento registrado exitosamente' });
  } catch (error) {
    await connection.rollback();
    console.error('Error al registrar movimiento:', error);
    res.status(500).json({ message: 'Error al registrar movimiento' });
  } finally {
    connection.release();
  }
};

export const getInventoryReport = async (req: Request, res: Response): Promise<void> => {
  try {
    const { start_date, end_date } = req.query;

    let query = `
      SELECT im.*, i.name as ingredient_name, i.unit, u.name as user_name 
      FROM inventory_movements im 
      JOIN ingredients i ON im.ingredient_id = i.id 
      JOIN users u ON im.user_id = u.id 
      WHERE 1=1
    `;

    const params: any[] = [];

    if (start_date) {
      query += ' AND im.created_at >= ?';
      params.push(start_date);
    }

    if (end_date) {
      query += ' AND im.created_at <= ?';
      params.push(end_date);
    }

    query += ' ORDER BY im.created_at DESC LIMIT 100';

    const [rows] = await pool.query<RowDataPacket[]>(query, params);

    res.json(rows);
  } catch (error) {
    console.error('Error al obtener reporte de inventario:', error);
    res.status(500).json({ message: 'Error al obtener reporte de inventario' });
  }
};

/**
 * 🆕 SISTEMA DE EXPLOSIÓN DE INGREDIENTES
 * Deducir ingredientes automáticamente según la receta del producto
 */
export const deductRecipeIngredients = async (req: Request, res: Response): Promise<void> => {
  const connection = await pool.getConnection();
  
  try {
    const { productId, quantity } = req.body;

    if (!productId || !quantity) {
      res.status(400).json({ 
        message: 'productId y quantity son requeridos' 
      });
      return;
    }

    await connection.beginTransaction();

    // 1. Obtener la receta del producto
    const [recipeRows] = await connection.query<RowDataPacket[]>(
      `SELECT r.*, i.name as ingredient_name, i.current_stock, i.min_stock
       FROM recipes r
       INNER JOIN ingredients i ON r.ingredient_id = i.id
       WHERE r.product_id = ?`,
      [productId]
    );

    if (recipeRows.length === 0) {
      await connection.rollback();
      res.status(404).json({ 
        message: 'No se encontró receta para este producto',
        productId 
      });
      return;
    }

    const deductions = [];
    const lowStockAlerts = [];

    // 2. Deducir cada ingrediente
    for (const recipe of recipeRows) {
      const totalQuantityNeeded = recipe.quantity * quantity;
      
      // Verificar si hay suficiente stock
      if (recipe.current_stock < totalQuantityNeeded) {
        await connection.rollback();
        res.status(400).json({
          message: `Stock insuficiente de ${recipe.ingredient_name}`,
          ingredient: recipe.ingredient_name,
          available: recipe.current_stock,
          needed: totalQuantityNeeded
        });
        return;
      }

      // Deducir del inventario
      await connection.query(
        'UPDATE ingredients SET current_stock = current_stock - ? WHERE id = ?',
        [totalQuantityNeeded, recipe.ingredient_id]
      );

      // Registrar movimiento de inventario
      const authReq = req as AuthRequest;
      await connection.query(
        `INSERT INTO inventory_movements (ingredient_id, quantity, movement_type, reason, user_id)
         VALUES (?, ?, 'OUT', 'Deducción automática por orden', ?)`,
        [recipe.ingredient_id, totalQuantityNeeded, authReq.user?.id || 1]
      );

      deductions.push({
        ingredient: recipe.ingredient_name,
        quantityDeducted: totalQuantityNeeded,
        unit: recipe.unit
      });

      // Verificar si quedó por debajo del stock mínimo
      const newStock = recipe.current_stock - totalQuantityNeeded;
      if (newStock < recipe.min_stock) {
        lowStockAlerts.push({
          ingredient: recipe.ingredient_name,
          currentStock: newStock,
          minStock: recipe.min_stock,
          unit: recipe.unit
        });
      }
    }

    await connection.commit();

    // 3. Emitir evento Socket.io si hay alertas de stock bajo
    if (lowStockAlerts.length > 0) {
      io.emit('low-stock-alert', {
        alerts: lowStockAlerts,
        timestamp: new Date()
      });
    }

    res.json({
      message: 'Ingredientes deducidos exitosamente',
      deductions,
      lowStockAlerts: lowStockAlerts.length > 0 ? lowStockAlerts : undefined
    });

  } catch (error) {
    await connection.rollback();
    console.error('❌ Error al deducir ingredientes:', error);
    res.status(500).json({ 
      message: 'Error al deducir ingredientes',
      error: error instanceof Error ? error.message : 'Error desconocido'
    });
  } finally {
    connection.release();
  }
};

/**
 * 🆕 Obtener alertas de ingredientes con stock bajo
 */
export const getLowStockAlerts = async (req: Request, res: Response): Promise<void> => {
  try {
    const [ingredients] = await pool.query<RowDataPacket[]>(
      `SELECT id, code, name, current_stock, min_stock, unit, category
       FROM ingredients
       WHERE current_stock < min_stock
       ORDER BY (current_stock / min_stock) ASC`
    );

    const alerts = ingredients.map(ing => ({
      id: ing.id,
      code: ing.code,
      name: ing.name,
      currentStock: ing.current_stock,
      minStock: ing.min_stock,
      unit: ing.unit,
      category: ing.category,
      percentage: Math.round((ing.current_stock / ing.min_stock) * 100)
    }));

    res.json({
      total: alerts.length,
      alerts
    });

  } catch (error) {
    console.error('❌ Error al obtener alertas de stock:', error);
    res.status(500).json({ 
      message: 'Error al obtener alertas de stock',
      error: error instanceof Error ? error.message : 'Error desconocido'
    });
  }
};

/**
 * 🆕 Obtener explosión de ingredientes de un producto (ver qué ingredientes necesita)
 */
export const getIngredientExplosion = async (req: Request, res: Response): Promise<void> => {
  try {
    const { productId } = req.params;
    const quantity = parseInt(req.query.quantity as string) || 1;

    // Obtener información del producto
    const [productRows] = await pool.query<RowDataPacket[]>(
      'SELECT id, name, category FROM products WHERE id = ?',
      [productId]
    );

    if (productRows.length === 0) {
      res.status(404).json({ message: 'Producto no encontrado' });
      return;
    }

    const product = productRows[0];

    // Obtener receta con detalles de ingredientes
    const [recipeRows] = await pool.query<RowDataPacket[]>(
      `SELECT 
        r.quantity as recipe_quantity,
        r.unit as recipe_unit,
        r.notes,
        i.id as ingredient_id,
        i.code,
        i.name as ingredient_name,
        i.current_stock,
        i.min_stock,
        i.unit as ingredient_unit,
        i.unit_cost,
        i.category as ingredient_category
       FROM recipes r
       INNER JOIN ingredients i ON r.ingredient_id = i.id
       WHERE r.product_id = ?`,
      [productId]
    );

    if (recipeRows.length === 0) {
      res.json({
        product,
        hasRecipe: false,
        message: 'Este producto no tiene receta configurada'
      });
      return;
    }

    const explosion = recipeRows.map(recipe => {
      const totalNeeded = recipe.recipe_quantity * quantity;
      const isAvailable = recipe.current_stock >= totalNeeded;
      const cost = recipe.unit_cost * totalNeeded;

      return {
        ingredient: {
          id: recipe.ingredient_id,
          code: recipe.code,
          name: recipe.ingredient_name,
          category: recipe.ingredient_category
        },
        quantityPerUnit: recipe.recipe_quantity,
        quantityNeeded: totalNeeded,
        unit: recipe.recipe_unit,
        currentStock: recipe.current_stock,
        minStock: recipe.min_stock,
        isAvailable,
        estimatedCost: cost,
        notes: recipe.notes
      };
    });

    const totalCost = explosion.reduce((sum, item) => sum + item.estimatedCost, 0);
    const allAvailable = explosion.every(item => item.isAvailable);

    res.json({
      product,
      quantity,
      hasRecipe: true,
      explosion,
      summary: {
        totalIngredients: explosion.length,
        totalEstimatedCost: totalCost,
        allIngredientsAvailable: allAvailable
      }
    });

  } catch (error) {
    console.error('❌ Error al obtener explosión de ingredientes:', error);
    res.status(500).json({ 
      message: 'Error al obtener explosión de ingredientes',
      error: error instanceof Error ? error.message : 'Error desconocido'
    });
  }
};
