// ============================================
// INTEGRACIÓN FRONTEND REACT
// Mariscos Castillo POS Backend
// ============================================

// ============================================
// 1. CONFIGURACIÓN DE AXIOS
// src/services/api.ts
// ============================================

import axios from 'axios';

const api = axios.create({
  baseURL: 'http://localhost:3000/api',
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json'
  }
});

// Interceptor para agregar token JWT automáticamente
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// Interceptor para manejar errores
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Token expirado o inválido
      localStorage.removeItem('token');
      localStorage.removeItem('user');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

export default api;

// ============================================
// 2. SERVICIO DE AUTENTICACIÓN
// src/services/auth.service.ts
// ============================================

import api from './api';

interface LoginCredentials {
  email: string;
  password: string;
}

interface LoginResponse {
  token: string;
  user: {
    id: number;
    name: string;
    email: string;
    role: 'GERENTE' | 'EMPLEADO';
  };
}

export const authService = {
  async login(credentials: LoginCredentials): Promise<LoginResponse> {
    const { data } = await api.post<LoginResponse>('/auth/login', credentials);
    
    // Guardar token y usuario en localStorage
    localStorage.setItem('token', data.token);
    localStorage.setItem('user', JSON.stringify(data.user));
    
    return data;
  },

  async getMe() {
    const { data } = await api.get('/auth/me');
    return data;
  },

  logout() {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    window.location.href = '/login';
  },

  getCurrentUser() {
    const userStr = localStorage.getItem('user');
    return userStr ? JSON.parse(userStr) : null;
  },

  isAuthenticated() {
    return !!localStorage.getItem('token');
  },

  isGerente() {
    const user = this.getCurrentUser();
    return user?.role === 'GERENTE';
  }
};

// ============================================
// 3. SERVICIO DE ÓRDENES
// src/services/order.service.ts
// ============================================

import api from './api';

export interface CreateOrderDTO {
  table_id: number;
  items: {
    product_id: number;
    quantity: number;
    notes?: string;
  }[];
  notes?: string;
}

export const orderService = {
  async createOrder(orderData: CreateOrderDTO) {
    const { data } = await api.post('/orders', orderData);
    return data;
  },

  async getActiveOrders() {
    const { data } = await api.get('/orders/active');
    return data;
  },

  async updateOrderStatus(orderId: number, status: string) {
    const { data } = await api.put(`/orders/${orderId}/status`, { status });
    return data;
  },

  async payOrder(orderId: number, payment_method: string, amount_paid: number) {
    const { data } = await api.put(`/orders/${orderId}/pay`, {
      payment_method,
      amount_paid
    });
    return data;
  }
};

// ============================================
// 4. SERVICIO DE PRODUCTOS
// src/services/product.service.ts
// ============================================

import api from './api';

export const productService = {
  async getProducts(category?: string) {
    const { data } = await api.get('/products', {
      params: category ? { category } : {}
    });
    return data;
  },

  async getProductRecipe(productId: number) {
    const { data } = await api.get(`/products/${productId}/recipe`);
    return data;
  }
};

// ============================================
// 5. SERVICIO DE MESAS
// src/services/table.service.ts
// ============================================

import api from './api';

export const tableService = {
  async getTables() {
    const { data } = await api.get('/tables');
    return data;
  },

  async createTable(tableData: { table_number: number; capacity: number }) {
    const { data } = await api.post('/tables', tableData);
    return data;
  },

  async updateTable(tableId: number, updates: any) {
    const { data } = await api.put(`/tables/${tableId}`, updates);
    return data;
  }
};

// ============================================
// 6. CONFIGURACIÓN DE SOCKET.IO
// src/services/socket.service.ts
// ============================================

import { io, Socket } from 'socket.io-client';

class SocketService {
  private socket: Socket | null = null;

  connect() {
    if (!this.socket) {
      this.socket = io('http://localhost:3000', {
        autoConnect: true,
        reconnection: true,
        reconnectionDelay: 1000,
        reconnectionAttempts: 10
      });

      this.socket.on('connect', () => {
        console.log('✅ Socket.io conectado');
      });

      this.socket.on('disconnect', () => {
        console.log('🔌 Socket.io desconectado');
      });

      this.socket.on('connect_error', (error) => {
        console.error('❌ Error de conexión Socket.io:', error);
      });
    }
    return this.socket;
  }

