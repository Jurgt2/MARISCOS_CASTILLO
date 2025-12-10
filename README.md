# 🌮 MARISCOS CASTILLO POS - Backend

Backend completo para sistema POS de restaurante de mariscos con Node.js, Express, TypeScript, MySQL y Socket.io.

> 💡 **¿Primera vez aquí?** Lee [RESUMEN.md](./RESUMEN.md) para una vista general ejecutiva del proyecto.

## 🚀 Características

- ✅ API RESTful con Express + TypeScript
- ✅ Base de datos MySQL 8.0 con 12 tablas
- ✅ Autenticación JWT con 2 roles (GERENTE, EMPLEADO)
- ✅ Socket.io para actualizaciones en tiempo real
- ✅ 80 productos reales de mariscos precargados
- ✅ Sistema de recetas e inventario automático
- ✅ Cortes de caja y reportes de ventas
- ✅ CORS habilitado para frontend React

## 📋 Requisitos

- Node.js 20+
- MySQL 8.0+
- npm o yarn

## 🛠️ Instalación

### 1. Clonar o crear el proyecto

```bash
cd mariscos-castillo-pos-backend
```

### 2. Instalar dependencias

```bash
npm install
```

### 3. Configurar variables de entorno

Copia el archivo `.env.example` a `.env` y configura tus credenciales:

```bash
cp .env.example .env
```

Edita el archivo `.env`:

```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=tu_password_mysql
DB_NAME=mariscos_castillo_db

JWT_SECRET=mariscos_castillo_super_secret_key_2025
JWT_EXPIRES_IN=24h

PORT=3000
NODE_ENV=development

CORS_ORIGIN=http://localhost:5173
```

### 4. Crear la base de datos

Ejecuta el script SQL completo:

```bash
mysql -u root -p < database/castillo_db.sql
```

O desde MySQL Workbench/phpMyAdmin, importa el archivo `database/castillo_db.sql`

### 5. Iniciar el servidor

```bash
npm run dev:server
```

El servidor estará corriendo en: **http://localhost:3000**

## 📁 Estructura del Proyecto

```
mariscos-castillo-pos-backend/
├── src/
│   ├── config/
│   │   └── db.ts                 # Conexión a MySQL
│   ├── controllers/
│   │   ├── auth.controller.ts    # Login y autenticación
│   │   ├── table.controller.ts   # Gestión de mesas
│   │   ├── order.controller.ts   # Órdenes y pagos
│   │   ├── product.controller.ts # Productos y recetas
│   │   ├── inventory.controller.ts # Inventario
│   │   ├── cashcut.controller.ts # Cortes de caja
│   │   └── report.controller.ts  # Reportes y estadísticas
│   ├── middleware/
│   │   └── auth.middleware.ts    # JWT y roles
│   ├── routes/
│   │   ├── auth.routes.ts
│   │   ├── table.routes.ts
│   │   ├── order.routes.ts
│   │   ├── product.routes.ts
│   │   ├── inventory.routes.ts
│   │   ├── cashcut.routes.ts
│   │   └── report.routes.ts
│   ├── types/
│   │   └── index.ts              # Tipos TypeScript
│   └── server.ts                 # Servidor principal
├── database/
│   └── castillo_db.sql           # Script SQL completo
├── .env                          # Variables de entorno
├── .env.example                  # Ejemplo de variables
├── package.json
├── tsconfig.json
└── README.md
```

## 🔐 Autenticación

### Login

**POST** `/api/auth/login`

```json
{
  "email": "gerente@castillo.com",
  "password": "castillo123"
}
```

**Respuesta:**

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "name": "Gerente Castillo",
    "email": "gerente@castillo.com",
    "role": "GERENTE"
  }
}
```

### Usuarios Precargados

| Email | Password | Rol |
|-------|----------|-----|
| gerente@castillo.com | castillo123 | GERENTE |
| mesero1@castillo.com | castillo123 | EMPLEADO |
| mesera2@castillo.com | castillo123 | EMPLEADO |
| chef@castillo.com | castillo123 | EMPLEADO |

## 📡 API Endpoints

Todas las rutas (excepto `/api/auth/login`) requieren token JWT en el header:

```
Authorization: Bearer <token>
```

### Autenticación

- `POST /api/auth/login` - Iniciar sesión
- `GET /api/auth/me` - Obtener usuario actual

### Mesas

- `GET /api/tables` - Listar todas las mesas
- `POST /api/tables` - Crear mesa (solo GERENTE)
- `PUT /api/tables/:id` - Actualizar mesa

### Órdenes

- `POST /api/orders` - Crear orden
- `GET /api/orders/active` - Órdenes activas
- `PUT /api/orders/:id/status` - Actualizar estado
- `PUT /api/orders/:id/pay` - Pagar orden

### Productos

- `GET /api/products` - Listar productos (query: ?category=CAMARONES)
- `GET /api/products/:id/recipe` - Ver receta de producto

### Inventario (solo GERENTE)

- `GET /api/inventory` - Ver inventario completo
- `POST /api/inventory/movement` - Registrar movimiento
- `GET /api/inventory/report` - Reporte de movimientos

### Corte de Caja

- `POST /api/cashcut` - Abrir corte de caja
- `GET /api/cashcut/today` - Corte actual
- `PUT /api/cashcut/:id/close` - Cerrar corte

### Reportes (solo GERENTE)

- `GET /api/reports/sales` - Reporte de ventas
- `GET /api/reports/top-products` - Productos más vendidos
- `GET /api/reports/dashboard` - Estadísticas generales

## 🔌 Socket.io Events

### Eventos emitidos por el servidor:

| Evento | Descripción | Sala |
|--------|-------------|------|
| `new-order` | Nueva orden creada | kitchen |
| `order-ready` | Orden lista | cashier |
| `payment-received` | Pago recibido | cashier |

### Conectar desde el cliente:

```javascript
import io from 'socket.io-client';

