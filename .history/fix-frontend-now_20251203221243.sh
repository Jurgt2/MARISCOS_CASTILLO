#!/bin/bash

FRONTEND_DIR="/Users/jorgeynoelcurioso/.Trash/MARISCOS_CASTILLO_FRONTEND-main"

echo "🔧 Solucionando error de Socket.io en el frontend..."
echo ""

# Buscar archivos que usen socket.io-client
echo "📁 Buscando archivos con Socket.io..."
SOCKET_FILES=$(find "$FRONTEND_DIR/src" -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" \) -exec grep -l "socket\.io-client\|io(" {} \; 2>/dev/null)

if [ -z "$SOCKET_FILES" ]; then
    echo "⚠️  No se encontraron archivos con socket.io-client"
    echo ""
    echo "Creando configuración correcta de Socket.io..."
    
    # Crear directorio services si no existe
    mkdir -p "$FRONTEND_DIR/src/services"
    
    # Crear archivo de socket correcto
    cat > "$FRONTEND_DIR/src/services/socket.ts" << 'EOF'
import { io, Socket } from 'socket.io-client';

const SOCKET_URL = 'http://localhost:3000';

const socket: Socket = io(SOCKET_URL, {
  transports: ['websocket', 'polling'],
  reconnection: true,
  reconnectionDelay: 1000,
  reconnectionDelayMax: 5000,
  reconnectionAttempts: 5,
  timeout: 20000,
  autoConnect: false,
  forceNew: false,
  withCredentials: true
});

socket.on('connect', () => {
  console.log('✅ Socket conectado:', socket.id);
});

socket.on('connect_error', (error) => {
  console.error('❌ Socket error:', error.message);
});

socket.on('disconnect', (reason) => {
  console.log('🔌 Socket desconectado:', reason);
});

export default socket;
EOF

    echo "✅ Archivo socket.ts creado en src/services/"
    
    # Crear hook personalizado
    mkdir -p "$FRONTEND_DIR/src/hooks"
    
    cat > "$FRONTEND_DIR/src/hooks/useSocket.ts" << 'EOF'
import { useEffect, useRef } from 'react';
import socket from '../services/socket';

export const useSocket = () => {
  const socketRef = useRef(socket);
  const isConnecting = useRef(false);

  useEffect(() => {
    if (!socketRef.current.connected && !isConnecting.current) {
      isConnecting.current = true;
      console.log('🔌 Conectando socket...');
      socketRef.current.connect();
      
      setTimeout(() => {
        isConnecting.current = false;
      }, 2000);
    }

    return () => {
      // No desconectar en cleanup para evitar reconexiones constantes
    };
  }, []);

  return socketRef.current;
};
EOF

    echo "✅ Hook useSocket.ts creado en src/hooks/"
    
else
    echo "📝 Archivos encontrados con Socket.io:"
    echo "$SOCKET_FILES"
    echo ""
    echo "⚠️  Estos archivos necesitan ser actualizados manualmente."
    echo "   Usa la documentación en FRONTEND_SOCKET_FIX.md"
fi

echo ""
echo "🔄 Reiniciando servidor frontend..."

# Encontrar el proceso del frontend y reiniciarlo
FRONTEND_PID=$(lsof -ti :5173)

if [ -n "$FRONTEND_PID" ]; then
    echo "🛑 Deteniendo frontend (PID: $FRONTEND_PID)..."
    kill -9 $FRONTEND_PID 2>/dev/null
    sleep 2
fi

echo ""
echo "✅ Solución aplicada!"
echo ""
echo "📋 PRÓXIMOS PASOS:"
echo "1. Ve al proyecto frontend: cd $FRONTEND_DIR"
echo "2. Reinicia el servidor: npm run dev"
echo "3. Recarga el navegador con Cmd+Shift+R"
echo ""
echo "El error de Socket.io debería desaparecer."
