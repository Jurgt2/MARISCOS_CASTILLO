import { Request, Response } from 'express';
import pool from '../config/db';
import { Product } from '../types';
import { RowDataPacket } from 'mysql2';

export const getProducts = async (req: Request, res: Response): Promise<void> => {
  try {
    const { category, search, available } = req.query;

    let query = 'SELECT * FROM products WHERE 1=1';
    const params: any[] = [];

    // 🆕 Filtro por categoría
    if (category) {
      query += ' AND category = ?';
      params.push(category);
    }

    // 🆕 Búsqueda por nombre o descripción
    if (search) {
      query += ' AND (name LIKE ? OR description LIKE ?)';
      const searchParam = `%${search}%`;
      params.push(searchParam, searchParam);
    }

    // 🆕 Filtro por disponibilidad (por defecto solo disponibles)
    if (available !== 'false') {
      query += ' AND available = true';
    }

    query += ' ORDER BY category, name';

    const [rows] = await pool.query<(Product & RowDataPacket)[]>(query, params);

    res.json(rows);
  } catch (error) {
    console.error('Error al obtener productos:', error);
    res.status(500).json({ message: 'Error al obtener productos' });
  }
};

/**
 * 🆕 Obtener categorías disponibles
 */
export const getCategories = async (req: Request, res: Response): Promise<void> => {
  try {
    const [rows] = await pool.query<RowDataPacket[]>(
      `SELECT DISTINCT category 
       FROM products 
       WHERE available = true 
       ORDER BY category`
    );

    const categories = rows.map(row => row.category);
    res.json(categories);
  } catch (error) {
    console.error('Error al obtener categorías:', error);
    res.status(500).json({ message: 'Error al obtener categorías' });
  }
};

/**
 * 🆕 Obtener producto por ID con su receta
 */
export const getProductById = async (req: Request, res: Response): Promise<void> => {
  try {
    const { id } = req.params;

    const [productRows] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM products WHERE id = ?',
      [id]
    );

    if (productRows.length === 0) {
      res.status(404).json({ message: 'Producto no encontrado' });
      return;
    }

    // Obtener receta si existe
    const [recipeRows] = await pool.query<RowDataPacket[]>(
      `SELECT r.*, i.name as ingredient_name, i.unit, i.current_stock, i.min_stock
       FROM recipes r 
       INNER JOIN ingredients i ON r.ingredient_id = i.id 
       WHERE r.product_id = ?`,
      [id]
    );

    res.json({
      ...productRows[0],
      recipe: recipeRows.length > 0 ? recipeRows : null
    });
  } catch (error) {
    console.error('Error al obtener producto:', error);
    res.status(500).json({ message: 'Error al obtener producto' });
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
