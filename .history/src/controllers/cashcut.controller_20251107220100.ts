import { Request, Response } from 'express';
import pool from '../config/db';
import { AuthRequest } from '../types';
import { RowDataPacket, ResultSetHeader } from 'mysql2';

export const createCashCut = async (req: Request, res: Response): Promise<void> => {
  try {
    const authReq = req as AuthRequest;
    const { opening_amount, notes } = req.body;

    const [result] = await pool.query<ResultSetHeader>(
      'INSERT INTO cash_cuts (user_id, opening_amount, notes) VALUES (?, ?, ?)',
      [authReq.user?.id, opening_amount || 0, notes || null]
    );

    res.status(201).json({
      id: result.insertId,
      message: 'Corte de caja abierto'
    });
  } catch (error) {
    console.error('Error al crear corte de caja:', error);
    res.status(500).json({ message: 'Error al crear corte de caja' });
  }
};

export const getTodayCashCut = async (req: Request, res: Response): Promise<void> => {
  try {
    const authReq = req as AuthRequest;

    // Obtener corte de caja de hoy
    const [cutRows] = await pool.query<RowDataPacket[]>(
      `SELECT * FROM cash_cuts 
       WHERE user_id = ? 
       AND DATE(opened_at) = CURDATE() 
       ORDER BY opened_at DESC 
       LIMIT 1`,
      [authReq.user?.id]
    );

    if (cutRows.length === 0) {
      res.status(404).json({ message: 'No hay corte de caja abierto hoy' });
      return;
    }

    const cut = cutRows[0];

    // Calcular totales de ventas del día
    const [salesRows] = await pool.query<RowDataPacket[]>(
      `SELECT 
        COUNT(*) as total_orders,
        COALESCE(SUM(o.total), 0) as total_sales,
        COALESCE(SUM(CASE WHEN p.payment_method = 'CASH' THEN p.amount ELSE 0 END), 0) as total_cash,
        COALESCE(SUM(CASE WHEN p.payment_method = 'CARD' THEN p.amount ELSE 0 END), 0) as total_card,
        COALESCE(SUM(CASE WHEN p.payment_method = 'TRANSFER' THEN p.amount ELSE 0 END), 0) as total_transfer
       FROM orders o
       LEFT JOIN payments p ON o.id = p.order_id
       WHERE o.status = 'PAID'
       AND DATE(o.created_at) = CURDATE()`
    );

    const sales = salesRows[0];

    res.json({
      ...cut,
      ...sales
    });
  } catch (error) {
    console.error('Error al obtener corte de caja:', error);
    res.status(500).json({ message: 'Error al obtener corte de caja' });
  }
};

export const closeCashCut = async (req: Request, res: Response): Promise<void> => {
  try {
    const { id } = req.params;
    const { closing_amount, notes } = req.body;

    // Calcular totales
    const [salesRows] = await pool.query<RowDataPacket[]>(
      `SELECT 
        COALESCE(SUM(o.total), 0) as total_sales,
        COALESCE(SUM(CASE WHEN p.payment_method = 'CASH' THEN p.amount ELSE 0 END), 0) as total_cash,
        COALESCE(SUM(CASE WHEN p.payment_method = 'CARD' THEN p.amount ELSE 0 END), 0) as total_card,
        COALESCE(SUM(CASE WHEN p.payment_method = 'TRANSFER' THEN p.amount ELSE 0 END), 0) as total_transfer
       FROM orders o
       LEFT JOIN payments p ON o.id = p.order_id
       WHERE o.status = 'PAID'
       AND DATE(o.created_at) = CURDATE()`
    );

    const sales = salesRows[0];

    await pool.query(
      `UPDATE cash_cuts 
       SET closing_amount = ?, 
           total_sales = ?, 
           total_cash = ?, 
           total_card = ?, 
           total_transfer = ?,
           notes = ?,
           closed_at = NOW() 
       WHERE id = ?`,
      [closing_amount, sales.total_sales, sales.total_cash, sales.total_card, sales.total_transfer, notes, id]
    );

    res.json({ message: 'Corte de caja cerrado exitosamente' });
  } catch (error) {
    console.error('Error al cerrar corte de caja:', error);
    res.status(500).json({ message: 'Error al cerrar corte de caja' });
  }
};