  disconnect() {
    if (this.socket) {
      this.socket.disconnect();
      this.socket = null;
    }
  }

  joinKitchen() {
    if (this.socket) {
      this.socket.emit('join-kitchen');
      console.log('👨‍🍳 Unido a sala de cocina');
    }
  }

  joinCashier() {
    if (this.socket) {
      this.socket.emit('join-cashier');
      console.log('💰 Unido a sala de caja');
    }
  }

  onNewOrder(callback: (order: any) => void) {
    if (this.socket) {
      this.socket.on('new-order', callback);
    }
  }

  onOrderReady(callback: (order: any) => void) {
    if (this.socket) {
      this.socket.on('order-ready', callback);
    }
  }

  onPaymentReceived(callback: (data: any) => void) {
    if (this.socket) {
      this.socket.on('payment-received', callback);
    }
  }

  off(event: string) {
    if (this.socket) {
      this.socket.off(event);
    }
  }
}

export const socketService = new SocketService();

// ============================================
// 7. HOOK DE AUTENTICACIÓN (React)
// src/hooks/useAuth.ts
// ============================================

import { useState, useEffect } from 'react';
import { authService } from '../services/auth.service';

export const useAuth = () => {
  const [user, setUser] = useState(authService.getCurrentUser());
  const [isAuthenticated, setIsAuthenticated] = useState(authService.isAuthenticated());

  useEffect(() => {
    const checkAuth = async () => {
      if (isAuthenticated) {
        try {
          const userData = await authService.getMe();
          setUser(userData);
        } catch (error) {
          authService.logout();
          setIsAuthenticated(false);
          setUser(null);
        }
      }
    };

    checkAuth();
  }, [isAuthenticated]);

  const login = async (email: string, password: string) => {
    try {
      const data = await authService.login({ email, password });
      setUser(data.user);
      setIsAuthenticated(true);
      return { success: true, data };
    } catch (error: any) {
      return {
        success: false,
        error: error.response?.data?.message || 'Error al iniciar sesión'
      };
    }
  };

  const logout = () => {
    authService.logout();
    setUser(null);
    setIsAuthenticated(false);
  };

  return {
    user,
    isAuthenticated,
    isGerente: user?.role === 'GERENTE',
    login,
    logout
  };
};

// ============================================
// 8. COMPONENTE DE LOGIN (React)
// src/components/Login.tsx
// ============================================

import React, { useState } from 'react';
import { useAuth } from '../hooks/useAuth';
import { useNavigate } from 'react-router-dom';

export const Login: React.FC = () => {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);
  
  const { login } = useAuth();
  const navigate = useNavigate();

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    const result = await login(email, password);
    
    if (result.success) {
      navigate('/dashboard');
    } else {
      setError(result.error || 'Error al iniciar sesión');
    }
    
    setLoading(false);
  };

  return (
    <div className="login-container">
      <h2>Mariscos Castillo POS</h2>
      <form onSubmit={handleSubmit}>
        <input
          type="email"
          placeholder="Email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          required
        />
        <input
          type="password"
          placeholder="Contraseña"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          required
        />
        <button type="submit" disabled={loading}>
          {loading ? 'Cargando...' : 'Iniciar Sesión'}
        </button>
        {error && <p className="error">{error}</p>}
      </form>
    </div>
  );
};

// ============================================
// 9. COMPONENTE DE COCINA CON SOCKET.IO
// src/components/Kitchen.tsx
// ============================================

import React, { useState, useEffect } from 'react';
import { socketService } from '../services/socket.service';
import { orderService } from '../services/order.service';

