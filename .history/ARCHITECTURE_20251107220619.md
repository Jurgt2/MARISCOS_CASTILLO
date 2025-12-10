# 🏗️ Arquitectura del Backend - Mariscos Castillo POS

## 📐 Diseño de Alto Nivel

```
┌─────────────────────────────────────────────────────────────┐
│                     FRONTEND (React)                        │
│                  http://localhost:5173                      │
└────────────────┬────────────────────────────────────────────┘
                 │
                 │ HTTP/REST + WebSocket
                 │
┌────────────────▼────────────────────────────────────────────┐
│                 API Gateway (Express)                       │
│                  http://localhost:3000                      │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              Middleware Layer                        │  │
│  │  - CORS                                              │  │
│  │  - JWT Authentication                                │  │
│  │  - Role Authorization                                │  │
│  │  - Request Logging                                   │  │
│  └──────────────────────────────────────────────────────┘  │
└────────────────┬────────────────────────────────────────────┘
                 │
    ┌────────────┼────────────┐
    │            │            │
    ▼            ▼            ▼
┌────────┐  ┌────────┐  ┌──────────┐
│ Routes │  │Socket  │  │Controllers│
└────────┘  └────────┘  └──────────┘
                 │            │
                 └────────────┘
                       │
                ┌──────▼──────┐
                │   Business  │
                │    Logic    │
                └──────┬──────┘
                       │
                ┌──────▼──────┐
                │   Database  │
                │    Layer    │
                │  (MySQL 8)  │
                └─────────────┘
```

## 🔐 Flujo de Autenticación

```
┌─────────┐                    ┌─────────┐
│ Client  │                    │  Server │
└────┬────┘                    └────┬────┘
     │                              │
     │  POST /api/auth/login        │
     │  {email, password}           │
     ├─────────────────────────────>│
     │                              │
     │                         ┌────▼────┐
     │                         │ Verify  │
     │                         │  User   │
     │                         └────┬────┘
     │                              │
     │                         ┌────▼────┐
     │                         │ Bcrypt  │
     │                         │ Compare │
     │                         └────┬────┘
     │                              │
     │                         ┌────▼────┐
     │                         │Generate │
     │                         │  JWT    │
     │                         └────┬────┘
     │                              │
     │  {token, user}               │
     │<─────────────────────────────┤
     │                              │
     │  Subsequent Requests         │
     │  Authorization: Bearer token │
     ├─────────────────────────────>│
     │                              │
     │                         ┌────▼────┐
     │                         │ Verify  │
     │                         │  JWT    │
     │                         └────┬────┘
     │                              │
     │                         ┌────▼────┐
     │                         │ Check   │
     │                         │  Role   │
     │                         └────┬────┘
     │                              │
     │  Response                    │
     │<─────────────────────────────┤
     │                              │
```

## 📦 Flujo de Creación de Orden

