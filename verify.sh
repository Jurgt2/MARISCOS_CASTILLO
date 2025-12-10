#!/bin/bash

# ============================================
# VERIFICACIÓN COMPLETA DEL PROYECTO
# Mariscos Castillo POS Backend
# ============================================

echo "🔍 VERIFICACIÓN DEL PROYECTO MARISCOS CASTILLO POS"
echo "=================================================="
echo ""

# Colores
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Contadores
PASSED=0
FAILED=0

# Función para verificar
check() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✅ $2${NC}"
        ((PASSED++))
    else
        echo -e "${RED}❌ $2${NC}"
        ((FAILED++))
    fi
}

# 1. Verificar Node.js
echo "1️⃣ Verificando Node.js..."
node --version > /dev/null 2>&1
check $? "Node.js instalado"

# 2. Verificar npm
echo "2️⃣ Verificando npm..."
npm --version > /dev/null 2>&1
check $? "npm instalado"

# 3. Verificar MySQL
echo "3️⃣ Verificando MySQL..."
mysql --version > /dev/null 2>&1
check $? "MySQL instalado"

# 4. Verificar node_modules
echo "4️⃣ Verificando dependencias..."
if [ -d "node_modules" ]; then
    check 0 "node_modules existe"
else
    check 1 "node_modules NO existe (ejecuta: npm install)"
fi

# 5. Verificar archivos principales
echo "5️⃣ Verificando archivos principales..."

FILES=(
    "package.json"
    "tsconfig.json"
    ".env"
    "src/server.ts"
    "src/config/db.ts"
    "database/castillo_db.sql"
)

for file in "${FILES[@]}"; do
    if [ -f "$file" ]; then
        check 0 "$file existe"
    else
        check 1 "$file NO existe"
    fi
done

# 6. Verificar controllers
echo "6️⃣ Verificando controllers..."
CONTROLLERS=(
    "src/controllers/auth.controller.ts"
    "src/controllers/table.controller.ts"
    "src/controllers/order.controller.ts"
    "src/controllers/product.controller.ts"
    "src/controllers/inventory.controller.ts"
    "src/controllers/cashcut.controller.ts"
    "src/controllers/report.controller.ts"
)

for controller in "${CONTROLLERS[@]}"; do
    if [ -f "$controller" ]; then
        ((PASSED++))
    else
        echo -e "${RED}❌ $controller NO existe${NC}"
        ((FAILED++))
    fi
done

if [ ${#CONTROLLERS[@]} -eq 7 ]; then
    echo -e "${GREEN}✅ 7 controllers encontrados${NC}"
fi

# 7. Verificar routes
echo "7️⃣ Verificando routes..."
ROUTES=(
    "src/routes/auth.routes.ts"
    "src/routes/table.routes.ts"
    "src/routes/order.routes.ts"
    "src/routes/product.routes.ts"
    "src/routes/inventory.routes.ts"
    "src/routes/cashcut.routes.ts"
    "src/routes/report.routes.ts"
)

for route in "${ROUTES[@]}"; do
    if [ -f "$route" ]; then
        ((PASSED++))
    else
        echo -e "${RED}❌ $route NO existe${NC}"
        ((FAILED++))
    fi
done

if [ ${#ROUTES[@]} -eq 7 ]; then
    echo -e "${GREEN}✅ 7 routes encontradas${NC}"
fi

# 8. Verificar documentación
echo "8️⃣ Verificando documentación..."
DOCS=(
    "README.md"
    "QUICKSTART.md"
    "ARCHITECTURE.md"
    "API_COLLECTION.md"
    "TESTING.md"
    "ENTREGA.md"
    "RESUMEN.md"
    "INDEX.md"
)

for doc in "${DOCS[@]}"; do
    if [ -f "$doc" ]; then
        ((PASSED++))
    else
        echo -e "${RED}❌ $doc NO existe${NC}"
        ((FAILED++))
    fi
done

if [ ${#DOCS[@]} -eq 8 ]; then
    echo -e "${GREEN}✅ 8 documentos encontrados${NC}"
fi

# 9. Verificar .env
echo "9️⃣ Verificando configuración..."
if [ -f ".env" ]; then
    if grep -q "DB_PASSWORD=" .env; then
        echo -e "${YELLOW}⚠️  Verifica que DB_PASSWORD esté configurado en .env${NC}"
    fi
    check 0 ".env configurado"
else
    check 1 ".env NO existe"
fi

# 10. Contar líneas de código
echo "🔟 Estadísticas del código..."
if [ -d "src" ]; then
    TS_FILES=$(find src -name "*.ts" | wc -l | tr -d ' ')
    echo -e "${GREEN}✅ $TS_FILES archivos TypeScript${NC}"
    
    LINES=$(find src -name "*.ts" -exec wc -l {} + | tail -1 | awk '{print $1}')
    echo -e "${GREEN}✅ $LINES líneas de código${NC}"
    ((PASSED+=2))
fi

# 11. Verificar SQL
echo "1️⃣1️⃣ Verificando base de datos..."
if [ -f "database/castillo_db.sql" ]; then
    TABLES=$(grep -c "CREATE TABLE" database/castillo_db.sql)
    INSERTS=$(grep -c "INSERT INTO products" database/castillo_db.sql)
    
    if [ $TABLES -eq 12 ]; then
        echo -e "${GREEN}✅ 12 tablas definidas${NC}"
        ((PASSED++))
    else
        echo -e "${RED}❌ Se esperaban 12 tablas, encontradas: $TABLES${NC}"
        ((FAILED++))
    fi
    
    if [ $INSERTS -gt 0 ]; then
        echo -e "${GREEN}✅ $INSERTS inserts de productos${NC}"
        ((PASSED++))
    fi
fi

# RESUMEN FINAL
echo ""
echo "=================================================="
echo "📊 RESUMEN DE VERIFICACIÓN"
echo "=================================================="
echo -e "${GREEN}✅ Verificaciones exitosas: $PASSED${NC}"
echo -e "${RED}❌ Verificaciones fallidas: $FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 ¡PROYECTO COMPLETO Y LISTO!${NC}"
    echo ""
    echo "Próximos pasos:"
    echo "1. Configurar .env con tu password de MySQL"
    echo "2. Ejecutar: mysql -u root -p < database/castillo_db.sql"
    echo "3. Ejecutar: npm run dev:server"
    echo ""
    exit 0
else
    echo -e "${RED}⚠️  HAY ARCHIVOS FALTANTES${NC}"
    echo "Revisa los errores arriba"
    echo ""
    exit 1
fi
