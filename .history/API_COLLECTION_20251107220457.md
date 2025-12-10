# API Collection - Mariscos Castillo POS

## Variables Globales
```
BASE_URL=http://localhost:3000
TOKEN=<tu_token_jwt>
```

---

## 🔐 AUTENTICACIÓN

### Login
```http
POST {{BASE_URL}}/api/auth/login
Content-Type: application/json

{
  "email": "gerente@castillo.com",
  "password": "castillo123"
}
```

### Get Current User
```http
GET {{BASE_URL}}/api/auth/me
Authorization: Bearer {{TOKEN}}
```

---

## 🪑 MESAS

### Listar Mesas
```http
GET {{BASE_URL}}/api/tables
Authorization: Bearer {{TOKEN}}
```

### Crear Mesa (GERENTE)
```http
POST {{BASE_URL}}/api/tables
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "table_number": 11,
  "capacity": 6
}
```

### Actualizar Mesa
```http
PUT {{BASE_URL}}/api/tables/1
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "status": "AVAILABLE"
}
```

---

## 📋 ÓRDENES

### Crear Orden
```http
POST {{BASE_URL}}/api/orders
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "table_id": 1,
  "items": [
    {
      "product_id": 16,
      "quantity": 2,
      "notes": "Sin cebolla"
    },
    {
      "product_id": 17,
      "quantity": 1,
      "notes": "Extra picante"
    }
  ],
  "notes": "Urgente"
}
```

### Listar Órdenes Activas
```http
GET {{BASE_URL}}/api/orders/active
Authorization: Bearer {{TOKEN}}
```

### Actualizar Estado de Orden
```http
PUT {{BASE_URL}}/api/orders/1/status
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "status": "PREPARING"
}
```

**Estados válidos:** PENDING, PREPARING, READY, DELIVERED, PAID, CANCELLED

### Pagar Orden
```http
PUT {{BASE_URL}}/api/orders/1/pay
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "payment_method": "CASH",
  "amount_paid": 1000
}
```

**Métodos de pago:** CASH, CARD, TRANSFER

---

## 🍤 PRODUCTOS

### Listar Todos los Productos
```http
GET {{BASE_URL}}/api/products
Authorization: Bearer {{TOKEN}}
```

### Filtrar por Categoría
```http
GET {{BASE_URL}}/api/products?category=CAMARONES
Authorization: Bearer {{TOKEN}}
```

**Categorías disponibles:**
- MOLCAJETES
- PARRILLADAS
- CAMARONES
- PESCADOS
- TORRES
- CEVICHES
- CALDOS
- SOPAS
- BEBIDAS

### Ver Receta de Producto
```http
GET {{BASE_URL}}/api/products/1/recipe
Authorization: Bearer {{TOKEN}}
```

---

## 📦 INVENTARIO (Solo GERENTE)

### Ver Inventario Completo
```http
GET {{BASE_URL}}/api/inventory
Authorization: Bearer {{TOKEN}}
```

### Registrar Entrada de Inventario
```http
POST {{BASE_URL}}/api/inventory/movement
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "ingredient_id": 1,
  "movement_type": "IN",
  "quantity": 50,
  "cost": 9000,
  "reason": "Compra semanal de camarón mediano"
}
```

### Registrar Salida de Inventario
```http
POST {{BASE_URL}}/api/inventory/movement
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "ingredient_id": 1,
  "movement_type": "OUT",
  "quantity": 5,
  "cost": 0,
  "reason": "Merma por caducidad"
}
```

### Ajuste de Inventario
```http
POST {{BASE_URL}}/api/inventory/movement
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "ingredient_id": 1,
  "movement_type": "ADJUSTMENT",
  "quantity": 100,
  "cost": 0,
  "reason": "Ajuste por inventario físico"
}
```

**Tipos de movimiento:**
- IN: Entrada (compra)
- OUT: Salida (merma, desperdicio)
- ADJUSTMENT: Ajuste (el quantity se convierte en el nuevo stock)

### Reporte de Movimientos
```http
GET {{BASE_URL}}/api/inventory/report?start_date=2025-01-01&end_date=2025-12-31
Authorization: Bearer {{TOKEN}}
```

---

## 💰 CORTE DE CAJA

