export interface User {
  id: number;
  name: string;
  email: string;
  password: string;
  role: 'GERENTE' | 'EMPLEADO';
  active: boolean;
  created_at?: Date;
}

export interface Table {
  id: number;
  table_number: number;
  capacity: number;
  status: 'AVAILABLE' | 'OCCUPIED' | 'RESERVED';
  current_order_id?: number;
}

export interface Product {
  id: number;
  name: string;
  description?: string;
  category: string;
  price: number;
  image_url?: string;
  available: boolean;
  preparation_time?: number;
}

export interface Order {
  id: number;
  table_id: number;
  user_id: number;
  status: 'PENDING' | 'PREPARING' | 'READY' | 'DELIVERED' | 'PAID' | 'CANCELLED';
  total: number;
  notes?: string;
  created_at: Date;
  updated_at?: Date;
}

export interface OrderItem {
  id: number;
  order_id: number;
  product_id: number;
  quantity: number;
  unit_price: number;
  subtotal: number;
  notes?: string;
}

export interface Ingredient {
  id: number;
  name: string;
  unit: string;
  current_stock: number;
  min_stock: number;
  cost_per_unit: number;
}

export interface Recipe {
  id: number;
  product_id: number;
  ingredient_id: number;
  quantity_needed: number;
}

export interface InventoryMovement {
  id: number;
  ingredient_id: number;
  movement_type: 'IN' | 'OUT' | 'ADJUSTMENT';
  quantity: number;
  cost: number;
  reason: string;
  user_id: number;
  created_at: Date;
}

export interface Payment {
  id: number;
  order_id: number;
  amount: number;
  payment_method: 'CASH' | 'CARD' | 'TRANSFER';
  status: 'PENDING' | 'COMPLETED' | 'CANCELLED';
  created_at: Date;
}

export interface CashCut {
  id: number;
  user_id: number;
  opening_amount: number;
  closing_amount: number;
  total_sales: number;
  total_cash: number;
  total_card: number;
  total_transfer: number;
  notes?: string;
  opened_at: Date;
  closed_at?: Date;
}

import { Request } from 'express';

export interface AuthRequest extends Request {
  user?: {
    id: number;
    email: string;
    role: 'GERENTE' | 'EMPLEADO';
  };
}
