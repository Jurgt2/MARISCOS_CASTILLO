import { Request, Response } from 'express';
import pool from '../config/db';
import { Table } from '../types';
import { RowDataPacket, ResultSetHeader } from 'mysql2';

export const getTables = async (req: Request, res: Response): Promise<void> => {
  try {
    const [rows] = await pool.query<(Table & RowDataPacket)[]>(
      `SELECT t.*, o.id as current_order_id 
       FROM tables t 
       LEFT JOIN orders o ON t.id = o.table_id AND o.status IN ('PENDING', 'PREPARING', 'READY', 'DELIVERED')
       ORDER BY t.table_number`
    );

    res.json(rows);
  } catch (error) {
    console.error('Error al obtener mesas:', error);
    res.status(500).json({ message: 'Error al obtener mesas' });
  }
};

export const createTable = async (req: Request, res: Response): Promise<void> => {
  try {
    const { table_number, capacity } = req.body;

    if (!table_number || !capacity) {
      res.status(400).json({ message: 'Número de mesa y capacidad son requeridos' });
      return;
    }

    const [result] = await pool.query<ResultSetHeader>(
      'INSERT INTO tables (table_number, capacity, status) VALUES (?, ?, ?)',
      [table_number, capacity, 'AVAILABLE']
    );

    res.status(201).json({
      id: result.insertId,
      table_number,
      capacity,
      status: 'AVAILABLE'
    });
  } catch (error) {
    console.error('Error al crear mesa:', error);
    res.status(500).json({ message: 'Error al crear mesa' });
  }
};

export const updateTable = async (req: Request, res: Response): Promise<void> => {
  try {
    const { id } = req.params;
    const { status, capacity } = req.body;

    const updates: string[] = [];
    const values: any[] = [];

    if (status) {
      updates.push('status = ?');
      values.push(status);
    }

    if (capacity) {
      updates.push('capacity = ?');
      values.push(capacity);
    }

    if (updates.length === 0) {
      res.status(400).json({ message: 'No hay datos para actualizar' });
      return;
    }

    values.push(id);

    await pool.query(
      `UPDATE tables SET ${updates.join(', ')} WHERE id = ?`,
      values
    );

    res.json({ message: 'Mesa actualizada exitosamente' });
  } catch (error) {
    console.error('Error al actualizar mesa:', error);
    res.status(500).json({ message: 'Error al actualizar mesa' });
  }
};
