# 🔧 Solución Temporal para el Error de Socket.io

## ⚠️ PROBLEMA
El frontend está intentando conectarse a Socket.io pero la conexión se cierra antes de establecerse.

## ✅ SOLUCIÓN RÁPIDA

### Opción 1: Desconectar Socket desde la Consola del Navegador

1. Abre el navegador en `localhost:5173/gerente`
2. Presiona **F12** para abrir DevTools
3. Ve a la pestaña **Console**
4. Pega y ejecuta este código:

```javascript
// Detener reconexiones automáticas
if (window.io) {
  console.log('🔌 Desconectando todos los sockets...');
  
  // Buscar todas las instancias de socket
  Object.keys(window).forEach(key => {
    if (window[key] && typeof window[key].disconnect === 'function') {
      try {
        window[key].disconnect();
        console.log(`✅ Socket desconectado: ${key}`);
      } catch (e) {
        console.log(`⚠️ No se pudo desconectar: ${key}`);
      }
    }
  });
}

// Desactivar reconexiones automáticas si existe
if (window.socket) {
  window.socket.io.reconnection(false);
  window.socket.disconnect();
  delete window.socket;
  console.log('✅ Socket principal desconectado');
}

console.log('✅ Limpieza completada. Recarga la página (F5)');
```

5. Recarga la página (**F5**)

---

### Opción 2: Arreglar el Código del Frontend

El frontend debe inicializar Socket.io así:

```javascript
import { io } from 'socket.io-client';

// Configuración correcta
const socket = io('http://localhost:3000', {
  transports: ['websocket', 'polling'], // Importante: orden correcto
  reconnection: true,
  reconnectionDelay: 1000,
  reconnectionAttempts: 5,
  timeout: 20000,
  autoConnect: true,
  forceNew: false
});

// Manejo de eventos
socket.on('connect', () => {
  console.log('✅ Conectado a Socket.io:', socket.id);
});

socket.on('connected', (data) => {
  console.log('✅ Confirmación del servidor:', data);
});

socket.on('connect_error', (error) => {
  console.error('❌ Error de conexión:', error.message);
  // NO intentar reconectar infinitamente
});

socket.on('disconnect', (reason) => {
  console.log('🔌 Desconectado:', reason);
  if (reason === 'io server disconnect') {
    // El servidor forzó la desconexión, reconectar manualmente
    socket.connect();
  }
});

// Exportar para usar en toda la app
export default socket;
```

---

### Opción 3: Desactivar Socket.io Temporalmente

Si Socket.io no es crítico ahora, puedes comentar el código que inicializa el socket en el frontend:

```javascript
// Comentar esta línea temporalmente
// const socket = io('http://localhost:3000');

// O reemplazar con un objeto mock
const socket = {
  on: () => {},
  emit: () => {},
  connect: () => {},
  disconnect: () => {}
};
```

---

## 🔍 Verificar si el Backend Funciona

El backend está funcionando correctamente. Prueba estos comandos en la terminal:

```bash
# 1. Health check
curl http://localhost:3000/health

# 2. Login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"gerente@castillo.com","password":"castillo123"}'

# 3. Dashboard (usa el token del login)
curl http://localhost:3000/api/reports/dashboard \
  -H "Authorization: Bearer TU_TOKEN_AQUI"
```

---

## 📁 Archivos del Frontend a Revisar

Busca en tu proyecto de frontend estos archivos:

- `src/services/socket.js` o `socket.ts`
- `src/config/socket.js` o `socket.ts`
- `src/App.jsx` o `App.tsx`
- `src/hooks/useSocket.js` o `useSocket.ts`
- Cualquier archivo que importe `socket.io-client`

---

## 🎯 Identificar el Problema

El error ocurre porque:

1. **Multiple instancias**: El frontend está creando múltiples conexiones Socket.io
2. **Reconexión agresiva**: Está intentando reconectar muy rápido
3. **No espera handshake**: Cierra la conexión antes de completar el protocolo
4. **Configuración incorrecta**: Falta configuración de timeouts y transportes

---

## ✅ Solución Definitiva

Necesito ver el código del **frontend** donde se inicializa Socket.io. 

**¿Dónde está el proyecto del frontend?** 

Debe estar en una carpeta diferente (probablemente llamada `frontend/`, `client/`, o similar).

Si me das acceso a ese proyecto, puedo arreglarlo inmediatamente.
