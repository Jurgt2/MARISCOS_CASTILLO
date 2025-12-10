# 🚀 Guía de Inicio Rápido - Mariscos Castillo POS Backend

## ⚡ Instalación en 5 Minutos

### Paso 1: Clonar el repositorio
```bash
cd mariscos-castillo-pos-backend
```

### Paso 2: Instalar dependencias
```bash
npm install
```
✅ **Completado** - 243 paquetes instalados sin vulnerabilidades

### Paso 3: Configurar variables de entorno
```bash
# Edita el archivo .env con tus credenciales
# Ya existe un .env configurado, solo actualiza la contraseña de MySQL
```

Variables importantes en `.env`:
```env
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=tu_password_aqui  # ⚠️ CAMBIAR ESTO
DB_NAME=mariscos_castillo_db

JWT_SECRET=mariscos_castillo_super_secret_key_2025
PORT=3000
CORS_ORIGIN=http://localhost:5173
```

### Paso 4: Crear la base de datos

**Opción A - Desde terminal:**
```bash
mysql -u root -p < database/castillo_db.sql
```

**Opción B - Desde MySQL Workbench:**
1. Abrir MySQL Workbench
2. File → Run SQL Script
3. Seleccionar `database/castillo_db.sql`
4. Execute

**Opción C - Desde phpMyAdmin:**
1. Crear nueva base de datos (si no existe)
2. Importar archivo `database/castillo_db.sql`

✅ La base de datos incluye:
- 12 tablas completas
- 80 productos de mariscos
- 30 ingredientes
- 4 usuarios de prueba
- 10 mesas
- Datos de ejemplo

### Paso 5: Iniciar el servidor
```bash
npm run dev:server
```

Deberías ver:
```
=================================================
🌮 MARISCOS CASTILLO POS - Backend
=================================================
✅ Conexión exitosa a MySQL
🚀 Servidor Express corriendo en puerto 3000
🔌 Socket.io disponible en puerto 3000
🌐 CORS habilitado para: http://localhost:5173
📊 Base de datos: mariscos_castillo_db
=================================================
```

## 🎯 Verificar que Todo Funciona

### Test 1: Health Check
```bash
curl http://localhost:3000/health
```

Respuesta esperada:
```json
{
  "status": "ok",
  "message": "Mariscos Castillo POS Backend funcionando"
}
```

### Test 2: Login
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"gerente@castillo.com","password":"castillo123"}'
```

Respuesta esperada:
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

### Test 3: Ver Productos (con token)
```bash
# Reemplaza YOUR_TOKEN con el token del login
curl http://localhost:3000/api/products \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## 🎮 Usuarios de Prueba

| Usuario | Contraseña | Rol | Permisos |
|---------|-----------|-----|----------|
| gerente@castillo.com | castillo123 | GERENTE | Full access |
| mesero1@castillo.com | castillo123 | EMPLEADO | Crear órdenes |
| mesera2@castillo.com | castillo123 | EMPLEADO | Crear órdenes |
| chef@castillo.com | castillo123 | EMPLEADO | Ver órdenes |

## 📱 Conectar desde Postman/Insomnia

1. Importar collection desde `API_COLLECTION.md`
2. Crear variable de entorno:
   - `BASE_URL`: http://localhost:3000
   - `TOKEN`: (se llena después del login)

## 🔌 Probar Socket.io

Abre la consola del navegador en `http://localhost:3000` y ejecuta:

```javascript
const socket = io('http://localhost:3000');
socket.on('connect', () => console.log('✅ Conectado'));
socket.emit('join-kitchen');
socket.on('new-order', (order) => console.log('Nueva orden:', order));
```

## 📊 Ver los Datos en MySQL

```bash
mysql -u root -p
```

```sql
USE mariscos_castillo_db;

-- Ver todos los productos
SELECT id, name, category, price FROM products LIMIT 10;

-- Ver mesas
SELECT * FROM tables;

-- Ver usuarios
SELECT id, name, email, role FROM users;

-- Ver ingredientes con stock bajo
SELECT * FROM v_low_stock_ingredients;
```

## 🐛 Solución de Problemas Comunes

### Error: "Cannot connect to MySQL"
```bash
# Verificar que MySQL esté corriendo
# macOS:
brew services list | grep mysql

# Si no está corriendo:
brew services start mysql
```

### Error: "Port 3000 already in use"
```bash
# Encontrar y matar el proceso
lsof -ti:3000 | xargs kill

# O cambiar el puerto en .env
PORT=3001
```

### Error: "Database does not exist"
```bash
# Crear la base de datos manualmente
mysql -u root -p -e "CREATE DATABASE mariscos_castillo_db;"
mysql -u root -p < database/castillo_db.sql
```

### Error: "JWT secret required"
```bash
# Asegúrate de que .env existe y tiene JWT_SECRET
cat .env | grep JWT_SECRET
```

## 📖 Próximos Pasos

1. **Leer la documentación completa**: `README.md`
2. **Ver la arquitectura**: `ARCHITECTURE.md`
3. **Probar todos los endpoints**: `API_COLLECTION.md`
4. **Integrar con el frontend React**

## 🎉 ¡Listo!

Tu backend está corriendo y listo para recibir peticiones desde el frontend en `http://localhost:5173`

### URLs importantes:
- 🌐 API: http://localhost:3000
- 📡 Socket.io: ws://localhost:3000
- 📊 Health: http://localhost:3000/health

### Comandos útiles:
```bash
npm run dev:server   # Desarrollo con hot-reload
npm run build        # Compilar TypeScript
npm start           # Producción
```

## 💡 Tips

- Usa **Postman** o **Insomnia** para probar la API
- Revisa los logs en la consola para debugging
- Los errores de SQL se muestran en la consola
- Socket.io se conecta automáticamente

## 📞 Soporte

- Revisa `README.md` para documentación completa
- Consulta `API_COLLECTION.md` para ejemplos de requests
- Lee `ARCHITECTURE.md` para entender la estructura

---

**¡Disfruta desarrollando con Mariscos Castillo POS! 🌮🦐**
