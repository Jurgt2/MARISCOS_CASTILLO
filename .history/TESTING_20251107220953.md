# 🧪 Script de Prueba - Mariscos Castillo POS Backend

## Pruebas Rápidas con cURL

### ⚠️ IMPORTANTE
Antes de ejecutar estos comandos:
1. Asegúrate que el servidor esté corriendo: `npm run dev:server`
2. La base de datos debe estar creada e inicializada
3. Reemplaza `YOUR_TOKEN` con el token real del login

---

## 1️⃣ TEST: Health Check

```bash
curl http://localhost:3000/health
```

**Respuesta esperada:**
```json
{"status":"ok","message":"Mariscos Castillo POS Backend funcionando"}
```

---

## 2️⃣ TEST: Login (Gerente)

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "gerente@castillo.com",
    "password": "castillo123"
  }'
```

**Respuesta esperada:**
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

**💾 Guarda el token para los siguientes tests:**
```bash
export TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

---

## 3️⃣ TEST: Get Current User

```bash
curl http://localhost:3000/api/auth/me \
  -H "Authorization: Bearer $TOKEN"
```

**Respuesta esperada:**
```json
{
  "id": 1,
  "name": "Gerente Castillo",
  "email": "gerente@castillo.com",
  "role": "GERENTE"
}
```

---

## 4️⃣ TEST: Listar Mesas

```bash
curl http://localhost:3000/api/tables \
  -H "Authorization: Bearer $TOKEN"
```

**Respuesta esperada:** Array con 10 mesas
```json
[
  {
    "id": 1,
    "table_number": 1,
    "capacity": 4,
    "status": "AVAILABLE",
    "current_order_id": null
  },
  ...
]
```

---

## 5️⃣ TEST: Listar Productos

```bash
curl http://localhost:3000/api/products \
  -H "Authorization: Bearer $TOKEN"
```

**Respuesta esperada:** Array con 80 productos

---

## 6️⃣ TEST: Filtrar Productos por Categoría

```bash
curl "http://localhost:3000/api/products?category=CAMARONES" \
  -H "Authorization: Bearer $TOKEN"
```

**Respuesta esperada:** Array con 20 productos de camarones

---

## 7️⃣ TEST: Crear Orden

```bash
curl -X POST http://localhost:3000/api/orders \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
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
    "notes": "Urgente"
  }'
```

**Respuesta esperada:** Orden creada con items

---

## 8️⃣ TEST: Ver Órdenes Activas

```bash
curl http://localhost:3000/api/orders/active \
  -H "Authorization: Bearer $TOKEN"
```

---

## 9️⃣ TEST: Actualizar Estado de Orden

```bash
curl -X PUT http://localhost:3000/api/orders/1/status \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"status": "PREPARING"}'
```

---

## 🔟 TEST: Pagar Orden

```bash
curl -X PUT http://localhost:3000/api/orders/1/pay \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "payment_method": "CASH",
    "amount_paid": 1000
  }'
```

---

## 1️⃣1️⃣ TEST: Ver Inventario (Solo GERENTE)

```bash
curl http://localhost:3000/api/inventory \
  -H "Authorization: Bearer $TOKEN"
```

**Respuesta esperada:** Array con 30 ingredientes

---

## 1️⃣2️⃣ TEST: Registrar Entrada de Inventario

```bash
curl -X POST http://localhost:3000/api/inventory/movement \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "ingredient_id": 1,
    "movement_type": "IN",
    "quantity": 50,
    "cost": 9000,
    "reason": "Compra semanal de camarón"
  }'
```

---

## 1️⃣3️⃣ TEST: Abrir Corte de Caja

```bash
curl -X POST http://localhost:3000/api/cashcut \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "opening_amount": 1000,
    "notes": "Turno matutino"
  }'
```

---

## 1️⃣4️⃣ TEST: Ver Corte Actual

```bash
curl http://localhost:3000/api/cashcut/today \
  -H "Authorization: Bearer $TOKEN"
```

---

## 1️⃣5️⃣ TEST: Reporte de Ventas (Solo GERENTE)

```bash
curl "http://localhost:3000/api/reports/sales?start_date=2025-01-01&end_date=2025-12-31&group_by=day" \
  -H "Authorization: Bearer $TOKEN"
```

---

## 1️⃣6️⃣ TEST: Top Productos (Solo GERENTE)

```bash
curl "http://localhost:3000/api/reports/top-products?limit=10" \
  -H "Authorization: Bearer $TOKEN"
```

---