const socket = io('http://localhost:3000');

// Unirse a sala de cocina
socket.emit('join-kitchen');

// Escuchar nuevas órdenes
socket.on('new-order', (order) => {
  console.log('Nueva orden:', order);
});
```

## 💾 Base de Datos

### Tablas (12 totales):

1. **users** - Usuarios del sistema
2. **tables** - Mesas del restaurante
3. **products** - Menú (80 productos)
4. **orders** - Órdenes
5. **order_items** - Items de cada orden
6. **ingredients** - Ingredientes (30 ingredientes)
7. **recipes** - Recetas de productos
8. **inventory_movements** - Movimientos de inventario
9. **payments** - Pagos
10. **invoices** - Facturas
11. **cash_cuts** - Cortes de caja
12. **loyalty_points** - Puntos de lealtad

### Categorías de Productos:

- **MOLCAJETES** (15 productos)
- **PARRILLADAS** 
- **CAMARONES** (20 productos)
- **PESCADOS** (15 productos)
- **TORRES** 
- **CEVICHES** (15 productos)
- **CALDOS** (8 productos)
- **BEBIDAS** (7 productos)

## 🧪 Ejemplos de Uso

### Crear una orden

```bash
POST /api/orders
Authorization: Bearer <token>

{
  "table_id": 1,
  "items": [
    {
      "product_id": 16,
      "quantity": 2,
      "notes": "Sin cebolla"
    },
    {
      "product_id": 68,
      "quantity": 2
    }
  ],
  "notes": "Cliente alérgico al camarón"
}
```

### Registrar entrada de inventario

```bash
POST /api/inventory/movement
Authorization: Bearer <token>

{
  "ingredient_id": 1,
  "movement_type": "IN",
  "quantity": 50,
  "cost": 9000,
  "reason": "Compra semanal de camarón"
}
```

### Pagar orden

```bash
PUT /api/orders/1/pay
Authorization: Bearer <token>

{
  "payment_method": "CASH",
  "amount_paid": 1000
}
```

## 🔥 Características Especiales

### 1. Explosión Automática de Recetas

Cuando se crea una orden, el sistema:
- ✅ Busca la receta de cada producto
- ✅ Descuenta automáticamente del inventario
- ✅ Registra el movimiento en `inventory_movements`

### 2. Sistema de Roles

**GERENTE:**
- Acceso completo
- Ver inventarios y reportes
- Crear mesas
- Ver todos los reportes financieros

**EMPLEADO:**
- Crear órdenes
- Ver mesas
- Actualizar estado de órdenes
- Cobrar órdenes

### 3. Tiempo Real

Socket.io notifica instantáneamente:
- 👨‍🍳 Cocina recibe nuevas órdenes
- 💰 Caja recibe notificación de órdenes listas
- 📊 Dashboard se actualiza con pagos recibidos

## 📊 Scripts Disponibles

```bash
# Desarrollo con hot-reload
npm run dev:server

# Compilar TypeScript
npm run build

# Producción
npm start

# Inicializar base de datos
npm run db:init
```

## 🐛 Troubleshooting

### Error de conexión a MySQL

```
❌ Error al conectar a MySQL
```

**Solución:**
- Verifica que MySQL esté corriendo
- Revisa las credenciales en `.env`
- Asegúrate que la base de datos existe

### Error de TypeScript

```
Cannot find module 'express'
```

**Solución:**

```bash
npm install
```

### Puerto en uso

```
Error: listen EADDRINUSE: address already in use :::3000
```

**Solución:**
- Cambia el puerto en `.env`
- O mata el proceso: `lsof -ti:3000 | xargs kill`

## 🚀 Despliegue

### Variables de entorno para producción:

```env
NODE_ENV=production
PORT=3000
DB_HOST=tu_host_produccion
DB_USER=tu_usuario
DB_PASSWORD=tu_password_seguro
JWT_SECRET=un_secreto_muy_seguro_y_largo
CORS_ORIGIN=https://tu-frontend.com
```

## 📝 Notas Importantes

- ⚠️ Cambia el `JWT_SECRET` en producción
- ⚠️ Usa contraseñas seguras para MySQL
- ⚠️ Configura CORS solo para tu dominio frontend
- ⚠️ Implementa HTTPS en producción
- ⚠️ Usa variables de entorno seguras

## 🤝 Integración con Frontend

Este backend está diseñado para trabajar con un frontend React en `http://localhost:5173`

Ejemplo de configuración en React:

```javascript
// api.ts
import axios from 'axios';

const api = axios.create({
  baseURL: 'http://localhost:3000/api',
});

// Interceptor para agregar token
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

export default api;
```

## 📄 Licencia

MIT

## 👨‍💻 Autor

Mariscos Castillo - Sistema POS 2025

---

**¡Backend listo para producción! 🎉**

Para cualquier duda o mejora, revisa la documentación de cada controlador en `/src/controllers/`