### Abrir Corte de Caja
```http
POST {{BASE_URL}}/api/cashcut
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "opening_amount": 1000,
  "notes": "Turno matutino"
}
```

### Ver Corte Actual
```http
GET {{BASE_URL}}/api/cashcut/today
Authorization: Bearer {{TOKEN}}
```

### Cerrar Corte de Caja
```http
PUT {{BASE_URL}}/api/cashcut/1/close
Authorization: Bearer {{TOKEN}}
Content-Type: application/json

{
  "closing_amount": 15000,
  "notes": "Cierre sin novedades"
}
```

---

## 📊 REPORTES (Solo GERENTE)

### Reporte de Ventas
```http
GET {{BASE_URL}}/api/reports/sales?start_date=2025-11-01&end_date=2025-11-30&group_by=day
Authorization: Bearer {{TOKEN}}
```

**Parámetros opcionales:**
- start_date: Fecha inicio (YYYY-MM-DD)
- end_date: Fecha fin (YYYY-MM-DD)
- group_by: day | month

### Productos Más Vendidos
```http
GET {{BASE_URL}}/api/reports/top-products?start_date=2025-11-01&end_date=2025-11-30&limit=20
Authorization: Bearer {{TOKEN}}
```

**Parámetros opcionales:**
- start_date: Fecha inicio
- end_date: Fecha fin
- limit: Número de productos (default: 20)

### Estadísticas del Dashboard
```http
GET {{BASE_URL}}/api/reports/dashboard
Authorization: Bearer {{TOKEN}}
```

Retorna:
- Ventas de hoy
- Órdenes activas
- Mesas ocupadas
- Ingredientes bajos en stock

---

## 🔌 Socket.io

### Conectar al servidor

```javascript
import io from 'socket.io-client';

const socket = io('http://localhost:3000');

// Unirse a sala de cocina
socket.emit('join-kitchen');

// Unirse a sala de caja
socket.emit('join-cashier');

// Escuchar eventos
socket.on('new-order', (order) => {
  console.log('Nueva orden recibida:', order);
});

socket.on('order-ready', (order) => {
  console.log('Orden lista:', order);
});

socket.on('payment-received', (data) => {
  console.log('Pago recibido:', data);
});
```

### Eventos disponibles:

| Evento | Sala | Descripción |
|--------|------|-------------|
| `new-order` | kitchen | Se emite cuando se crea una nueva orden |
| `order-ready` | cashier | Se emite cuando una orden cambia a estado READY |
| `payment-received` | cashier | Se emite cuando se registra un pago |

---

## 🧪 Flujo Completo de Ejemplo

### 1. Login
```http
POST /api/auth/login
{"email": "mesero1@castillo.com", "password": "castillo123"}
```

### 2. Ver Mesas Disponibles
```http
GET /api/tables
```

### 3. Ver Productos
```http
GET /api/products?category=CAMARONES
```

### 4. Crear Orden
```http
POST /api/orders
{
  "table_id": 2,
  "items": [
    {"product_id": 16, "quantity": 2},
    {"product_id": 68, "quantity": 2}
  ]
}
```

### 5. Actualizar Estado (Cocina)
```http
PUT /api/orders/2/status
{"status": "PREPARING"}
```

### 6. Marcar como Lista
```http
PUT /api/orders/2/status
{"status": "READY"}
```

### 7. Entregar
```http
PUT /api/orders/2/status
{"status": "DELIVERED"}
```

### 8. Cobrar
```http
PUT /api/orders/2/pay
{
  "payment_method": "CARD",
  "amount_paid": 870
}
```

---

## ❌ Códigos de Error

| Código | Descripción |
|--------|-------------|
| 400 | Bad Request - Datos inválidos |
| 401 | Unauthorized - Token inválido o expirado |
| 403 | Forbidden - Sin permisos para esta acción |
| 404 | Not Found - Recurso no encontrado |
| 500 | Internal Server Error - Error del servidor |

---

## 📝 Notas

- Todas las rutas (excepto `/api/auth/login`) requieren token JWT
- Los timestamps se retornan en formato ISO 8601
- Los decimales usan punto (.) como separador
- Las fechas se envían en formato YYYY-MM-DD
- Los endpoints de GERENTE solo son accesibles con rol GERENTE
