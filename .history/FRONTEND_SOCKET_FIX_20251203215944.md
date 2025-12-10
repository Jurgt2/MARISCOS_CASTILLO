# 🔧 SOLUCIÓN DEFINITIVA - Frontend Socket.io

## 🎯 QUÉ DEBE HACER EL FRONTEND

---

## 1️⃣ INSTALAR DEPENDENCIA (si no está instalada)

```bash
npm install socket.io-client
```

---

## 2️⃣ CREAR ARCHIVO DE CONFIGURACIÓN DE SOCKET

Crear archivo: `src/services/socket.ts` (o `socket.js`)

```typescript
import { io, Socket } from 'socket.io-client';

// Configuración del socket - SINGLETON (una sola instancia)
const SOCKET_URL = 'http://localhost:3000';

// Crear socket con configuración correcta
const socket: Socket = io(SOCKET_URL, {
  // ⚠️ CRÍTICO: Orden correcto de transports
  transports: ['websocket', 'polling'],
  
  // Configuración de reconexión
  reconnection: true,
  reconnectionDelay: 1000,
  reconnectionDelayMax: 5000,
  reconnectionAttempts: 5,
  
  // Timeouts
  timeout: 20000,
  
  // Conexión
  autoConnect: false, // ⚠️ IMPORTANTE: No conectar automáticamente
  forceNew: false,    // ⚠️ IMPORTANTE: Reutilizar conexión existente
  
  // Otros
  withCredentials: true,
  upgrade: true,
  rememberUpgrade: true
});

// Event Listeners
socket.on('connect', () => {
  console.log('✅ Socket conectado:', socket.id);
});

socket.on('connected', (data) => {
  console.log('✅ Confirmación del servidor:', data);
});

socket.on('connect_error', (error) => {
  console.error('❌ Error de conexión Socket.io:', error.message);
});

socket.on('disconnect', (reason) => {
  console.log('🔌 Socket desconectado:', reason);
});

socket.on('error', (error) => {
  console.error('❌ Socket error:', error);
});

// Exportar socket singleton
export default socket;
```

---

## 3️⃣ CREAR HOOK PERSONALIZADO (React)

Crear archivo: `src/hooks/useSocket.ts` (o `useSocket.js`)

```typescript
import { useEffect, useRef } from 'react';
import socket from '../services/socket';

// Hook para usar Socket.io de forma segura
export const useSocket = () => {
  const socketRef = useRef(socket);
  const isConnecting = useRef(false);

  useEffect(() => {
    // Solo conectar si no está conectado y no está en proceso de conexión
    if (!socketRef.current.connected && !isConnecting.current) {
      isConnecting.current = true;
      
      console.log('🔌 Conectando socket...');
      socketRef.current.connect();
      
      // Reset flag después de 2 segundos
      setTimeout(() => {
        isConnecting.current = false;
      }, 2000);
    }

    // Cleanup al desmontar
    return () => {
      // ⚠️ NO desconectar aquí para evitar desconexiones constantes
      // socketRef.current.disconnect();
    };
  }, []);

  return socketRef.current;
};
```

---

## 4️⃣ USAR EN COMPONENTES

### Ejemplo en Dashboard o App principal:

```typescript
import { useEffect } from 'react';
import { useSocket } from './hooks/useSocket';

function Dashboard() {
  const socket = useSocket();

  useEffect(() => {
    // Escuchar eventos solo cuando el socket esté conectado
    if (socket.connected) {
      // Unirse a sala de gerente
      socket.emit('join-manager');

      // Escuchar actualizaciones
      socket.on('order-ready', (data) => {
        console.log('📦 Orden lista:', data);
        // Actualizar estado, mostrar notificación, etc.
      });

      socket.on('table-updated', (data) => {
        console.log('🪑 Mesa actualizada:', data);
        // Actualizar lista de mesas
      });
    }

    // Cleanup
    return () => {
      socket.off('order-ready');
      socket.off('table-updated');
    };
  }, [socket.connected]);

  return (
    <div>
      {/* Tu componente */}
      <h1>Panel de Control</h1>
      {socket.connected ? (
        <span>🟢 Conectado</span>
      ) : (
        <span>🔴 Desconectado</span>
      )}
    </div>
  );
}

export default Dashboard;
```

---

## 5️⃣ EMITIR EVENTOS DESDE COMPONENTES

```typescript
import socket from '../services/socket';

// En cualquier componente o función
function handleOrderReady(orderId: number, tableNumber: number) {
  socket.emit('mark-order-ready', {
    orderId,
    tableNumber
  });
}

function handleCheckInventory() {
  socket.emit('check-inventory');
}
```

