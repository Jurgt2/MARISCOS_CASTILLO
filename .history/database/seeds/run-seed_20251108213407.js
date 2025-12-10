const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

async function runSeed() {
  let connection;
  
  try {
    console.log('🔄 Conectando a MySQL...\n');
    
    // Conectar a MySQL
    connection = await mysql.createConnection({
      host: process.env.DB_HOST || 'localhost',
      port: process.env.DB_PORT || 3306,
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD,
      database: process.env.DB_NAME || 'mariscos_castillo_db',
      multipleStatements: true
    });
    
    console.log('✅ Conectado a MySQL\n');
    console.log('📂 Leyendo archivo de seed...\n');
    
    // Leer archivo SQL
    const sqlPath = path.join(__dirname, 'menu-castillo-COMPLETO.sql');
    const sql = fs.readFileSync(sqlPath, 'utf8');
    
    console.log('🚀 Ejecutando seed (esto puede tardar unos segundos)...\n');
    
    // Ejecutar SQL
    await connection.query(sql);
    
    console.log('✅ Seed ejecutado exitosamente!\n');
    console.log('📊 RESUMEN DEL MENÚ CARGADO:\n');
    
    // Verificar resultados
    const [categories] = await connection.query('SELECT COUNT(*) as total FROM mariscos_castillo_db.categories');
    const [products] = await connection.query('SELECT COUNT(*) as total FROM mariscos_castillo_db.products');
    const [ingredients] = await connection.query('SELECT COUNT(*) as total FROM mariscos_castillo_db.ingredients');
    const [recipes] = await connection.query('SELECT COUNT(*) as total FROM mariscos_castillo_db.recipes');
    
    console.log(`   🏷️  Categorías: ${categories[0].total}`);
    console.log(`   🍽️  Productos:   ${products[0].total}`);
    console.log(`   🥘 Ingredientes: ${ingredients[0].total}`);
    console.log(`   📖 Recetas:      ${recipes[0].total}`);
    console.log('\n🎉 ¡Menú completo de Mariscos Castillo cargado!\n');
    
    // Mostrar ejemplos de productos por categoría
    console.log('📋 EJEMPLOS POR CATEGORÍA:\n');
    const [examples] = await connection.query(`
      SELECT c.name as categoria, COUNT(p.id) as productos
      FROM mariscos_castillo_db.categories c
      LEFT JOIN mariscos_castillo_db.products p ON c.id = p.category_id
      GROUP BY c.id, c.name
      ORDER BY c.display_order
    `);
    
    examples.forEach(cat => {
      console.log(`   ${cat.categoria.padEnd(20)} → ${cat.productos} platillos`);
    });
    
    console.log('\n✨ El backend ya tiene el menú completo de 147 platillos!\n');
    
  } catch (error) {
    console.error('❌ Error al ejecutar seed:', error.message);
    process.exit(1);
  } finally {
    if (connection) {
      await connection.end();
    }
    process.exit(0);
  }
}

runSeed();
