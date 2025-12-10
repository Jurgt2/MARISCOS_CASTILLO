-- ============================================
-- MENÚ -- ============================================
-- 3. RECREAR TABLA DE INGREDIENTES
-- ============================================
-- Hacer backup y recrear tabla con nueva estructura
DROP TABLE IF EXISTS ingredients_backup;
CREATE TABLE ingredients_backup LIKE ingredients;
INSERT INTO ingredients_backup SELECT * FROM ingredients;

-- Eliminar la tabla recipes primero (tiene foreign key a ingredients)
DROP TABLE IF EXISTS recipes;

DROP TABLE IF EXISTS ingredients;
CREATE TABLE ingredients (
    id INT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(50) UNIQUE,
    name VARCHAR(200) NOT NULL,
    unit VARCHAR(20) NOT NULL COMMENT 'kg, g, pz, l, ml',
    current_stock DECIMAL(10,3) NOT NULL DEFAULT 0,
    min_stock DECIMAL(10,3) NOT NULL DEFAULT 0,
    unit_cost DECIMAL(10,2) NOT NULL DEFAULT 0,
    supplier VARCHAR(200),
    category ENUM('seafood', 'vegetables', 'spices', 'dairy', 'pantry', 'liquor'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_code (code),
    INDEX idx_category (category),
    INDEX idx_low_stock (current_stock, min_stock)
) ENGINE=InnoDB;ASTILLO
-- 147 Platillos Reales + Ingredientes + Recetas
-- ============================================

USE mariscos_castillo_db;

-- Desactivar foreign key checks temporalmente
SET FOREIGN_KEY_CHECKS = 0;

-- ============================================
-- 1. CREAR TABLA DE CATEGORÍAS
-- ============================================
CREATE TABLE IF NOT EXISTS categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    icon VARCHAR(20),
    display_order INT,
    active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================
-- 2. RECREAR TABLA DE PRODUCTOS
-- ============================================
-- Hacer backup y recrear tabla con nueva estructura
DROP TABLE IF EXISTS products_backup;
CREATE TABLE products_backup LIKE products;
INSERT INTO products_backup SELECT * FROM products;

DROP TABLE IF EXISTS products;
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    category_id INT,
    category VARCHAR(50),
    
    -- Precios variantes (camarones concha/pulpa)
    price_concha DECIMAL(10, 2),
    price_pulpa DECIMAL(10, 2),
    
    -- Precios variantes (cocteles chico/grande)
    price_chico DECIMAL(10, 2),
    price_grande DECIMAL(10, 2),
    
    -- Precio fijo
    price DECIMAL(10, 2),
    
    -- Precio variable (según tamaño pescados)
    price_variable BOOLEAN DEFAULT false,
    
    has_variants BOOLEAN DEFAULT false,
    image_url VARCHAR(255),
    available BOOLEAN DEFAULT true,
    preparation_time INT DEFAULT 15,
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_category_id (category_id),
    INDEX idx_category (category),
    INDEX idx_available (available)
) ENGINE=InnoDB;

-- ============================================
-- 3. TABLA DE INGREDIENTES
-- ============================================
CREATE TABLE IF NOT EXISTS ingredients (
    id INT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    unit VARCHAR(20) NOT NULL COMMENT 'kg, g, pz, l, ml',
    current_stock DECIMAL(10,3) NOT NULL DEFAULT 0,
    min_stock DECIMAL(10,3) NOT NULL DEFAULT 0,
    unit_cost DECIMAL(10,2) NOT NULL DEFAULT 0,
    supplier VARCHAR(200),
    category ENUM('seafood', 'vegetables', 'spices', 'dairy', 'pantry', 'liquor') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_code (code),
    INDEX idx_category (category),
    INDEX idx_low_stock (current_stock, min_stock)
) ENGINE=InnoDB;

-- ============================================
-- 4. TABLA DE RECETAS (Explosión de ingredientes)
-- ============================================
CREATE TABLE IF NOT EXISTS recipes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    ingredient_id INT NOT NULL,
    quantity DECIMAL(10,3) NOT NULL COMMENT 'Cantidad por porción',
    unit VARCHAR(20) NOT NULL,
    notes TEXT,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (ingredient_id) REFERENCES ingredients(id),
    INDEX idx_product (product_id),
    INDEX idx_ingredient (ingredient_id)
) ENGINE=InnoDB;

-- ============================================
-- 3. INSERTAR CATEGORÍAS (14 categorías)
-- ============================================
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
-- 6. INSERTAR 147 PRODUCTOS REALES
-- ============================================

