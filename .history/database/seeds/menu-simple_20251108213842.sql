-- ============================================
-- MENÚ COMPLETO MARISCOS CASTILLO - VERSIÓN SIMPLE
-- 147 Platillos + Categorías
-- ============================================

USE mariscos_castillo_db;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================
-- 1. CREAR/ACTUALIZAR TABLA DE CATEGORÍAS
-- ============================================
CREATE TABLE IF NOT EXISTS categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    icon VARCHAR(20),
    display_order INT,
    active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Insertar categorías
INSERT IGNORE INTO categories (name, icon, display_order) VALUES 
('Camarones', '🦐', 1),
('Pulpos', '🐙', 2),
('Pescados', '🐟', 3),
('Filetes', '🐠', 4),
('Hueva de Pescado', '🥚', 5),
('Sopas', '🍲', 6),
('Chilpacholes', '🌶️', 7),
('Caldos Largos', '🥣', 8),
('Cocteles', '🍹', 9),
('Entradas', '🍤', 10),
('Especialidades', '⭐', 11),
('Carnes', '🥩', 12),
('Niños', '👶', 13),
('Postres', '🍰', 14);

-- Obtener IDs de categorías
SET @cat_camarones = (SELECT id FROM categories WHERE name = 'Camarones');
SET @cat_pulpos = (SELECT id FROM categories WHERE name = 'Pulpos');
SET @cat_pescados = (SELECT id FROM categories WHERE name = 'Pescados');
SET @cat_filetes = (SELECT id FROM categories WHERE name = 'Filetes');
SET @cat_hueva = (SELECT id FROM categories WHERE name = 'Hueva de Pescado');
SET @cat_sopas = (SELECT id FROM categories WHERE name = 'Sopas');
SET @cat_chilpacholes = (SELECT id FROM categories WHERE name = 'Chilpacholes');
SET @cat_caldos = (SELECT id FROM categories WHERE name = 'Caldos Largos');
SET @cat_cocteles = (SELECT id FROM categories WHERE name = 'Cocteles');
SET @cat_entradas = (SELECT id FROM categories WHERE name = 'Entradas');
SET @cat_especialidades = (SELECT id FROM categories WHERE name = 'Especialidades');
SET @cat_carnes = (SELECT id FROM categories WHERE name = 'Carnes');
SET @cat_ninos = (SELECT id FROM categories WHERE name = 'Niños');
SET @cat_postres = (SELECT id FROM categories WHERE name = 'Postres');

-- ============================================
-- 2. LIMPIAR PRODUCTOS ANTERIORES
-- ============================================
TRUNCATE TABLE products;

-- ============================================
-- 3. INSERTAR 147 PRODUCTOS REALES
-- ============================================

