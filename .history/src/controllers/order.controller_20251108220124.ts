import { Request, Response } from 'express';
import pool from '../config/db';
import { AuthRequest, Order, OrderItem } from '../types';
import { RowDataPacket, ResultSetHeader } from 'mysql2';
import { io } from '../server';

export const createOrder = async (req: Request, res: Response): Promise<void> => {
  const connection = await pool.getConnection();
  
  try {
    await connection.beginTransaction();

    const authReq = req as AuthRequest;
    const { table_id, items, notes } = req.body;

    if (!table_id || !items || items.length === 0) {
      res.status(400).json({ message: 'Mesa e items son requeridos' });
      return;
    }

    // Crear orden
    const [orderResult] = await connection.query<ResultSetHeader>(
      'INSERT INTO orders (table_id, user_id, status, total, notes) VALUES (?, ?, ?, ?, ?)',
      [table_id, authReq.user?.id, 'PENDING', 0, notes || null]
    );

    const orderId = orderResult.insertId;
    let total = 0;

    // Insertar items y descontar inventario
    for (const item of items) {
      const { product_id, quantity, notes: itemNotes } = item;

      // Obtener precio del producto
      const [productRows] = await connection.query<RowDataPacket[]>(
        'SELECT price FROM products WHERE id = ? AND available = true',
        [product_id]
      );

      if (productRows.length === 0) {
        await connection.rollback();
        res.status(400).json({ message: `Producto ${product_id} no disponible` });
        return;
      }

      const unitPrice = productRows[0].price;
      const subtotal = unitPrice * quantity;
      total += subtotal;

      // Insertar order_item
      await connection.query(
        'INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal, notes) VALUES (?, ?, ?, ?, ?, ?)',
        [orderId, product_id, quantity, unitPrice, subtotal, itemNotes || null]
      );

      // 🆕 Descontar inventario según receta (SISTEMA DE EXPLOSIÓN)
      const [recipeRows] = await connection.query<RowDataPacket[]>(
        `SELECT r.*, i.name as ingredient_name, i.current_stock, i.min_stock, i.unit
         FROM recipes r
         INNER JOIN ingredients i ON r.ingredient_id = i.id
         WHERE r.product_id = ?`,
        [product_id]
      );

      for (const recipe of recipeRows) {
        const totalNeeded = recipe.quantity * quantity; // Cantidad de receta * cantidad de productos
        
        // Verificar stock suficiente
        if (recipe.current_stock < totalNeeded) {
          await connection.rollback();
          res.status(400).json({ 
            message: `Stock insuficiente de ${recipe.ingredient_name}`,
            ingredient: recipe.ingredient_name,
            available: recipe.current_stock,
            needed: totalNeeded,
            unit: recipe.unit
          });
          return;
        }
        
        // Actualizar inventario
        await connection.query(
          'UPDATE ingredients SET current_stock = current_stock - ? WHERE id = ?',
          [totalNeeded, recipe.ingredient_id]
        );

        // Registrar movimiento
        await connection.query(
          'INSERT INTO inventory_movements (ingredient_id, movement_type, quantity, cost, reason, user_id) VALUES (?, ?, ?, ?, ?, ?)',
          [recipe.ingredient_id, 'OUT', totalNeeded, 0, `Orden #${orderId} - Explosión automática`, authReq.user?.id]
        );

        // 🆕 Emitir alerta Socket.io si queda stock bajo
        const newStock = recipe.current_stock - totalNeeded;
        if (newStock < recipe.min_stock) {
          io.emit('low-stock-alert', {
            ingredientId: recipe.ingredient_id,
            ingredient: recipe.ingredient_name,
            currentStock: newStock,
            minStock: recipe.min_stock,
            unit: recipe.unit,
            orderId,
            timestamp: new Date()
          });
        }
      }
    }

    // Actualizar total de la orden
    await connection.query('UPDATE orders SET total = ? WHERE id = ?', [total, orderId]);

    // Actualizar estado de mesa
    await connection.query('UPDATE tables SET status = ? WHERE id = ?', ['OCCUPIED', table_id]);

    await connection.commit();

    // Obtener orden completa
    const [orderRows] = await connection.query<RowDataPacket[]>(
      `SELECT o.*, t.table_number, u.name as waiter_name 
       FROM orders o 
       JOIN tables t ON o.table_id = t.id 
       JOIN users u ON o.user_id = u.id 
       WHERE o.id = ?`,
      [orderId]
    );

    const [itemRows] = await connection.query<RowDataPacket[]>(
      `SELECT oi.*, p.name as product_name 
       FROM order_items oi 
       JOIN products p ON oi.product_id = p.id 
       WHERE oi.order_id = ?`,
      [orderId]
    );

        const order = { ...orderRows[0], items: itemRows };

    // 🆕 Emitir evento Socket.io a cocina
    io.to('kitchen').emit('new-order', {
      orderId,
      tableNumber: orderRows[0].table_number,
      items: itemRows.map((item: any) => ({
        productName: item.product_name,
        quantity: item.quantity,
        notes: item.notes
      })),
      waiter: orderRows[0].waiter_name,
      timestamp: new Date()
    });

    res.status(201).json(order);

    // Emitir evento Socket.io a cocina
    io.to('kitchen').emit('new-order', order);

    res.status(201).json(order);
  } catch (error) {
    await connection.rollback();
    console.error('Error al crear orden:', error);
    res.status(500).json({ message: 'Error al crear orden' });
  } finally {
    connection.release();
  }
};

