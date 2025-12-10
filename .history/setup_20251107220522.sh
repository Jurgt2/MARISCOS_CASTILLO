#!/bin/bash

# Script de inicio rápido para Mariscos Castillo POS Backend

echo "🌮 MARISCOS CASTILLO POS - Inicialización"
echo "=========================================="
echo ""

# Verificar Node.js
if ! command -v node &> /dev/null; then
    echo "❌ Node.js no está instalado"
    echo "   Instala Node.js 20+ desde https://nodejs.org"
    exit 1
fi

echo "✅ Node.js $(node -v) detectado"

# Verificar MySQL
if ! command -v mysql &> /dev/null; then
    echo "⚠️  MySQL no detectado en PATH"
    echo "   Asegúrate de tener MySQL 8.0+ instalado"
else
    echo "✅ MySQL detectado"
fi

echo ""

# Instalar dependencias
if [ ! -d "node_modules" ]; then
    echo "📦 Instalando dependencias..."
    npm install
    echo "✅ Dependencias instaladas"
else
    echo "✅ Dependencias ya instaladas"
fi

echo ""

# Verificar .env
if [ ! -f ".env" ]; then
    echo "⚠️  Archivo .env no encontrado"
    echo "   Copiando desde .env.example..."
    cp .env.example .env
    echo "✅ Archivo .env creado"
    echo ""
    echo "⚠️  IMPORTANTE: Edita el archivo .env con tus credenciales de MySQL"
    echo ""
fi

echo ""
echo "📊 Siguiente paso: Inicializar la base de datos"
echo "   Ejecuta: mysql -u root -p < database/castillo_db.sql"
echo ""
echo "🚀 Para iniciar el servidor:"
echo "   npm run dev:server"
echo ""
echo "=========================================="
