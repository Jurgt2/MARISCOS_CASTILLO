// Test simple de login sin dependencias externas
const http = require('http');

const data = JSON.stringify({
  email: 'mesero1@castillo.com',
  password: 'castillo123'
});

const options = {
  hostname: 'localhost',
  port: 3000,
  path: '/api/auth/login',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': data.length
  }
};

console.log('🔄 Probando login con mesero1@castillo.com...\n');

const req = http.request(options, (res) => {
  let body = '';

  res.on('data', (chunk) => {
    body += chunk;
  });

  res.on('end', () => {
    console.log('📊 Status Code:', res.statusCode);
    console.log('📦 Respuesta:\n');
    
    try {
      const response = JSON.parse(body);
      console.log(JSON.stringify(response, null, 2));
      
      if (response.token && response.user) {
        console.log('\n✅ LOGIN EXITOSO!');
        console.log('🔑 Token recibido: SÍ');
        console.log('👤 Usuario:', response.user.name);
        console.log('📧 Email:', response.user.email);
        console.log('👔 Rol:', response.user.role);
      } else {
        console.log('\n❌ Login falló - No se recibió token o usuario');
      }
    } catch (e) {
      console.log(body);
      console.log('\n❌ Error al parsear respuesta:', e.message);
    }
  });
});

req.on('error', (e) => {
  console.error('❌ Error de conexión:', e.message);
});

req.write(data);
req.end();