export const getActiveOrders = async (req: Request, res: Response): Promise<void> => {
  try {
    const [rows] = await pool.query<RowDataPacket[]>(
      `SELECT o.*, t.table_number, u.name as waiter_name,
              COUNT(oi.id) as items_count
       FROM orders o
       JOIN tables t ON o.table_id = t.id
       JOIN users u ON o.user_id = u.id
       LEFT JOIN order_items oi ON o.id = oi.order_id
       WHERE o.status IN ('PENDING', 'PREPARING', 'READY', 'DELIVERED')
       GROUP BY o.id
       ORDER BY o.created_at DESC`
    );

    res.json(rows);
  } catch (error) {
    console.error('Error al obtener órdenes activas:', error);
    res.status(500).json({ message: 'Error al obtener órdenes activas' });
  }
};

export const updateOrderStatus = async (req: Request, res: Response): Promise<void> => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    if (!status) {
      res.status(400).json({ message: 'Status es requerido' });
      return;
    }

    await pool.query('UPDATE orders SET status = ?, updated_at = NOW() WHERE id = ?', [status, id]);

    // Obtener orden actualizada
    const [rows] = await pool.query<RowDataPacket[]>(
      `SELECT o.*, t.table_number FROM orders o JOIN tables t ON o.table_id = t.id WHERE o.id = ?`,
      [id]
    );

    const order = rows[0];

    // Emitir eventos según el nuevo estado
    if (status === 'READY') {
      io.to('cashier').emit('order-ready', order);
    }

    res.json({ message: 'Estado de orden actualizado', order });
  } catch (error) {
    console.error('Error al actualizar estado de orden:', error);
    res.status(500).json({ message: 'Error al actualizar estado de orden' });
  }
};

export const payOrder = async (req: Request, res: Response): Promise<void> => {
  const connection = await pool.getConnection();
  
  try {
    await connection.beginTransaction();

    const { id } = req.params;
    const { payment_method, amount_paid } = req.body;

    // Obtener orden
    const [orderRows] = await connection.query<RowDataPacket[]>(
      'SELECT * FROM orders WHERE id = ?',
      [id]
    );

    if (orderRows.length === 0) {
      res.status(404).json({ message: 'Orden no encontrada' });
      return;
    }

    const order = orderRows[0];

    // Registrar pago
    await connection.query(
      'INSERT INTO payments (order_id, amount, payment_method, status) VALUES (?, ?, ?, ?)',
      [id, order.total, payment_method, 'COMPLETED']
    );

    // Actualizar orden
    await connection.query('UPDATE orders SET status = ? WHERE id = ?', ['PAID', id]);

    // Liberar mesa
    await connection.query('UPDATE tables SET status = ? WHERE id = ?', ['AVAILABLE', order.table_id]);

    await connection.commit();

    // Emitir evento
    io.to('cashier').emit('payment-received', { orderId: id, total: order.total, payment_method });

    res.json({ message: 'Orden pagada exitosamente', change: amount_paid - order.total });
  } catch (error) {
    await connection.rollback();
    console.error('Error al pagar orden:', error);
    res.status(500).json({ message: 'Error al pagar orden' });
  } finally {
    connection.release();
  }
};