```
┌────────┐     ┌──────────┐     ┌──────────┐     ┌──────────┐
│ Client │     │Controller│     │ Database │     │ Socket.io│
└───┬────┘     └────┬─────┘     └────┬─────┘     └────┬─────┘
    │               │                │                 │
    │ POST /orders  │                │                 │
    ├──────────────>│                │                 │
    │               │                │                 │
    │          ┌────▼────┐           │                 │
    │          │ Begin   │           │                 │
    │          │Transaction          │                 │
    │          └────┬────┘           │                 │
    │               │                │                 │
    │               │ INSERT order   │                 │
    │               ├───────────────>│                 │
    │               │                │                 │
    │               │ order_id       │                 │
    │               │<───────────────┤                 │
    │               │                │                 │
    │          ┌────▼────┐           │                 │
    │          │ Process │           │                 │
    │          │  Items  │           │                 │
    │          └────┬────┘           │                 │
    │               │                │                 │
    │               │ INSERT items   │                 │
    │               ├───────────────>│                 │
    │               │                │                 │
    │          ┌────▼────┐           │                 │
    │          │ Explode │           │                 │
    │          │ Recipes │           │                 │
    │          └────┬────┘           │                 │
    │               │                │                 │
    │               │ SELECT recipes │                 │
    │               ├───────────────>│                 │
    │               │                │                 │
    │               │ recipes[]      │                 │
    │               │<───────────────┤                 │
    │               │                │                 │
    │          ┌────▼─────┐          │                 │
    │          │ Update   │          │                 │
    │          │Inventory │          │                 │
    │          └────┬─────┘          │                 │
    │               │                │                 │
    │               │UPDATE stock    │                 │
    │               ├───────────────>│                 │
    │               │                │                 │
    │               │INSERT movements│                 │
    │               ├───────────────>│                 │
    │               │                │                 │
    │          ┌────▼────┐           │                 │
    │          │ Commit  │           │                 │
    │          │Transaction          │                 │
    │          └────┬────┘           │                 │
    │               │                │                 │
    │               │ Emit 'new-order'                 │
    │               ├─────────────────────────────────>│
    │               │                │                 │
    │               │                │            ┌────▼────┐
    │               │                │            │Broadcast│
    │               │                │            │ Kitchen │
    │               │                │            └─────────┘
    │               │                │                 │
    │  {order}      │                │                 │
    │<──────────────┤                │                 │
    │               │                │                 │
```

## 🗄️ Modelo de Datos

### Relaciones Principales

```
users ──┐
        │
        ├──> orders ──┐
        │             │
tables ─┘             ├──> order_items ──> products ──> recipes ──> ingredients
                      │
                      └──> payments
                      
inventory_movements ──> ingredients

cash_cuts ──> users
```

### Cardinalidad

- `users` 1:N `orders` (Un usuario crea muchas órdenes)
- `tables` 1:N `orders` (Una mesa puede tener muchas órdenes)
- `orders` 1:N `order_items` (Una orden tiene muchos items)
- `products` 1:N `order_items` (Un producto puede estar en muchos items)
- `products` 1:N `recipes` (Un producto tiene muchos ingredientes)
- `ingredients` 1:N `recipes` (Un ingrediente está en muchos productos)
- `orders` 1:N `payments` (Una orden puede tener múltiples pagos)

## 🔄 Estados de Orden

```
      ┌─────────┐
      │ PENDING │ ◄── Nueva orden creada
      └────┬────┘
           │
           ▼
    ┌──────────┐
    │PREPARING │ ◄── Cocina comienza preparación
    └────┬─────┘
         │
         ▼
    ┌────────┐
    │ READY  │ ◄── Orden lista para entregar
    └────┬───┘
         │
         ▼
   ┌──────────┐
   │DELIVERED │ ◄── Orden entregada a cliente
   └────┬─────┘
        │
        ▼
    ┌──────┐
    │ PAID │ ◄── Orden pagada
    └──────┘

    ┌───────────┐
    │ CANCELLED │ ◄── Orden cancelada (desde cualquier estado)
    └───────────┘
```

## 🎯 Patrones de Diseño Implementados

### 1. **MVC (Model-View-Controller)**
- **Model**: Tipos TypeScript + SQL Schema
- **View**: JSON API Responses
- **Controller**: Lógica de negocio en controllers/

### 2. **Repository Pattern**
- Pool de conexiones MySQL (`db.ts`)
- Abstracción de acceso a datos

### 3. **Middleware Pattern**
- Autenticación JWT
- Autorización por roles
- Logging de requests

### 4. **Observer Pattern (Socket.io)**
- Eventos de cocina
- Eventos de caja
- Actualizaciones en tiempo real

## 🔒 Seguridad

### Capas de Seguridad

```
┌─────────────────────────────────────────┐
│         1. CORS Protection              │
│   Solo permite origen configurado       │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│    2. JWT Authentication                │
│   Verifica token en cada request        │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│    3. Role-Based Authorization          │
│   Valida permisos según rol             │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│    4. Input Validation                  │
│   Valida datos de entrada               │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────▼───────────────────────┐
│    5. Database Layer                    │
│   Prepared statements (SQL Injection)   │
└─────────────────────────────────────────┘
```

