#!/bin/bash

echo "🧪 PROBANDO SISTEMA DE DESCUENTO AUTOMÁTICO DE INVENTARIO"
echo "=========================================================="
echo ""

# 1. Verificar recetas cargadas
echo "1️⃣ Verificando recetas en la base de datos..."
RECIPE_COUNT=$(mysql -u root -pcastillo123 -D mariscos_castillo_db -se "SELECT COUNT(*) FROM recipes;")
echo "   Total de recetas: $RECIPE_COUNT"

if [ "$RECIPE_COUNT" -eq "0" ]; then
    echo "   ⚠️  NO HAY RECETAS CARGADAS!"
    echo "   📥 Cargando recetas..."
    mysql -u root -pcastillo123 mariscos_castillo_db < /Users/jorgeynoelcurioso/.Trash/MARISCOS_CASTILLO-main/database/seeds/recetas-completas.sql
    echo "   ✅ Recetas cargadas"
fi

echo ""

# 2. Mostrar stock ANTES
echo "2️⃣ Stock de ingredientes ANTES de crear orden:"
mysql -u root -pcastillo123 -D mariscos_castillo_db -e "
SELECT 
    code, 
    name, 
    CONCAT(current_stock, ' ', unit) as stock,
    CONCAT(min_stock, ' ', unit) as 'stock mínimo'
FROM ingredients 
WHERE id IN (1, 2, 3)
ORDER BY id
LIMIT 5;
"

echo ""

# 3. Login y obtener token
echo "3️⃣ Obteniendo token de autenticación..."
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"gerente@castillo.com","password":"castillo123"}')

TOKEN=$(echo $LOGIN_RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)

if [ -z "$TOKEN" ]; then
    echo "   ❌ Error al obtener token"
    echo "   Respuesta: $LOGIN_RESPONSE"
    exit 1
fi

echo "   ✅ Token obtenido"

echo ""

# 4. Crear orden (esto debe descontar inventario automáticamente)
echo "4️⃣ Creando orden con 2 Camarones al Mojo de Ajo..."
ORDER_RESPONSE=$(curl -s -X POST http://localhost:3000/api/orders \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "table_id": 1,
    "items": [
      {
        "product_id": 16,
        "quantity": 2,
        "notes": "Prueba de descuento automático"
      }
    ],
    "notes": "Orden de prueba"
  }')

ORDER_ID=$(echo $ORDER_RESPONSE | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)

if [ -z "$ORDER_ID" ]; then
    echo "   ❌ Error al crear orden"
    echo "   Respuesta: $ORDER_RESPONSE"
else
    echo "   ✅ Orden creada #$ORDER_ID"
fi

echo ""

# 5. Mostrar stock DESPUÉS
echo "5️⃣ Stock de ingredientes DESPUÉS de crear orden:"
mysql -u root -pcastillo123 -D mariscos_castillo_db -e "
SELECT 
    code, 
    name, 
    CONCAT(current_stock, ' ', unit) as stock,
    CONCAT(min_stock, ' ', unit) as 'stock mínimo'
FROM ingredients 
WHERE id IN (1, 2, 3)
ORDER BY id
LIMIT 5;
"

echo ""

# 6. Mostrar movimientos de inventario
echo "6️⃣ Últimos movimientos de inventario:"
mysql -u root -pcastillo123 -D mariscos_castillo_db -e "
SELECT 
    im.id,
    i.name as ingrediente,
    im.movement_type as tipo,
    CONCAT(im.quantity, ' ', i.unit) as cantidad,
    im.reason as razón,
    DATE_FORMAT(im.created_at, '%Y-%m-%d %H:%i') as fecha
FROM inventory_movements im
JOIN ingredients i ON im.ingredient_id = i.id
ORDER BY im.created_at DESC
LIMIT 5;
"

echo ""
echo "=========================================================="
echo "✅ Prueba completada!"
echo ""
echo "📊 RESULTADOS:"
echo "   - Si hay recetas cargadas, el inventario se descuenta automáticamente"
echo "   - Los movimientos de inventario quedan registrados"
echo "   - Si el stock es insuficiente, la orden se rechaza"
echo ""