export const Kitchen: React.FC = () => {
  const [orders, setOrders] = useState<any[]>([]);

  useEffect(() => {
    // Conectar Socket.io
    socketService.connect();
    socketService.joinKitchen();

    // Cargar órdenes iniciales
    loadOrders();

    // Escuchar nuevas órdenes
    socketService.onNewOrder((newOrder) => {
      console.log('🆕 Nueva orden recibida:', newOrder);
      setOrders(prev => [newOrder, ...prev]);
      // Opcional: Reproducir sonido de notificación
      playNotificationSound();
    });

    return () => {
      socketService.off('new-order');
    };
  }, []);

  const loadOrders = async () => {
    try {
      const data = await orderService.getActiveOrders();
      setOrders(data);
    } catch (error) {
      console.error('Error al cargar órdenes:', error);
    }
  };

  const updateOrderStatus = async (orderId: number, status: string) => {
    try {
      await orderService.updateOrderStatus(orderId, status);
      loadOrders();
    } catch (error) {
      console.error('Error al actualizar orden:', error);
    }
  };

  const playNotificationSound = () => {
    const audio = new Audio('/notification.mp3');
    audio.play().catch(e => console.log('No se pudo reproducir sonido'));
  };

  return (
    <div className="kitchen-container">
      <h1>👨‍🍳 Cocina</h1>
      <div className="orders-grid">
        {orders.map(order => (
          <div key={order.id} className="order-card">
            <h3>Mesa {order.table_number}</h3>
            <p>Orden #{order.id}</p>
            <p>Estado: {order.status}</p>
            <div className="actions">
              {order.status === 'PENDING' && (
                <button onClick={() => updateOrderStatus(order.id, 'PREPARING')}>
                  Preparar
                </button>
              )}
              {order.status === 'PREPARING' && (
                <button onClick={() => updateOrderStatus(order.id, 'READY')}>
                  Lista
                </button>
              )}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};

// ============================================
// 10. COMPONENTE PROTEGIDO (Solo GERENTE)
// src/components/ProtectedRoute.tsx
// ============================================

import React from 'react';
import { Navigate } from 'react-router-dom';
import { useAuth } from '../hooks/useAuth';

interface ProtectedRouteProps {
  children: React.ReactNode;
  requiredRole?: 'GERENTE' | 'EMPLEADO';
}

export const ProtectedRoute: React.FC<ProtectedRouteProps> = ({ 
  children, 
  requiredRole 
}) => {
  const { isAuthenticated, user } = useAuth();

  if (!isAuthenticated) {
    return <Navigate to="/login" />;
  }

  if (requiredRole && user?.role !== requiredRole) {
    return <Navigate to="/unauthorized" />;
  }

  return <>{children}</>;
};

// ============================================
// 11. EJEMPLO DE USO EN APP
// src/App.tsx
// ============================================

import React from 'react';
import { BrowserRouter, Routes, Route } from 'react-router-dom';
import { Login } from './components/Login';
import { Kitchen } from './components/Kitchen';
import { ProtectedRoute } from './components/ProtectedRoute';

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<Login />} />
        
        <Route 
          path="/kitchen" 
          element={
            <ProtectedRoute>
              <Kitchen />
            </ProtectedRoute>
          } 
        />
        
        <Route 
          path="/reports" 
          element={
            <ProtectedRoute requiredRole="GERENTE">
              {/* Componente de reportes solo para gerente */}
            </ProtectedRoute>
          } 
        />
      </Routes>
    </BrowserRouter>
  );
}

export default App;

// ============================================
// 12. TIPOS TYPESCRIPT COMPARTIDOS
// src/types/index.ts
// ============================================

export interface User {
  id: number;
  name: string;
  email: string;
  role: 'GERENTE' | 'EMPLEADO';
}

export interface Product {
  id: number;
  name: string;
  description?: string;
  category: string;
  price: number;
  image_url?: string;
  available: boolean;
}

export interface Order {
  id: number;
  table_id: number;
  user_id: number;
  status: 'PENDING' | 'PREPARING' | 'READY' | 'DELIVERED' | 'PAID' | 'CANCELLED';
  total: number;
  notes?: string;
  created_at: string;
}

export interface Table {
  id: number;
  table_number: number;
  capacity: number;
  status: 'AVAILABLE' | 'OCCUPIED' | 'RESERVED';
}

// ============================================
// FIN DE EJEMPLOS DE INTEGRACIÓN
// ============================================