---

## 6️⃣ DESCONECTAR AL CERRAR SESIÓN

```typescript
import socket from '../services/socket';

function handleLogout() {
  // Desconectar socket
  socket.disconnect();
  
  // Limpiar sesión
  localStorage.removeItem('token');
  localStorage.removeItem('user');
  
  // Redirigir
  window.location.href = '/login';
}
```

---

## ❌ ERRORES COMUNES A EVITAR

### ❌ NO HACER ESTO:

```typescript
// ❌ MAL: Crear nueva instancia en cada componente
function Component() {
  const socket = io('http://localhost:3000'); // ❌ NO!
  // ...
}

// ❌ MAL: Crear en cada render
function Component() {
  const [socket] = useState(() => io('http://localhost:3000')); // ❌ NO!
  // ...
}

// ❌ MAL: Conectar/desconectar en cada render
useEffect(() => {
  socket.connect();
  return () => socket.disconnect(); // ❌ NO hacer esto en cada render
}, []); // OK solo si está vacío, pero mejor en un solo lugar

// ❌ MAL: No configurar transports
const socket = io('http://localhost:3000'); // ❌ Falta configuración
```

### ✅ HACER ESTO:

```typescript
// ✅ BIEN: Una sola instancia (singleton)
import socket from '../services/socket';

// ✅ BIEN: Conectar una vez en la app
function App() {
  const socket = useSocket(); // Hook personalizado
  // ...
}

// ✅ BIEN: Reutilizar el mismo socket
function AnyComponent() {
  const socket = useSocket(); // Mismo socket, no crea nuevo
  // ...
}
```

---

## 🧪 VERIFICAR QUE FUNCIONA

### En la consola del navegador deberías ver:

```
🔌 Conectando socket...
✅ Socket conectado: dNaYMZYk0kUtaC34AAAB
✅ Confirmación del servidor: { message: 'Conectado al servidor', socketId: 'dNaYMZYk0kUtaC34AAAB' }
```

### Si ves errores:

```
❌ Error de conexión Socket.io: ...
```

**Causa común**: 
- Backend no está corriendo en puerto 3000
- CORS no está configurado
- Múltiples instancias de socket

---

## 📦 ESTRUCTURA DE ARCHIVOS RECOMENDADA

```
frontend/
├── src/
│   ├── services/
│   │   └── socket.ts          ← Configuración del socket (SINGLETON)
│   ├── hooks/
│   │   └── useSocket.ts       ← Hook para usar en componentes
│   ├── components/
│   │   ├── Dashboard.tsx      ← Usa useSocket()
│   │   ├── Orders.tsx         ← Usa useSocket()
│   │   └── Kitchen.tsx        ← Usa useSocket()
│   └── App.tsx                ← Inicializa socket aquí
```

---

## 🎯 RESUMEN DE LA SOLUCIÓN

1. ✅ **Crear UN SOLO socket** (singleton) en `src/services/socket.ts`
2. ✅ **Configurar `autoConnect: false`** para controlar cuándo conectar
3. ✅ **Usar `transports: ['websocket', 'polling']`** en ese orden
4. ✅ **Conectar UNA SOLA VEZ** en el componente principal (App o Layout)
5. ✅ **Reutilizar el mismo socket** en todos los componentes
6. ✅ **NO desconectar** en el cleanup de cada componente
7. ✅ **Solo desconectar** al hacer logout o cerrar la app

---

## 🚀 IMPLEMENTACIÓN RÁPIDA (5 MINUTOS)

### Paso 1: Crear `src/services/socket.ts`
Copia el código del punto 2️⃣

### Paso 2: Crear `src/hooks/useSocket.ts`
Copia el código del punto 3️⃣

### Paso 3: En tu componente principal (App.tsx o similar)
```typescript
import { useSocket } from './hooks/useSocket';

function App() {
  useSocket(); // Esto inicia la conexión
  
  return (
    // ... resto del código
  );
}
```

### Paso 4: Usar en cualquier componente
```typescript
import { useSocket } from './hooks/useSocket';

function Dashboard() {
  const socket = useSocket();
  
  // Ahora puedes usar socket.on(), socket.emit(), etc.
}
```

---

## ✅ LISTO

Con estos cambios, el error de Socket.io desaparecerá y tendrás una conexión estable y confiable.

**El backend ya está listo y funcionando correctamente. Solo falta arreglar el frontend.**
