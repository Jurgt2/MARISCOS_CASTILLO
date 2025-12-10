import { Request, Response } from 'express';
import pool from '../config/db';
import { RowDataPacket } from 'mysql2';

export const getSalesReport = async (req: Request, res: Response): Promise<void> => {
  try {
    const { start_date, end_date, group_by } = req.query;

    let query = `
      SELECT 
        DATE(o.created_at) as date,
        COUNT(o.id) as total_orders,
        SUM(o.total) as total_sales,
        AVG(o.total) as average_ticket,
        SUM(CASE WHEN p.payment_method = 'CASH' THEN p.amount ELSE 0 END) as cash_sales,
        SUM(CASE WHEN p.payment_method = 'CARD' THEN p.amount ELSE 0 END) as card_sales,
        SUM(CASE WHEN p.payment_method = 'TRANSFER' THEN p.amount ELSE 0 END) as transfer_sales
      FROM orders o
      LEFT JOIN payments p ON o.id = p.order_id
      WHERE o.status = 'PAID'
    `;

    const params: any[] = [];

    if (start_date) {
      query += ' AND o.created_at >= ?';
      params.push(start_date);
    }

    if (end_date) {
      query += ' AND o.created_at <= ?';
      params.push(end_date);
    }

    if (group_by === 'day') {
      query += ' GROUP BY DATE(o.created_at)';
    } else if (group_by === 'month') {
      query += ' GROUP BY YEAR(o.created_at), MONTH(o.created_at)';
    }

    query += ' ORDER BY date DESC';

    const [rows] = await pool.query<RowDataPacket[]>(query, params);

    res.json(rows);
  } catch (error) {
    console.error('Error al obtener reporte de ventas:', error);
    res.status(500).json({ message: 'Error al obtener reporte de ventas' });
  }
};

export const getTopProducts = async (req: Request, res: Response): Promise<void> => {
  try {
    const { start_date, end_date, limit } = req.query;

    let query = `
      SELECT 
        p.id,
        p.name,
        p.category,
        p.price,
        SUM(oi.quantity) as total_quantity,
        SUM(oi.subtotal) as total_revenue,
        COUNT(DISTINCT oi.order_id) as times_ordered
      FROM order_items oi
      JOIN products p ON oi.product_id = p.id
      JOIN orders o ON oi.order_id = o.id
      WHERE o.status = 'PAID'
    `;

    const params: any[] = [];

    if (start_date) {
      query += ' AND o.created_at >= ?';
      params.push(start_date);
    }

    if (end_date) {
      query += ' AND o.created_at <= ?';
      params.push(end_date);
    }

    query += ' GROUP BY p.id ORDER BY total_revenue DESC';

    if (limit) {
      query += ' LIMIT ?';
      params.push(parseInt(limit as string));
    } else {
      query += ' LIMIT 20';
    }

    const [rows] = await pool.query<RowDataPacket[]>(query, params);

    res.json(rows);
  } catch (error) {
    console.error('Error al obtener productos más vendidos:', error);
    res.status(500).json({ message: 'Error al obtener productos más vendidos' });
  }
};

export const getDashboardStats = async (req: Request, res: Response): Promise<void> => {
  try {
    // Ventas de hoy
    const [todaySales] = await pool.query<RowDataPacket[]>(
      `SELECT 
        COUNT(*) as orders_count,
        COALESCE(SUM(total), 0) as total_sales
       FROM orders 
       WHERE status = 'PAID' 
       AND DATE(created_at) = CURDATE()`
    );

    // Órdenes activas
    const [activeOrders] = await pool.query<RowDataPacket[]>(
      `SELECT COUNT(*) as count 
       FROM orders 
       WHERE status IN ('PENDING', 'PREPARING', 'READY', 'DELIVERED')`
    );

    // Mesas ocupadas
    const [occupiedTables] = await pool.query<RowDataPacket[]>(
      `SELECT COUNT(*) as count 
       FROM tables 
       WHERE status = 'OCCUPIED'`
    );

    // Ingredientes bajos en stock
    const [lowStock] = await pool.query<RowDataPacket[]>(
      `SELECT COUNT(*) as count 
       FROM ingredients 
       WHERE current_stock <= min_stock`
    );

    const stats = {
      today_sales: Number(todaySales[0]?.total_sales || 0),
      today_orders: Number(todaySales[0]?.orders_count || 0),
      active_orders: Number(activeOrders[0]?.count || 0),
      occupied_tables: Number(occupiedTables[0]?.count || 0),
      low_stock_ingredients: Number(lowStock[0]?.count || 0)
    };

    res.json(stats);
  } catch (error: any) {
    console.error('❌ Error en getDashboardStats:', error.message);
    console.error('Stack:', error.stack);
    res.status(500).json({ 
      message: 'Error al obtener estadísticas del dashboard',
      error: error.message 
    });
  }
};
