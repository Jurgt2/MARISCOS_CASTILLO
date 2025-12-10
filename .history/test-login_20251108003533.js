// Script de prueba para verificar el login
const axios = require('axios');

async function testLogin() {
  try {
    console.log('🔄 Probando login...\n');
    
    const response = await axios.post('http://localhost:3000/api/auth/login', {
      email: 'gerente@castillo.com',
      password: 'castillo123'
    });

    console.log('✅ Login exitoso!');
    console.log('📦 Respuesta completa:');
    console.log(JSON.stringify(response.data, null, 2));
    console.log('\n📊 Status:', response.status);
    console.log('🔑 Token recibido:', response.data.token ? 'SÍ ✓' : 'NO ✗');
    console.log('👤 Usuario recibido:', response.data.user ? 'SÍ ✓' : 'NO ✗');
    
    if (response.data.user) {
      console.log('\n👤 Datos del usuario:');
      console.log('   - ID:', response.data.user.id);
      console.log('   - Nombre:', response.data.user.name);
      console.log('   - Email:', response.data.user.email);
      console.log('   - Rol:', response.data.user.role);
    }

  } catch (error) {
    console.error('❌ Error en login:');
    if (error.response) {
      console.error('   Status:', error.response.status);
      console.error('   Mensaje:', error.response.data);
    } else {
      console.error('   ', error.message);
    }
  }
}

testLogin();