-- ========== CAMARONES (25 platillos) ==========
INSERT INTO products (name, category_id, price_concha, price_pulpa, has_variants, description, preparation_time) VALUES
('Camarones a la Diabla', @cat_camarones, 185.00, 190.00, true, 'Camarones en salsa picante de chile guajillo y chipotle', 20),
('Camarones al Mojo de Ajo', @cat_camarones, 185.00, 190.00, true, 'Camarones salteados en abundante ajo y mantequilla', 18),
('Camarones Gratinados', @cat_camarones, 185.00, 195.00, true, 'Camarones con queso gratinado al horno', 25),
('Camarones Enchipotlados', @cat_camarones, 185.00, 190.00, true, 'Camarones en salsa cremosa de chipotle', 20),
('Camarones a la Veracruzana', @cat_camarones, 185.00, 190.00, true, 'Camarones en salsa de jitomate con aceitunas y alcaparras', 22),
('Camarones Empanizados', @cat_camarones, 185.00, 195.00, true, 'Camarones capeados y fritos estilo oriental', 20),
('Camarones a la Mantequilla', @cat_camarones, 185.00, 190.00, true, 'Camarones salteados en mantequilla con finas hierbas', 18),
('Camarones al Tequila', @cat_camarones, 195.00, 200.00, true, 'Camarones flameados en tequila blanco', 22),
('Camarones al Coco', @cat_camarones, NULL, 210.00, false, 'Camarones empanizados con coco rallado (solo pulpa)', 25),
('Camarones Rellenos', @cat_camarones, NULL, 220.00, false, 'Camarones rellenos de queso envueltos en tocino', 30),
('Camarones a la Plancha', @cat_camarones, 175.00, 180.00, true, 'Camarones a la plancha con ajo y limón', 15),
('Camarones para Pelar', @cat_camarones, 185.00, NULL, false, 'Camarones con cáscara preparados al gusto (solo concha)', 18),
('Camarones Cucaracha', @cat_camarones, 195.00, NULL, false, 'Camarones fritos con cáscara sazonados con chile (solo concha)', 20),
('Camarones al Chipotle', @cat_camarones, 185.00, 190.00, true, 'Camarones bañados en salsa de chipotle ahumado', 20),
('Camarones Aguachile Verde', @cat_camarones, NULL, 195.00, false, 'Camarones marinados en limón con chile serrano (solo pulpa)', 10),
('Camarones Aguachile Rojo', @cat_camarones, NULL, 195.00, false, 'Camarones marinados en salsa roja picante (solo pulpa)', 10),
('Camarones a la Crema', @cat_camarones, 185.00, 190.00, true, 'Camarones en salsa de crema con champiñones', 22),
('Camarones con Tocino', @cat_camarones, NULL, 210.00, false, 'Camarones envueltos en tocino gratinados', 25),
('Camarones al Curry', @cat_camarones, 190.00, 195.00, true, 'Camarones en salsa de curry amarillo', 22),
('Camarones Costa Azul', @cat_camarones, 195.00, 200.00, true, 'Camarones en salsa de frutos secos', 25),
('Camarones Zarandeados', @cat_camarones, 185.00, 190.00, true, 'Camarones asados con adobo especial', 20),
('Camarones Borrachos', @cat_camarones, 195.00, 200.00, true, 'Camarones en salsa de cerveza y especias', 22),
('Camarones al Tamarindo', @cat_camarones, 190.00, 195.00, true, 'Camarones agridulces en salsa de tamarindo', 22),
('Camarones Rancheros', @cat_camarones, 185.00, 190.00, true, 'Camarones en salsa ranchera picante', 20),
('Camarones al Ajillo Español', @cat_camarones, 195.00, 200.00, true, 'Camarones al estilo español con ajo y guindilla', 18);