## 1️⃣7️⃣ TEST: Dashboard Stats

```bash
curl http://localhost:3000/api/reports/dashboard \
  -H "Authorization: Bearer $TOKEN"
```

**Respuesta esperada:**
```json
{
  "today_sales": 0,
  "today_orders": 0,
  "active_orders": 0,
  "occupied_tables": 0,
  "low_stock_ingredients": 0
}
```

---

## 🧪 Script Completo de Prueba Automatizado

Guarda este script como `test-api.sh`:

```bash
#!/bin/bash

BASE_URL="http://localhost:3000"
echo "🧪 Iniciando pruebas de API..."
echo ""

# 1. Health Check
echo "1️⃣ Testing Health Check..."
curl -s $BASE_URL/health | jq '.'
echo ""

# 2. Login
echo "2️⃣ Testing Login..."
LOGIN_RESPONSE=$(curl -s -X POST $BASE_URL/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"gerente@castillo.com","password":"castillo123"}')

TOKEN=$(echo $LOGIN_RESPONSE | jq -r '.token')
echo "Token obtenido: ${TOKEN:0:50}..."
echo ""

# 3. Get Me
echo "3️⃣ Testing Get Current User..."
curl -s $BASE_URL/api/auth/me \
  -H "Authorization: Bearer $TOKEN" | jq '.'
echo ""

# 4. List Tables
echo "4️⃣ Testing List Tables..."
curl -s $BASE_URL/api/tables \
  -H "Authorization: Bearer $TOKEN" | jq 'length'
echo " mesas encontradas"
echo ""

# 5. List Products
echo "5️⃣ Testing List Products..."
PRODUCTS_COUNT=$(curl -s $BASE_URL/api/products \
  -H "Authorization: Bearer $TOKEN" | jq 'length')
echo "$PRODUCTS_COUNT productos encontrados"
echo ""

# 6. Dashboard Stats
echo "6️⃣ Testing Dashboard Stats..."
curl -s $BASE_URL/api/reports/dashboard \
  -H "Authorization: Bearer $TOKEN" | jq '.'
echo ""

echo "✅ Pruebas completadas!"
```

**Ejecutar:**
```bash
chmod +x test-api.sh
./test-api.sh
```

---

## 🔍 Verificar en MySQL

```sql
USE mariscos_castillo_db;

-- Ver todos los productos
SELECT COUNT(*) as total_productos FROM products;

-- Ver productos por categoría
SELECT category, COUNT(*) as total 
FROM products 
GROUP BY category;

-- Ver usuarios
SELECT id, name, email, role FROM users;

-- Ver mesas disponibles
SELECT * FROM tables WHERE status = 'AVAILABLE';

-- Ver ingredientes con stock bajo
SELECT * FROM v_low_stock_ingredients;

-- Ver órdenes de hoy
SELECT * FROM orders WHERE DATE(created_at) = CURDATE();
```

---

## 🎯 Checklist de Verificación

- [ ] Servidor corriendo en puerto 3000
- [ ] Health check responde OK
- [ ] Login funciona y retorna token
- [ ] Token se puede usar en otros endpoints
- [ ] Se pueden listar mesas (10 mesas)
- [ ] Se pueden listar productos (80 productos)
- [ ] Se puede crear una orden
- [ ] Socket.io se conecta
- [ ] Roles funcionan (GERENTE vs EMPLEADO)
- [ ] Inventario se descuenta al crear orden
- [ ] Base de datos tiene todos los datos

---

## ❌ Troubleshooting

### Error de conexión rechazada
```bash
curl: (7) Failed to connect to localhost port 3000: Connection refused
```
**Solución:** El servidor no está corriendo. Ejecuta `npm run dev:server`

### Error 401 Unauthorized
```bash
{"message":"Token no proporcionado"}
```
**Solución:** Asegúrate de incluir el header Authorization con el token

### Error 403 Forbidden
```bash
{"message":"No tienes permisos para esta acción"}
```
**Solución:** Ese endpoint requiere rol GERENTE. Usa gerente@castillo.com

### Error 500 Internal Server Error
**Solución:** Revisa los logs del servidor en la terminal

---

## 📊 Resultados Esperados

Al finalizar todas las pruebas deberías tener:
- ✅ Login exitoso con token JWT
- ✅ 10 mesas listadas
- ✅ 80 productos listados
- ✅ Al menos 1 orden creada
- ✅ Inventario descontado automáticamente
- ✅ Reportes funcionando

**¡Todas las pruebas deberían pasar! ✅**