### Hashing de Contraseñas

```typescript
// Bcrypt con salt rounds = 10
password (plain) → bcrypt.hash() → $2b$10$xQZb...
```

### JWT Token Structure

```json
{
  "header": {
    "alg": "HS256",
    "typ": "JWT"
  },
  "payload": {
    "id": 1,
    "email": "gerente@castillo.com",
    "role": "GERENTE",
    "iat": 1699999999,
    "exp": 1700086399
  },
  "signature": "..."
}
```

## 📊 Performance

### Pool de Conexiones MySQL

```typescript
{
  connectionLimit: 10,  // Máximo 10 conexiones simultáneas
  queueLimit: 0,        // Sin límite de cola
  enableKeepAlive: true // Keep-alive habilitado
}
```

### Transacciones

Operaciones críticas usan transacciones:
- ✅ Crear orden (orden + items + inventario)
- ✅ Pagar orden (pago + actualizar orden + liberar mesa)
- ✅ Movimiento de inventario (registro + actualizar stock)

## 🔌 WebSocket Architecture

```
Socket.io Server
    │
    ├─── Room: 'kitchen'
    │     └─── Event: 'new-order'
    │
    └─── Room: 'cashier'
          ├─── Event: 'order-ready'
          └─── Event: 'payment-received'
```

## 📈 Escalabilidad

### Consideraciones Futuras

1. **Caché con Redis**
   - Productos frecuentemente consultados
   - Menú del día
   - Estadísticas del dashboard

2. **Load Balancer**
   - Múltiples instancias del servidor
   - Nginx como reverse proxy

3. **Microservicios**
   - Servicio de Órdenes
   - Servicio de Inventario
   - Servicio de Reportes

4. **Message Queue**
   - RabbitMQ para procesamiento asíncrono
   - Notificaciones por email/SMS

## 🧪 Testing Strategy

```
┌─────────────────────────────────────┐
│        Unit Tests (70%)             │
│  - Controllers                      │
│  - Middleware                       │
│  - Utilities                        │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│    Integration Tests (20%)          │
│  - API Endpoints                    │
│  - Database operations              │
└─────────────────────────────────────┘

┌─────────────────────────────────────┐
│      E2E Tests (10%)                │
│  - Complete user flows              │
│  - Socket.io events                 │
└─────────────────────────────────────┘
```

## 📋 Checklist de Producción

- [ ] Cambiar JWT_SECRET a valor seguro
- [ ] Configurar SSL/TLS (HTTPS)
- [ ] Implementar rate limiting
- [ ] Configurar logs persistentes
- [ ] Backups automáticos de BD
- [ ] Monitoreo (PM2, New Relic)
- [ ] Variables de entorno seguras
- [ ] Documentación API actualizada
- [ ] Health check endpoints
- [ ] Error tracking (Sentry)

## 📚 Stack Tecnológico

| Capa | Tecnología | Versión |
|------|-----------|---------|
| Runtime | Node.js | 20+ |
| Framework | Express | 4.18 |
| Lenguaje | TypeScript | 5.3 |
| Base de Datos | MySQL | 8.0 |
| WebSocket | Socket.io | 4.6 |
| Autenticación | JWT | 9.0 |
| Encriptación | Bcrypt | 5.1 |
| CORS | cors | 2.8 |

## 🎯 Principios SOLID Aplicados

- **S** - Single Responsibility: Cada controlador tiene una responsabilidad única
- **O** - Open/Closed: Extensible vía middleware sin modificar código existente
- **L** - Liskov Substitution: Interfaces consistentes en todos los controladores
- **I** - Interface Segregation: Middleware modulares y específicos
- **D** - Dependency Inversion: Pool de BD como abstracción de datos

---

**Arquitectura diseñada para**: 
- ✅ Escalabilidad horizontal
- ✅ Mantenibilidad
- ✅ Seguridad
- ✅ Performance
- ✅ Tiempo real