-- ========== CAMARONES (25 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Camarones a la Diabla', 'Camarones', 185.00, 'Camarones en salsa picante de chile de árbol', 20),
('Camarones al Mojo de Ajo', 'Camarones', 185.00, 'Camarones salteados en mantequilla con ajo', 20),
('Camarones al Ajillo', 'Camarones', 185.00, 'Camarones en aceite de oliva con ajo y chile guajillo', 20),
('Camarones a la Mexicana', 'Camarones', 185.00, 'Camarones con jitomate, cebolla y chile serrano', 20),
('Camarones Empanizados', 'Camarones', 185.00, 'Camarones capeados y fritos', 25),
('Camarones Gratinados', 'Camarones', 220.00, 'Camarones con queso manchego gratinado', 25),
('Camarones Rellenos', 'Camarones', 200.00, 'Camarones rellenos de queso envueltos en tocino', 25),
('Camarones Cucaracha', 'Camarones', 195.00, 'Camarones fritos con cáscara en salsa especial', 20),
('Camarones al Chipotle', 'Camarones', 185.00, 'Camarones en salsa de chipotle cremosa', 20),
('Camarones Costa Azul', 'Camarones', 200.00, 'Camarones con tocino y queso', 25),
('Camarones al Vapor', 'Camarones', 185.00, 'Camarones cocidos al vapor con especias', 15),
('Camarones Borrachos', 'Camarones', 195.00, 'Camarones flameados con tequila', 20),
('Camarones Marinados', 'Camarones', 185.00, 'Camarones marinados en limón y especias', 20),
('Camarones a la Mantequilla', 'Camarones', 185.00, 'Camarones en mantequilla con hierbas', 20),
('Camarones con Tocino', 'Camarones', 200.00, 'Camarones envueltos en tocino', 25),
('Camarones Enchilados', 'Camarones', 185.00, 'Camarones en salsa de chiles secos', 20),
('Camarones al Coco', 'Camarones', 195.00, 'Camarones empanizados con coco', 25),
('Camarones Acapulco', 'Camarones', 200.00, 'Camarones en salsa de mariscos', 25),
('Camarones a la Plancha', 'Camarones', 185.00, 'Camarones asados a la plancha', 15),
('Camarones al Limón', 'Camarones', 185.00, 'Camarones en salsa de limón y mantequilla', 20),
('Camarones Veracruzanos', 'Camarones', 195.00, 'Camarones en salsa de jitomate con aceitunas', 25),
('Camarones a la Crema', 'Camarones', 195.00, 'Camarones en salsa de crema con poblano', 25),
('Camarones Zarandeados', 'Camarones', 195.00, 'Camarones asados con adobo especial', 25),
('Camarones Tropical', 'Camarones', 200.00, 'Camarones con piña y mango', 25),
('Camarones Brocheta', 'Camarones', 200.00, 'Brocheta de camarones asados', 25);

-- ========== PULPOS (12 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Pulpos a la Diabla', 'Pulpos', 300.00, 'Pulpo en salsa picante de chile de árbol', 25),
('Pulpos al Mojo de Ajo', 'Pulpos', 300.00, 'Pulpo salteado en mantequilla con ajo', 25),
('Pulpos al Ajillo', 'Pulpos', 300.00, 'Pulpo en aceite de oliva con ajo', 25),
('Pulpos a la Mexicana', 'Pulpos', 300.00, 'Pulpo con jitomate, cebolla y chile', 25),
('Pulpos Encebollados', 'Pulpos', 300.00, 'Pulpo con cebolla morada caramelizada', 25),
('Pulpos al Chipotle', 'Pulpos', 300.00, 'Pulpo en salsa de chipotle', 25),
('Pulpos a la Mantequilla', 'Pulpos', 300.00, 'Pulpo en mantequilla con hierbas', 25),
('Pulpos a la Plancha', 'Pulpos', 300.00, 'Pulpo asado a la plancha', 20),
('Pulpos Zarandeados', 'Pulpos', 300.00, 'Pulpo asado con adobo especial', 30),
('Pulpos Enchilados', 'Pulpos', 300.00, 'Pulpo en salsa de chiles secos', 25),
('Pulpos al Limón', 'Pulpos', 300.00, 'Pulpo en salsa de limón', 25),
('Pulpos a la Veracruzana', 'Pulpos', 300.00, 'Pulpo en salsa de jitomate con aceitunas', 30);

-- ========== PESCADOS (15 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Mojarra Frita', 'Pescados', 0.00, 'Mojarra entera frita (precio según tamaño)', 25),
('Mojarra a la Diabla', 'Pescados', 0.00, 'Mojarra en salsa picante (precio según tamaño)', 25),
('Mojarra al Mojo de Ajo', 'Pescados', 0.00, 'Mojarra con ajo (precio según tamaño)', 25),
('Mojarra a la Veracruzana', 'Pescados', 0.00, 'Mojarra en salsa de jitomate (precio según tamaño)', 30),
('Mojarra Zarandeada', 'Pescados', 0.00, 'Mojarra asada con adobo (precio según tamaño)', 30),
('Pargo Frito', 'Pescados', 0.00, 'Pargo entero frito (precio según tamaño)', 25),
('Pargo a la Diabla', 'Pescados', 0.00, 'Pargo en salsa picante (precio según tamaño)', 25),
('Pargo al Mojo de Ajo', 'Pescados', 0.00, 'Pargo con ajo (precio según tamaño)', 25),
('Robalo Frito', 'Pescados', 0.00, 'Robalo entero frito (precio según tamaño)', 25),
('Robalo a la Diabla', 'Pescados', 0.00, 'Robalo en salsa picante (precio según tamaño)', 25),
('Robalo Zarandeado', 'Pescados', 0.00, 'Robalo asado con adobo (precio según tamaño)', 30),
('Huachinango Frito', 'Pescados', 0.00, 'Huachinango frito (precio según tamaño)', 25),
('Huachinango a la Veracruzana', 'Pescados', 0.00, 'Huachinango en salsa (precio según tamaño)', 30),
('Pescado Entero al Gusto', 'Pescados', 0.00, 'Pescado preparado a elección (precio según tamaño)', 25),
('Pescado Zarandeado Mix', 'Pescados', 0.00, 'Mix de pescados asados (precio según tamaño)', 30);

-- ========== FILETES (14 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Filete Empanizado', 'Filetes', 185.00, 'Filete de pescado empanizado', 20),
('Filete a la Plancha', 'Filetes', 185.00, 'Filete de pescado a la plancha', 15),
('Filete al Mojo de Ajo', 'Filetes', 185.00, 'Filete con ajo', 20),
('Filete a la Diabla', 'Filetes', 185.00, 'Filete en salsa picante', 20),
('Filete a la Veracruzana', 'Filetes', 195.00, 'Filete en salsa de jitomate', 25),
('Filete al Ajillo', 'Filetes', 185.00, 'Filete con ajo y aceite de oliva', 20),
('Filete Relleno de Mariscos', 'Filetes', 230.00, 'Filete relleno de camarones y pulpo', 30),
('Filete al Vapor', 'Filetes', 185.00, 'Filete cocido al vapor', 15),
('Filete al Chipotle', 'Filetes', 185.00, 'Filete en salsa de chipotle', 20),
('Filete a la Mantequilla', 'Filetes', 185.00, 'Filete en mantequilla con hierbas', 20),
('Filete Gratinado', 'Filetes', 220.00, 'Filete con queso gratinado', 25),
('Filete Tropical', 'Filetes', 210.00, 'Filete con piña y mango', 25),
('Filete Acapulco', 'Filetes', 210.00, 'Filete en salsa de mariscos', 25),
('Filete con Tocino', 'Filetes', 200.00, 'Filete envuelto en tocino', 25);

-- ========== HUEVA DE PESCADO (6 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Hueva Frita', 'Hueva de Pescado', 175.00, 'Hueva de pescado frita', 15),
('Hueva Empanizada', 'Hueva de Pescado', 175.00, 'Hueva empanizada y frita', 20),
('Hueva a la Diabla', 'Hueva de Pescado', 180.00, 'Hueva en salsa picante', 20),
('Hueva al Mojo de Ajo', 'Hueva de Pescado', 180.00, 'Hueva con ajo', 20),
('Hueva a la Veracruzana', 'Hueva de Pescado', 180.00, 'Hueva en salsa de jitomate', 25),
('Hueva a la Plancha', 'Hueva de Pescado', 175.00, 'Hueva asada a la plancha', 15);

-- ========== SOPAS (8 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Sopa de Mariscos', 'Sopas', 250.00, 'Sopa con camarones, pulpo, pescado y almejas', 30),
('Caldo de Camarón', 'Sopas', 175.00, 'Caldo de camarón con verduras', 25),
('Caldo de Pescado', 'Sopas', 175.00, 'Caldo de pescado con verduras', 25),
('Sopa 7 Mares', 'Sopas', 280.00, 'Sopa con 7 tipos de mariscos', 35),
('Sopa de Ostiones', 'Sopas', 200.00, 'Sopa con ostiones frescos', 25),
('Paella para 2', 'Sopas', 500.00, 'Arroz con mariscos estilo paella para 2 personas', 40),
('Paella para 5', 'Sopas', 1200.00, 'Arroz con mariscos estilo paella para 5 personas', 50),
('Paella para 10', 'Sopas', 2000.00, 'Arroz con mariscos estilo paella para 10 personas', 60);

-- ========== CHILPACHOLES (5 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Chilpachole de Jaiba', 'Chilpacholes', 160.00, 'Sopa de jaiba con chile ancho', 30),
('Chilpachole de Camarón', 'Chilpacholes', 180.00, 'Sopa de camarón con chile ancho', 30),
('Chilpachole de Ostiones', 'Chilpacholes', 195.00, 'Sopa de ostiones con chile ancho', 30),
('Chilpachole Mixto', 'Chilpacholes', 210.00, 'Sopa con jaiba, camarón y ostiones', 35),
('Chilpachole de Pescado', 'Chilpacholes', 175.00, 'Sopa de pescado con chile ancho', 30);

-- ========== CALDOS LARGOS (5 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Caldo Largo de Jaiba', 'Caldos Largos', 155.00, 'Caldo con jaiba y verduras', 25),
('Caldo Largo de Camarón', 'Caldos Largos', 175.00, 'Caldo con camarón y verduras', 25),
('Caldo Largo de Pescado', 'Caldos Largos', 165.00, 'Caldo con pescado y verduras', 25),
('Caldo Largo Mixto', 'Caldos Largos', 190.00, 'Caldo con jaiba, camarón y pescado', 30),
('Caldo Largo de Ostiones', 'Caldos Largos', 185.00, 'Caldo con ostiones', 25);

-- ========== COCTELES (11 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Coctel de Camarón Chico', 'Cocteles', 85.00, 'Coctel de camarón en salsa roja', 10),
('Coctel de Camarón Grande', 'Cocteles', 140.00, 'Coctel de camarón grande en salsa roja', 10),
('Coctel de Pulpo Chico', 'Cocteles', 90.00, 'Coctel de pulpo en salsa roja', 10),
('Coctel de Pulpo Grande', 'Cocteles', 160.00, 'Coctel de pulpo grande en salsa roja', 10),
('Coctel Campechana Chico', 'Cocteles', 95.00, 'Coctel mixto de camarón y pulpo', 10),
('Coctel Campechana Grande', 'Cocteles', 160.00, 'Coctel mixto grande de camarón y pulpo', 10),
('Coctel de Ostiones Chico', 'Cocteles', 100.00, 'Coctel de ostiones frescos', 10),
('Coctel de Ostiones Grande', 'Cocteles', 160.00, 'Coctel grande de ostiones frescos', 10),
('Vuelve a la Vida', 'Cocteles', 150.00, 'Coctel con todos los mariscos', 10),
('Aguachile', 'Cocteles', 140.00, 'Camarones en salsa verde picante', 10),
('Ceviche de Pescado', 'Cocteles', 120.00, 'Pescado marinado en limón', 10);

-- ========== ENTRADAS (10 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Tostadas de Ceviche', 'Entradas', 110.00, 'Tostadas con ceviche de pescado', 10),
('Tostadas de Atún', 'Entradas', 130.00, 'Tostadas con atún fresco', 10),
('Tacos de Pescado', 'Entradas', 120.00, 'Tacos de pescado frito o asado', 15),
('Tacos de Camarón', 'Entradas', 140.00, 'Tacos de camarón', 15),
('Almejas Gratinadas', 'Entradas', 185.00, 'Almejas con queso gratinado', 20),
('Ostiones Frescos', 'Entradas', 150.00, 'Ostiones frescos en su concha', 5),
('Pulpo Tatemado', 'Entradas', 180.00, 'Pulpo asado con especias', 25),
('Calamar Frito', 'Entradas', 160.00, 'Aros de calamar empanizados', 15),
('Chicharrón de Pescado', 'Entradas', 140.00, 'Pescado frito crujiente', 15),
('Molcajete de Mariscos', 'Entradas', 185.00, 'Mix de mariscos en molcajete', 20);

-- ========== ESPECIALIDADES (12 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Mariscada', 'Especialidades', 250.00, 'Combinación de mariscos al gusto', 35),
('Cazuela de Mariscos', 'Especialidades', 240.00, 'Mariscos en cazuela con queso', 30),
('Pulpo y Camarones', 'Especialidades', 245.00, 'Combinación de pulpo y camarones', 25),
('Parrillada de Mariscos', 'Especialidades', 240.00, 'Mariscos asados a la parrilla', 30),
('Camarones y Filete', 'Especialidades', 230.00, 'Combinación de camarones y filete', 25),
('Brocheta Mixta', 'Especialidades', 235.00, 'Brocheta de camarones, pescado y verduras', 25),
('Camarones Gigantes', 'Especialidades', 280.00, 'Camarones extra grandes al gusto', 25),
('Pescado y Camarones', 'Especialidades', 230.00, 'Filete con camarones', 25),
('Langosta al Gusto', 'Especialidades', 0.00, 'Langosta preparada al gusto (precio según mercado)', 30),
('Arroz con Mariscos', 'Especialidades', 210.00, 'Arroz con camarones, pulpo y pescado', 30),
('Cazuela Castillo', 'Especialidades', 250.00, 'Especialidad de la casa', 35),
('Molcajete del Mar', 'Especialidades', 245.00, 'Mariscos en molcajete con salsa especial', 30);

-- ========== CARNES (8 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Filete de Res', 'Carnes', 250.00, 'Filete de res a la parrilla', 25),
('Arrachera', 'Carnes', 230.00, 'Arrachera asada', 25),
('Pechuga a la Plancha', 'Carnes', 140.00, 'Pechuga de pollo a la plancha', 20),
('Pechuga Empanizada', 'Carnes', 140.00, 'Pechuga empanizada', 20),
('Costillas BBQ', 'Carnes', 190.00, 'Costillas de cerdo con salsa BBQ', 35),
('Alambre de Carne', 'Carnes', 180.00, 'Alambre de res con tocino y queso', 25),
('Milanesa de Res', 'Carnes', 160.00, 'Milanesa de res empanizada', 20),
('T-Bone', 'Carnes', 280.00, 'T-Bone a la parrilla', 30);

-- ========== NIÑOS (5 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Dedos de Pescado', 'Niños', 95.00, 'Pescado empanizado en tiras', 15),
('Mini Hamburguesa', 'Niños', 85.00, 'Hamburguesa con papas', 15),
('Quesadillas', 'Niños', 80.00, 'Quesadillas de queso', 10),
('Nuggets de Pollo', 'Niños', 90.00, 'Nuggets de pollo con papas', 15),
('Sopa de Pasta', 'Niños', 120.00, 'Sopa de pasta con verduras', 15);

-- ========== POSTRES (8 platillos) ==========
INSERT INTO products (name, category, price, description, preparation_time) VALUES
('Flan Napolitano', 'Postres', 60.00, 'Flan casero', 5),
('Pay de Queso', 'Postres', 65.00, 'Pay de queso al gusto', 5),
('Helado', 'Postres', 45.00, 'Helado de diversos sabores', 5),
('Churros con Cajeta', 'Postres', 75.00, 'Churros con cajeta y helado', 10),
('Tres Leches', 'Postres', 70.00, 'Pastel tres leches', 5),
('Brownie con Helado', 'Postres', 80.00, 'Brownie caliente con helado', 10),
('Arroz con Leche', 'Postres', 55.00, 'Arroz con leche casero', 5),
('Copa Especial', 'Postres', 150.00, 'Copa con helado, fruta y topping', 10);

-- ============================================
-- 4. VERIFICACIÓN FINAL
-- ============================================
SET FOREIGN_KEY_CHECKS = 1;

SELECT 'Menú Mariscos Castillo Cargado Exitosamente!' AS mensaje;
SELECT COUNT(*) AS total_categorias FROM categories;
SELECT COUNT(*) AS total_productos FROM products;

SELECT c.name as categoria, COUNT(p.id) as total_productos
FROM categories c
LEFT JOIN products p ON c.name = p.category
GROUP BY c.id, c.name
ORDER BY c.display_order;
