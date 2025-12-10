import { Request, Response } from 'express';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import pool from '../config/db';
import { AuthRequest, User } from '../types';
import { RowDataPacket } from 'mysql2';

export const login = async (req: Request, res: Response): Promise<void> => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      res.status(400).json({ message: 'Email y contraseña son requeridos' });
      return;
    }

    // Buscar usuario
    const [rows] = await pool.query<(User & RowDataPacket)[]>(
      'SELECT * FROM users WHERE email = ? AND active = true',
      [email]
    );

    if (rows.length === 0) {
      res.status(401).json({ message: 'Credenciales inválidas' });
      return;
    }

    const user = rows[0];

    // Verificar contraseña
    const isValid = await bcrypt.compare(password, user.password);
    if (!isValid) {
      res.status(401).json({ message: 'Credenciales inválidas' });
      return;
    }

    // Generar token
    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      process.env.JWT_SECRET || 'mariscos_castillo_super_secret_key_2025',
      { expiresIn: process.env.JWT_EXPIRES_IN || '24h' }
    );

    // Si el usuario es EMPLEADO, devolver role: 'MESERO' en la respuesta JSON (solo para el frontend)
    const responseRole = user.role === 'EMPLEADO' ? 'MESERO' : user.role;
    res.json({
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: responseRole as any // para que el frontend reciba 'MESERO' aunque el tipo sea 'GERENTE' | 'EMPLEADO'
      }
    });
  } catch (error) {
    console.error('Error en login:', error);
    res.status(500).json({ message: 'Error interno del servidor' });
  }
};

export const getMe = async (req: Request, res: Response): Promise<void> => {
  try {
    const authReq = req as AuthRequest;
    const userId = authReq.user?.id;

    const [rows] = await pool.query<(User & RowDataPacket)[]>(
      'SELECT id, name, email, role FROM users WHERE id = ? AND active = true',
      [userId]
    );

    if (rows.length === 0) {
      res.status(404).json({ message: 'Usuario no encontrado' });
      return;
    }

    res.json(rows[0]);
  } catch (error) {
    console.error('Error en getMe:', error);
    res.status(500).json({ message: 'Error interno del servidor' });
  }
};
