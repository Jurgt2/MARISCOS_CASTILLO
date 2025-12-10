import { Request, Response } from 'express';
import pool from '../config/db';
import { Product } from '../types';
import { RowDataPacket } from 'mysql2';

export const getProducts = async (req: Request, res: Response): Promise<void> => {
  try {
    const { category } = req.query;

    let query = 'SELECT * FROM products WHERE available = true';
    const params: any[] = [];

    if (category) {
      query += ' AND category = ?';
      params.push(category);
    }

    query += ' ORDER BY category, name';

    const [rows] = await pool.query<(Product & RowDataPacket)[]>(query, params);

    res.json(rows);
  } catch (error) {
    console.error('Error al obtener productos:', error);
    res.status(500).json({ message: 'Error al obtener productos' });
  }
};

export const getProductRecipe = async (req: Request, res: Response): Promise<void> => {
  try {
    const { id } = req.params;

    const [rows] = await pool.query<RowDataPacket[]>(
      `SELECT r.*, i.name as ingredient_name, i.unit, i.current_stock 
       FROM recipes r 
       JOIN ingredients i ON r.ingredient_id = i.id 
       WHERE r.product_id = ?`,
      [id]
    );

    res.json(rows);
  } catch (error) {
    console.error('Error al obtener receta:', error);
    res.status(500).json({ message: 'Error al obtener receta' });
  }
};
