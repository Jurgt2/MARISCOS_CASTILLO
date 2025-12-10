import express, { Application, Request, Response } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import { createServer } from 'http';
import { Server } from 'socket.io';
import { testConnection } from './config/db';

// Importar rutas
import authRoutes from './routes/auth.routes';
import tableRoutes from './routes/table.routes';
import orderRoutes from './routes/order.routes';
import productRoutes from './routes/product.routes';
import inventoryRoutes from './routes/inventory.routes';
import cashCutRoutes from './routes/cashcut.routes';
import reportRoutes from './routes/report.routes';

dotenv.config();

// Crear app Express
const app: Application = express();
const httpServer = createServer(app);

// Configurar Socket.io
export const io = new Server(httpServer, {
  cors: {
    origin: process.env.CORS_ORIGIN || 'http://localhost:5173',
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
    credentials: true
  }
});

// Middleware
app.use(cors({
  origin: process.env.CORS_ORIGIN || 'http://localhost:5173',
  credentials: true
}));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Logger básico
app.use((req: Request, res: Response, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.path}`);
  next();
});

// Rutas
app.use('/api/auth', authRoutes);
app.use('/api/tables', tableRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/products', productRoutes);
app.use('/api/inventory', inventoryRoutes);
app.use('/api/cashcut', cashCutRoutes);
app.use('/api/reports', reportRoutes);

// Ruta de health check
app.get('/health', (req: Request, res: Response) => {
  res.json({ status: 'ok', message: 'Mariscos Castillo POS Backend funcionando' });
});

// Ruta 404
app.use((req: Request, res: Response) => {
  res.status(404).json({ message: 'Ruta no encontrada' });
});

// Socket.io - Manejo de conexiones
io.on('connection', (socket) => {
  console.log('🔌 Cliente conectado:', socket.id);

  socket.on('join-kitchen', () => {
    socket.join('kitchen');
    console.log('👨‍🍳 Cliente unido a cocina');
  });

  socket.on('join-cashier', () => {
    socket.join('cashier');
    console.log('💰 Cliente unido a caja');
  });

  socket.on('disconnect', () => {
    console.log('🔌 Cliente desconectado:', socket.id);
  });
});

// Iniciar servidor
const PORT = process.env.PORT || 3000;

const startServer = async () => {
  try {
    // Verificar conexión a BD
    const connected = await testConnection();
    if (!connected) {
      console.error('No se pudo conectar a la base de datos');
      process.exit(1);
    }

    // Iniciar servidor
    httpServer.listen(PORT, () => {
      console.log('=================================================');
      console.log('🌮 MARISCOS CASTILLO POS - Backend');
      console.log('=================================================');
      console.log(`🚀 Servidor Express corriendo en puerto ${PORT}`);
      console.log(`🔌 Socket.io disponible en puerto ${PORT}`);
      console.log(`🌐 CORS habilitado para: ${process.env.CORS_ORIGIN}`);
      console.log(`📊 Base de datos: ${process.env.DB_NAME}`);
      console.log('=================================================');
    });
  } catch (error) {
    console.error('Error al iniciar el servidor:', error);
    process.exit(1);
  }
};

startServer();

export default app;
