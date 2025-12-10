// Generar hash bcrypt para "castillo123"
const bcrypt = require('bcrypt');

const password = 'castillo123';

bcrypt.hash(password, 10, (err, hash) => {
  if (err) {
    console.error('Error:', err);
    return;
  }
  
  console.log('🔐 Password:', password);
  console.log('🔑 Hash bcrypt:', hash);
  console.log('\n✅ Usa este hash en la base de datos\n');
  
  // Verificar que funciona
  bcrypt.compare(password, hash, (err, result) => {
    if (result) {
      console.log('✓ Verificación exitosa - El hash funciona correctamente\n');
    } else {
      console.log('✗ Error en verificación\n');
    }
  });
});
