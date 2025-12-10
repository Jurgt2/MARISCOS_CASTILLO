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