-- ========== PULPOS (12 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Pulpos Encebollados', @cat_pulpos, 300.00, 'Pulpo salteado con cebolla caramelizada', 25),
('Pulpos Enchipotlados', @cat_pulpos, 300.00, 'Pulpo en salsa cremosa de chipotle', 25),
('Pulpos al Mojo de Ajo', @cat_pulpos, 300.00, 'Pulpo salteado en ajo y mantequilla', 25),
('Pulpos a la Diabla', @cat_pulpos, 300.00, 'Pulpo en salsa picante de chile guajillo', 25),
('Pulpos a la Veracruzana', @cat_pulpos, 300.00, 'Pulpo en salsa veracruzana con aceitunas', 28),
('Pulpos a la Plancha', @cat_pulpos, 300.00, 'Pulpo a la plancha con aceite de oliva', 22),
('Pulpos Zarandeados', @cat_pulpos, 300.00, 'Pulpo asado con adobo especial', 25),
('Pulpos en su Tinta', @cat_pulpos, 320.00, 'Pulpo cocinado en su propia tinta', 30),
('Pulpos al Ajillo', @cat_pulpos, 300.00, 'Pulpo con ajo, aceite de oliva y guindilla', 22),
('Pulpos Gratinados', @cat_pulpos, 310.00, 'Pulpo gratinado con queso al horno', 28),
('Pulpos al Vapor', @cat_pulpos, 290.00, 'Pulpo al vapor con hierbas aromáticas', 25),
('Pulpos al Vino Blanco', @cat_pulpos, 310.00, 'Pulpo en reducción de vino blanco', 28);

-- ========== PESCADOS (15 platillos - precio variable según tamaño) ==========
INSERT INTO products (name, category_id, price_variable, description, preparation_time) VALUES
('Mojarra al Mojo de Ajo', @cat_pescados, true, 'Mojarra frita bañada en ajo y mantequilla (S/T)', 25),
('Mojarra a la Diabla', @cat_pescados, true, 'Mojarra en salsa picante de chile (S/T)', 25),
('Mojarra Frita', @cat_pescados, true, 'Mojarra dorada y crujiente (S/T)', 20),
('Mojarra a la Veracruzana', @cat_pescados, true, 'Mojarra en salsa veracruzana (S/T)', 28),
('Robalo al Mojo de Ajo', @cat_pescados, true, 'Robalo fresco con ajo y mantequilla (S/T)', 25),
('Robalo a la Veracruzana', @cat_pescados, true, 'Robalo en salsa de jitomate (S/T)', 28),
('Robalo a la Plancha', @cat_pescados, true, 'Robalo a la plancha con limón (S/T)', 22),
('Pámpano al Mojo de Ajo', @cat_pescados, true, 'Pámpano con ajo y mantequilla (S/T)', 25),
('Pámpano a la Diabla', @cat_pescados, true, 'Pámpano en salsa picante (S/T)', 25),
('Pámpano Frito', @cat_pescados, true, 'Pámpano crujiente frito (S/T)', 20),
('Huachinango al Gusto', @cat_pescados, true, 'Huachinango preparado a su elección (S/T)', 30),
('Trucha al Mojo de Ajo', @cat_pescados, true, 'Trucha fresca con ajo (S/T)', 22),
('Pargo Zarandeado', @cat_pescados, true, 'Pargo asado estilo Nayarit (S/T)', 30),
('Lenguado Meuniere', @cat_pescados, true, 'Lenguado en mantequilla y limón (S/T)', 25),
('Pescado Empapelado', @cat_pescados, true, 'Pescado al vapor en papel aluminio (S/T)', 28);

-- ========== FILETES (14 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Filete Relleno de Mariscos', @cat_filetes, 220.00, 'Filete relleno de camarones y pulpo gratinado', 30),
('Filete al Mojo de Ajo', @cat_filetes, 190.00, 'Filete de pescado con ajo y mantequilla', 20),
('Filete a la Diabla', @cat_filetes, 190.00, 'Filete en salsa picante de chile', 20),
('Filete Empanizado', @cat_filetes, 190.00, 'Filete capeado estilo japonés', 18),
('Filete a la Veracruzana', @cat_filetes, 195.00, 'Filete en salsa veracruzana', 22),
('Filete a la Plancha', @cat_filetes, 185.00, 'Filete a la plancha con limón', 15),
('Filete Gratinado', @cat_filetes, 200.00, 'Filete con queso gratinado', 22),
('Filete a la Mantequilla', @cat_filetes, 190.00, 'Filete en salsa de mantequilla con hierbas', 18),
('Filete al Curry', @cat_filetes, 195.00, 'Filete en salsa de curry aromático', 20),
('Filete Meuniere', @cat_filetes, 195.00, 'Filete en mantequilla y limón estilo francés', 20),
('Filete Almendrado', @cat_filetes, 200.00, 'Filete con almendras tostadas', 22),
('Filete a la Crema', @cat_filetes, 195.00, 'Filete en salsa de crema con champiñones', 22),
('Filete Tropical', @cat_filetes, 200.00, 'Filete con salsa de mango y piña', 22),
('Filete Castillo (especial)', @cat_filetes, 230.00, 'Filete con salsa especial de la casa', 25);

-- ========== HUEVA DE PESCADO (6 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Hueva a la Diabla', @cat_hueva, 180.00, 'Hueva en salsa picante', 18),
('Hueva al Mojo de Ajo', @cat_hueva, 180.00, 'Hueva con ajo y mantequilla', 18),
('Hueva Empanizada', @cat_hueva, 180.00, 'Hueva capeada y frita', 18),
('Hueva a la Veracruzana', @cat_hueva, 180.00, 'Hueva en salsa veracruzana', 20),
('Hueva a la Plancha', @cat_hueva, 175.00, 'Hueva asada a la plancha', 15),
('Hueva Ranchera', @cat_hueva, 180.00, 'Hueva en salsa ranchera picante', 18);

-- ========== SOPAS Y ARROCES (8 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Sopa de Mariscos en Concha', @cat_sopas, 185.00, 'Mezcla de mariscos en caldo especiado', 25),
('Arroz a la Tumbada', @cat_sopas, 185.00, 'Arroz caldoso con mariscos mixtos', 30),
('Cazuela de Mariscos', @cat_sopas, 190.00, 'Cazuela de barro con mariscos variados', 28),
('Paella Valenciana', @cat_sopas, 200.00, 'Arroz español con mariscos y azafrán (1 persona)', 35),
('Paella para 2', @cat_sopas, 380.00, 'Paella valenciana para dos personas', 40),
('Paella para 10', @cat_sopas, 2000.00, 'Paella valenciana para grupo', 50),
('Arroz con Camarones', @cat_sopas, 175.00, 'Arroz caldoso con camarones', 25),
('Sopa Siete Mares', @cat_sopas, 195.00, 'Sopa con 7 tipos de mariscos', 30);

-- ========== CHILPACHOLES (5 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Chilpachole de Jaiba', @cat_chilpacholes, 165.00, 'Sopa picante de jaiba estilo Veracruz', 25),
('Chilpachole de Camarón', @cat_chilpacholes, 175.00, 'Sopa picante de camarón', 25),
('Chilpachole Mixto', @cat_chilpacholes, 180.00, 'Chilpachole con jaiba y camarón', 28),
('Chilpachole de Pescado', @cat_chilpacholes, 160.00, 'Sopa picante de pescado', 25),
('Chilpachole de Pulpo', @cat_chilpacholes, 195.00, 'Sopa picante de pulpo', 28);

-- ========== CALDOS LARGOS (5 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Caldo Largo de Camarón', @cat_caldos, 170.00, 'Caldo especiado de camarón', 22),
('Caldo Largo de Pescado', @cat_caldos, 155.00, 'Caldo especiado de pescado', 22),
('Caldo Largo de Jaiba', @cat_caldos, 160.00, 'Caldo especiado de jaiba', 25),
('Caldo Largo Mixto', @cat_caldos, 180.00, 'Caldo con camarón, pescado y jaiba', 25),
('Caldo Largo de Pulpo', @cat_caldos, 190.00, 'Caldo especiado de pulpo', 28);

-- ========== COCTELES (11 platillos) ==========
INSERT INTO products (name, category_id, price_chico, price_grande, has_variants, description, preparation_time) VALUES
('Coctel de Camarón', @cat_cocteles, 95.00, 125.00, true, 'Camarones cocidos con salsa especial', 10),
('Coctel de Pulpo', @cat_cocteles, 110.00, 145.00, true, 'Pulpo cocido en salsa de tomate', 10),
('Coctel de Ostión', @cat_cocteles, 115.00, 150.00, true, 'Ostiones frescos con salsa picante', 8),
('Campechana (2 mariscos)', @cat_cocteles, NULL, 125.00, false, 'Mezcla de 2 mariscos a elegir (solo grande)', 10),
('Campechana (3 mariscos)', @cat_cocteles, NULL, 145.00, false, 'Mezcla de 3 mariscos a elegir (solo grande)', 10),
('Vuelve a la Vida', @cat_cocteles, NULL, 150.00, false, 'Mezcla de todos los mariscos (solo grande)', 12),
('Coctel de Caracol', @cat_cocteles, 120.00, 155.00, true, 'Caracol de mar en salsa picante', 10),
('Coctel Campechano de Pulpo y Camarón', @cat_cocteles, NULL, 135.00, false, 'Pulpo y camarón con aguacate (solo grande)', 10),
('Aguachile de Camarón', @cat_cocteles, NULL, 145.00, false, 'Camarones en limón con chile verde (solo grande)', 8),
('Torre de Mariscos (grande)', @cat_cocteles, NULL, 160.00, false, 'Torre con 4 tipos de mariscos', 15),
('Ceviche de Pescado', @cat_cocteles, 85.00, 120.00, true, 'Pescado marinado en limón', 10);

-- ========== ENTRADAS (10 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Ensalada de Camarón', @cat_entradas, 185.00, 'Ensalada mixta con camarones', 12),
('Tostadas de Camarón (3 pzas)', @cat_entradas, 150.00, 'Tostadas con ceviche de camarón', 10),
('Tostadas de Pulpo (3 pzas)', @cat_entradas, 160.00, 'Tostadas con pulpo picado', 10),
('Empanadas de Camarón (4 pzas)', @cat_entradas, 150.00, 'Empanadas rellenas de camarón', 15),
('Tacos Dorados de Minilla (4 pzas)', @cat_entradas, 110.00, 'Tacos dorados de cazón deshebrado', 15),
('Quesadillas de Camarón (3 pzas)', @cat_entradas, 140.00, 'Quesadillas con camarones', 12),
('Almejas al Vapor', @cat_entradas, 145.00, 'Almejas frescas al vapor con ajo', 15),
('Mejillones a la Marinera', @cat_entradas, 150.00, 'Mejillones en salsa de vino blanco', 18),
('Chicharrón de Pescado', @cat_entradas, 130.00, 'Trozos de pescado frito crujiente', 12),
('Calamares a la Romana', @cat_entradas, 155.00, 'Anillos de calamar empanizados', 15);

-- ========== ESPECIALIDADES (12 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Brocheta de Camarón', @cat_especialidades, 220.00, 'Brochetas de camarón con vegetales', 25),
('Brocheta Mixta (camarón y carne)', @cat_especialidades, 250.00, 'Brochetas de camarón y res', 28),
('Torta de Mariscos', @cat_especialidades, 225.00, 'Pastel de mariscos gratinado', 30),
('Mariscada', @cat_especialidades, 210.00, 'Mezcla de mariscos salteados', 25),
('Langosta al Gusto', @cat_especialidades, 0.00, 'Langosta preparada a su gusto (precio según mercado)', 30),
('Jaibas Rellenas (2 pzas)', @cat_especialidades, 180.00, 'Jaibas rellenas de pulpa de jaiba', 28),
('Molcajete de Mariscos', @cat_especialidades, 240.00, 'Mezcla de mariscos en molcajete caliente', 30),
('Tacos de Pescado (5 pzas)', @cat_especialidades, 155.00, 'Tacos de pescado empanizado', 15),
('Tacos de Camarón (5 pzas)', @cat_especialidades, 165.00, 'Tacos de camarón a la plancha', 15),
('Hamburguesa de Camarón', @cat_especialidades, 175.00, 'Hamburguesa de camarón molido', 18),
('Sushi de Camarón (8 pzas)', @cat_especialidades, 185.00, 'Rollos de sushi con camarón', 20),
('Camarones Costa Brava', @cat_especialidades, 230.00, 'Especialidad de la casa con salsa secreta', 28);

-- ========== CARNES (8 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Arrachera (300g)', @cat_carnes, 250.00, 'Arrachera de res al carbón', 20),
('Cecina', @cat_carnes, 150.00, 'Cecina enchilada asada', 18),
('Milanesa de Pollo', @cat_carnes, 135.00, 'Pechuga empanizada', 15),
('Pechuga a la Plancha', @cat_carnes, 130.00, 'Pechuga de pollo a la plancha', 15),
('Costillas BBQ', @cat_carnes, 195.00, 'Costillas en salsa barbecue', 30),
('T-Bone (400g)', @cat_carnes, 280.00, 'Corte T-Bone jugoso', 22),
('Filete de Res', @cat_carnes, 260.00, 'Filete de res término a su gusto', 20),
('Alambre de Res', @cat_carnes, 180.00, 'Alambre de res con tocino y queso', 18);

-- ========== NIÑOS (5 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Nuggets de Pollo', @cat_ninos, 110.00, 'Nuggets de pollo con papas', 12),
('Papas a la Francesa', @cat_ninos, 80.00, 'Papas fritas crujientes', 10),
('Filete Empanizado (niños)', @cat_ninos, 120.00, 'Filete de pescado empanizado porción niño', 15),
('Quesadillas de Queso (3 pzas)', @cat_ninos, 95.00, 'Quesadillas sencillas de queso', 10),
('Hot Cakes con Miel', @cat_ninos, 85.00, 'Hot cakes esponjosos', 12);

-- ========== POSTRES (8 platillos) ==========
INSERT INTO products (name, category_id, price, description, preparation_time) VALUES
('Plátanos Flameados', @cat_postres, 150.00, 'Plátanos con helado flameados con ron', 10),
('Duraznos con Crema', @cat_postres, 60.00, 'Duraznos en almíbar con crema', 5),
('Flan Napolitano', @cat_postres, 60.00, 'Flan casero con caramelo', 5),
('Helado (2 bolas)', @cat_postres, 50.00, 'Helado de vainilla o chocolate', 3),
('Hielitos', @cat_postres, 20.00, 'Hielos raspados con jarabe', 5),
('Pastel Tres Leches', @cat_postres, 75.00, 'Rebanada de pastel tres leches', 5),
('Churros con Chocolate', @cat_postres, 65.00, 'Churros calientes con chocolate', 10),
('Fresas con Crema', @cat_postres, 70.00, 'Fresas frescas con crema batida', 5);

-- ============================================
-- 7. INGREDIENTES (50+ ingredientes reales)
-- ============================================
INSERT INTO ingredients (code, name, unit, current_stock, min_stock, unit_cost, supplier, category) VALUES
-- MARISCOS
('ING-001', 'Camarón U15 (grande 200g+)', 'kg', 50.00, 10.00, 180.00, 'Pescadería La Costa', 'seafood'),
('ING-002', 'Camarón U21 (mediano 150g)', 'kg', 40.00, 10.00, 140.00, 'Pescadería La Costa', 'seafood'),
('ING-003', 'Camarón U30 (chico 100g)', 'kg', 30.00, 8.00, 110.00, 'Pescadería La Costa', 'seafood'),
('ING-004', 'Pulpo español entero', 'kg', 20.00, 5.00, 200.00, 'Mariscos del Golfo', 'seafood'),
('ING-005', 'Mojarra fresca entera', 'pz', 30.00, 10.00, 45.00, 'Pescadería Central', 'seafood'),
('ING-006', 'Filete de robalo', 'kg', 15.00, 3.00, 220.00, 'Pescadería Central', 'seafood'),
('ING-007', 'Filete de tilapia', 'kg', 25.00, 8.00, 120.00, 'Pescadería Central', 'seafood'),
('ING-008', 'Jaiba entera', 'pz', 25.00, 8.00, 35.00, 'Mariscos del Golfo', 'seafood'),
('ING-009', 'Pulpa de jaiba', 'kg', 10.00, 2.00, 180.00, 'Mariscos del Golfo', 'seafood'),
('ING-010', 'Hueva de naca', 'kg', 10.00, 2.00, 150.00, 'Pescadería La Costa', 'seafood'),
('ING-011', 'Ostiones frescos', 'kg', 15.00, 3.00, 160.00, 'Mariscos del Golfo', 'seafood'),
('ING-012', 'Pulpo bebé', 'kg', 12.00, 3.00, 175.00, 'Mariscos del Golfo', 'seafood'),
('ING-013', 'Calamar limpio', 'kg', 18.00, 5.00, 140.00, 'Pescadería La Costa', 'seafood'),
('ING-014', 'Almejas frescas', 'kg', 10.00, 2.00, 110.00, 'Mariscos del Golfo', 'seafood'),
('ING-015', 'Mejillones', 'kg', 12.00, 3.00, 95.00, 'Mariscos del Golfo', 'seafood'),

-- CHILES Y ESPECIAS
('ING-016', 'Chile guajillo seco', 'kg', 5.00, 1.00, 80.00, 'Mercado Central', 'spices'),
('ING-017', 'Chile chipotle adobado', 'kg', 3.00, 0.50, 120.00, 'Mercado Central', 'spices'),
('ING-018', 'Chile serrano fresco', 'kg', 4.00, 1.00, 25.00, 'Verduras del Campo', 'spices'),
('ING-019', 'Chile jalapeño', 'kg', 4.00, 1.00, 30.00, 'Verduras del Campo', 'spices'),
('ING-020', 'Chile habanero', 'kg', 2.00, 0.30, 85.00, 'Mercado Central', 'spices'),
('ING-021', 'Pimienta negra molida', 'kg', 3.00, 0.50, 150.00, 'Especias Finas', 'spices'),
('ING-022', 'Comino molido', 'kg', 2.00, 0.30, 120.00, 'Especias Finas', 'spices'),
('ING-023', 'Orégano seco', 'kg', 1.50, 0.25, 95.00, 'Especias Finas', 'spices'),
('ING-024', 'Laurel', 'kg', 1.00, 0.20, 110.00, 'Especias Finas', 'spices'),
('ING-025', 'Azafrán', 'g', 50.00, 10.00, 8.00, 'Especias Finas', 'spices'),

-- VEGETALES
('ING-026', 'Ajo fresco', 'kg', 8.00, 2.00, 40.00, 'Verduras del Campo', 'vegetables'),
('ING-027', 'Cebolla blanca', 'kg', 20.00, 5.00, 15.00, 'Verduras del Campo', 'vegetables'),
('ING-028', 'Cebolla morada', 'kg', 10.00, 2.00, 18.00, 'Verduras del Campo', 'vegetables'),
('ING-029', 'Jitomate bola', 'kg', 15.00, 3.00, 20.00, 'Verduras del Campo', 'vegetables'),
('ING-030', 'Limón', 'kg', 20.00, 5.00, 22.00, 'Verduras del Campo', 'vegetables'),
('ING-031', 'Cilantro fresco', 'kg', 5.00, 1.00, 18.00, 'Verduras del Campo', 'vegetables'),
('ING-032', 'Perejil fresco', 'kg', 3.00, 0.50, 25.00, 'Verduras del Campo', 'vegetables'),
('ING-033', 'Pimientos morrones', 'kg', 8.00, 2.00, 35.00, 'Verduras del Campo', 'vegetables'),
('ING-034', 'Zanahoria', 'kg', 10.00, 2.00, 12.00, 'Verduras del Campo', 'vegetables'),
('ING-035', 'Apio', 'kg', 6.00, 1.00, 18.00, 'Verduras del Campo', 'vegetables'),
('ING-036', 'Aguacate', 'kg', 15.00, 3.00, 55.00, 'Verduras del Campo', 'vegetables'),
('ING-037', 'Pepino', 'kg', 8.00, 2.00, 14.00, 'Verduras del Campo', 'vegetables'),

-- LÁCTEOS
('ING-038', 'Mantequilla sin sal', 'kg', 5.00, 1.00, 75.00, 'Lácteos Premium', 'dairy'),
('ING-039', 'Crema ácida', 'l', 8.00, 2.00, 45.00, 'Lácteos Premium', 'dairy'),
('ING-040', 'Queso manchego', 'kg', 6.00, 1.00, 180.00, 'Lácteos Premium', 'dairy'),
('ING-041', 'Queso crema', 'kg', 4.00, 0.80, 95.00, 'Lácteos Premium', 'dairy'),
('ING-042', 'Leche entera', 'l', 10.00, 2.00, 22.00, 'Lácteos Premium', 'dairy'),

-- DESPENSA
('ING-043', 'Aceite vegetal', 'l', 10.00, 2.00, 35.00, 'Abarrotes La Guadalupana', 'pantry'),
('ING-044', 'Aceite de oliva extra virgen', 'l', 5.00, 1.00, 180.00, 'Importados Gourmet', 'pantry'),
('ING-045', 'Vino blanco para cocinar', 'l', 6.00, 1.00, 85.00, 'Licorería del Centro', 'liquor'),
('ING-046', 'Cerveza clara', 'l', 15.00, 3.00, 25.00, 'Licorería del Centro', 'liquor'),
('ING-047', 'Tequila blanco', 'l', 4.00, 0.50, 220.00, 'Licorería del Centro', 'liquor'),
('ING-048', 'Salsa inglesa', 'l', 4.00, 1.00, 65.00, 'Abarrotes La Guadalupana', 'pantry'),
('ING-049', 'Salsa de soya', 'l', 3.00, 0.50, 55.00, 'Abarrotes La Guadalupana', 'pantry'),
('ING-050', 'Clamato', 'l', 12.00, 3.00, 35.00, 'Abarrotes La Guadalupana', 'pantry'),
('ING-051', 'Ketchup', 'l', 6.00, 1.00, 42.00, 'Abarrotes La Guadalupana', 'pantry'),
('ING-052', 'Mayonesa', 'l', 8.00, 2.00, 48.00, 'Abarrotes La Guadalupana', 'pantry'),
('ING-053', 'Harina de trigo', 'kg', 20.00, 5.00, 18.00, 'Abarrotes La Guadalupana', 'pantry'),
('ING-054', 'Pan molido', 'kg', 10.00, 2.00, 35.00, 'Abarrotes La Guadalupana', 'pantry'),
('ING-055', 'Arroz blanco', 'kg', 25.00, 5.00, 22.00, 'Abarrotes La Guadalupana', 'pantry');

-- ============================================
-- 8. RECETAS (Explosión de ingredientes)
-- ============================================

-- Obtener IDs de productos para las recetas
SET @prod_cam_diabla = (SELECT id FROM products WHERE name = 'Camarones a la Diabla' LIMIT 1);
SET @prod_cam_mojo = (SELECT id FROM products WHERE name = 'Camarones al Mojo de Ajo' LIMIT 1);
SET @prod_cam_gratinados = (SELECT id FROM products WHERE name = 'Camarones Gratinados' LIMIT 1);
SET @prod_pulpo_encebollado = (SELECT id FROM products WHERE name = 'Pulpos Encebollados' LIMIT 1);
SET @prod_pulpo_diabla = (SELECT id FROM products WHERE name = 'Pulpos a la Diabla' LIMIT 1);
SET @prod_filete_relleno = (SELECT id FROM products WHERE name = 'Filete Relleno de Mariscos' LIMIT 1);
SET @prod_filete_mojo = (SELECT id FROM products WHERE name = 'Filete al Mojo de Ajo' LIMIT 1);

-- Obtener IDs de ingredientes
SET @ing_camaron_grande = (SELECT id FROM ingredients WHERE code = 'ING-001');
SET @ing_pulpo = (SELECT id FROM ingredients WHERE code = 'ING-004');
SET @ing_filete_robalo = (SELECT id FROM ingredients WHERE code = 'ING-006');
SET @ing_chile_guajillo = (SELECT id FROM ingredients WHERE code = 'ING-016');
SET @ing_chile_chipotle = (SELECT id FROM ingredients WHERE code = 'ING-017');
SET @ing_ajo = (SELECT id FROM ingredients WHERE code = 'ING-026');
SET @ing_cebolla = (SELECT id FROM ingredients WHERE code = 'ING-027');
SET @ing_jitomate = (SELECT id FROM ingredients WHERE code = 'ING-029');
SET @ing_aceite = (SELECT id FROM ingredients WHERE code = 'ING-043');
SET @ing_mantequilla = (SELECT id FROM ingredients WHERE code = 'ING-038');
SET @ing_queso = (SELECT id FROM ingredients WHERE code = 'ING-040');
SET @ing_crema = (SELECT id FROM ingredients WHERE code = 'ING-039');

-- RECETA: Camarones a la Diabla (1 porción)
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
(@prod_cam_diabla, @ing_camaron_grande, 0.200, 'kg', '200g de camarón limpio'),
(@prod_cam_diabla, @ing_chile_guajillo, 0.050, 'kg', '50g de chile guajillo'),
(@prod_cam_diabla, @ing_ajo, 0.030, 'kg', '3 dientes de ajo'),
(@prod_cam_diabla, @ing_cebolla, 0.050, 'kg', '1/4 de cebolla'),
(@prod_cam_diabla, @ing_jitomate, 0.100, 'kg', '1 jitomate mediano'),
(@prod_cam_diabla, @ing_aceite, 0.030, 'l', '30ml de aceite'),
(@prod_cam_diabla, @ing_mantequilla, 0.020, 'kg', '20g de mantequilla');

-- RECETA: Camarones al Mojo de Ajo
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
(@prod_cam_mojo, @ing_camaron_grande, 0.200, 'kg', '200g de camarón'),
(@prod_cam_mojo, @ing_ajo, 0.050, 'kg', '5 dientes de ajo'),
(@prod_cam_mojo, @ing_mantequilla, 0.040, 'kg', '40g de mantequilla'),
(@prod_cam_mojo, @ing_aceite, 0.020, 'l', '20ml de aceite de oliva'),
(@prod_cam_mojo, @ing_cebolla, 0.030, 'kg', 'Cebolla picada fina');

-- RECETA: Camarones Gratinados
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
(@prod_cam_gratinados, @ing_camaron_grande, 0.200, 'kg', '200g de camarón'),
(@prod_cam_gratinados, @ing_queso, 0.080, 'kg', '80g de queso manchego'),
(@prod_cam_gratinados, @ing_crema, 0.050, 'l', '50ml de crema'),
(@prod_cam_gratinados, @ing_ajo, 0.020, 'kg', 'Ajo al gusto'),
(@prod_cam_gratinados, @ing_mantequilla, 0.030, 'kg', 'Para engrasar');

-- RECETA: Pulpos Encebollados
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
(@prod_pulpo_encebollado, @ing_pulpo, 0.300, 'kg', '300g de pulpo cocido'),
(@prod_pulpo_encebollado, @ing_cebolla, 0.150, 'kg', '1 cebolla grande'),
(@prod_pulpo_encebollado, @ing_ajo, 0.020, 'kg', '2 dientes de ajo'),
(@prod_pulpo_encebollado, @ing_aceite, 0.040, 'l', '40ml de aceite'),
(@prod_pulpo_encebollado, @ing_mantequilla, 0.030, 'kg', '30g de mantequilla');

-- RECETA: Pulpos a la Diabla
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
(@prod_pulpo_diabla, @ing_pulpo, 0.300, 'kg', '300g de pulpo cocido'),
(@prod_pulpo_diabla, @ing_chile_guajillo, 0.060, 'kg', '60g de chile'),
(@prod_pulpo_diabla, @ing_chile_chipotle, 0.030, 'kg', 'Chile chipotle'),
(@prod_pulpo_diabla, @ing_ajo, 0.030, 'kg', 'Ajo'),
(@prod_pulpo_diabla, @ing_jitomate, 0.120, 'kg', 'Jitomate'),
(@prod_pulpo_diabla, @ing_cebolla, 0.060, 'kg', 'Cebolla'),
(@prod_pulpo_diabla, @ing_aceite, 0.040, 'l', 'Aceite');

-- RECETA: Filete Relleno de Mariscos
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
(@prod_filete_relleno, @ing_filete_robalo, 0.250, 'kg', 'Filete grande'),
(@prod_filete_relleno, @ing_camaron_grande, 0.100, 'kg', 'Camarón para relleno'),
(@prod_filete_relleno, @ing_pulpo, 0.080, 'kg', 'Pulpo para relleno'),
(@prod_filete_relleno, @ing_queso, 0.060, 'kg', 'Queso para gratinar'),
(@prod_filete_relleno, @ing_crema, 0.040, 'l', 'Crema'),
(@prod_filete_relleno, @ing_ajo, 0.020, 'kg', 'Ajo'),
(@prod_filete_relleno, @ing_mantequilla, 0.030, 'kg', 'Mantequilla');

-- RECETA: Filete al Mojo de Ajo
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
(@prod_filete_mojo, @ing_filete_robalo, 0.250, 'kg', 'Filete limpio'),
(@prod_filete_mojo, @ing_ajo, 0.040, 'kg', '4 dientes grandes'),
(@prod_filete_mojo, @ing_mantequilla, 0.040, 'kg', '40g mantequilla'),
(@prod_filete_mojo, @ing_aceite, 0.025, 'l', 'Aceite de oliva');

-- ============================================
-- 9. VERIFICACIÓN FINAL
-- ============================================
-- Reactivar foreign key checks
SET FOREIGN_KEY_CHECKS = 1;

SELECT 'Menú Mariscos Castillo Cargado Exitosamente!' AS mensaje;
SELECT COUNT(*) AS total_categorias FROM categories;
SELECT COUNT(*) AS total_productos FROM products;
SELECT COUNT(*) AS total_ingredientes FROM ingredients;
SELECT COUNT(*) AS total_recetas FROM recipes;
