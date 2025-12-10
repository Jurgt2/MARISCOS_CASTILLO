-- ============================================
-- BASE DE DATOS: MARISCOS CASTILLO POS
-- Versión: 1.0
-- Fecha: 2025-11-07
-- ============================================

DROP DATABASE IF EXISTS mariscos_castillo_db;
CREATE DATABASE mariscos_castillo_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mariscos_castillo_db;

-- ============================================
-- TABLA: users (Usuarios del sistema)
-- ============================================
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('GERENTE', 'EMPLEADO') NOT NULL DEFAULT 'EMPLEADO',
    active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_role (role)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: tables (Mesas del restaurante)
-- ============================================
CREATE TABLE tables (
    id INT PRIMARY KEY AUTO_INCREMENT,
    table_number INT UNIQUE NOT NULL,
    capacity INT NOT NULL,
    status ENUM('AVAILABLE', 'OCCUPIED', 'RESERVED') DEFAULT 'AVAILABLE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_status (status)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: products (Productos del menú)
-- ============================================
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    image_url VARCHAR(255),
    available BOOLEAN DEFAULT true,
    preparation_time INT DEFAULT 15 COMMENT 'Tiempo en minutos',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_available (available)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: orders (Órdenes)
-- ============================================
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    table_id INT NOT NULL,
    user_id INT NOT NULL,
    status ENUM('PENDING', 'PREPARING', 'READY', 'DELIVERED', 'PAID', 'CANCELLED') DEFAULT 'PENDING',
    total DECIMAL(10, 2) NOT NULL DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (table_id) REFERENCES tables(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_status (status),
    INDEX idx_table (table_id),
    INDEX idx_created (created_at)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: order_items (Items de cada orden)
-- ============================================
CREATE TABLE order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id),
    INDEX idx_order (order_id)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: ingredients (Ingredientes)
-- ============================================
CREATE TABLE ingredients (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    unit VARCHAR(20) NOT NULL COMMENT 'kg, litros, piezas, etc',
    current_stock DECIMAL(10, 2) NOT NULL DEFAULT 0,
    min_stock DECIMAL(10, 2) NOT NULL DEFAULT 0,
    cost_per_unit DECIMAL(10, 2) NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_stock (current_stock)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: recipes (Recetas de productos)
-- ============================================
CREATE TABLE recipes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT NOT NULL,
    ingredient_id INT NOT NULL,
    quantity_needed DECIMAL(10, 3) NOT NULL COMMENT 'Cantidad por porción',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (ingredient_id) REFERENCES ingredients(id),
    UNIQUE KEY unique_recipe (product_id, ingredient_id),
    INDEX idx_product (product_id)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: inventory_movements (Movimientos de inventario)
-- ============================================
CREATE TABLE inventory_movements (
    id INT PRIMARY KEY AUTO_INCREMENT,
    ingredient_id INT NOT NULL,
    movement_type ENUM('IN', 'OUT', 'ADJUSTMENT') NOT NULL,
    quantity DECIMAL(10, 2) NOT NULL,
    cost DECIMAL(10, 2) DEFAULT 0,
    reason VARCHAR(255),
    user_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ingredient_id) REFERENCES ingredients(id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_ingredient (ingredient_id),
    INDEX idx_date (created_at)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: payments (Pagos)
-- ============================================
CREATE TABLE payments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    payment_method ENUM('CASH', 'CARD', 'TRANSFER') NOT NULL,
    status ENUM('PENDING', 'COMPLETED', 'CANCELLED') DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    INDEX idx_order (order_id),
    INDEX idx_method (payment_method)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: invoices (Facturas)
-- ============================================
CREATE TABLE invoices (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    folio VARCHAR(50) UNIQUE NOT NULL,
    customer_name VARCHAR(150),
    customer_rfc VARCHAR(20),
    subtotal DECIMAL(10, 2) NOT NULL,
    tax DECIMAL(10, 2) NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    INDEX idx_folio (folio)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: cash_cuts (Cortes de caja)
-- ============================================
CREATE TABLE cash_cuts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    opening_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    closing_amount DECIMAL(10, 2) DEFAULT 0,
    total_sales DECIMAL(10, 2) DEFAULT 0,
    total_cash DECIMAL(10, 2) DEFAULT 0,
    total_card DECIMAL(10, 2) DEFAULT 0,
    total_transfer DECIMAL(10, 2) DEFAULT 0,
    notes TEXT,
    opened_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_user (user_id),
    INDEX idx_opened (opened_at)
) ENGINE=InnoDB;

-- ============================================
-- TABLA: loyalty_points (Puntos de lealtad)
-- ============================================
CREATE TABLE loyalty_points (
    id INT PRIMARY KEY AUTO_INCREMENT,
    customer_phone VARCHAR(15) UNIQUE NOT NULL,
    customer_name VARCHAR(100),
    points INT DEFAULT 0,
    total_spent DECIMAL(10, 2) DEFAULT 0,
    last_visit TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_phone (customer_phone)
) ENGINE=InnoDB;

-- ============================================
-- INSERTS: USUARIOS
-- Password: castillo123 (bcrypt hash)
-- ============================================
INSERT INTO users (name, email, password, role) VALUES
('Gerente Castillo', 'gerente@castillo.com', '$2b$10$xQZb5qJ8N9K7LmVZX6F4Z.gD3P8hK9mN5tL7vB2wX4yT6qJ9pM3eS', 'GERENTE'),
('Mesero Juan', 'mesero1@castillo.com', '$2b$10$xQZb5qJ8N9K7LmVZX6F4Z.gD3P8hK9mN5tL7vB2wX4yT6qJ9pM3eS', 'EMPLEADO'),
('Mesera María', 'mesera2@castillo.com', '$2b$10$xQZb5qJ8N9K7LmVZX6F4Z.gD3P8hK9mN5tL7vB2wX4yT6qJ9pM3eS', 'EMPLEADO'),
('Chef Pedro', 'chef@castillo.com', '$2b$10$xQZb5qJ8N9K7LmVZX6F4Z.gD3P8hK9mN5tL7vB2wX4yT6qJ9pM3eS', 'EMPLEADO');

-- ============================================
-- INSERTS: MESAS
-- ============================================
INSERT INTO tables (table_number, capacity, status) VALUES
(1, 4, 'AVAILABLE'),
(2, 4, 'AVAILABLE'),
(3, 6, 'AVAILABLE'),
(4, 2, 'AVAILABLE'),
(5, 8, 'AVAILABLE'),
(6, 4, 'AVAILABLE'),
(7, 6, 'AVAILABLE'),
(8, 4, 'AVAILABLE'),
(9, 2, 'AVAILABLE'),
(10, 10, 'AVAILABLE');

-- ============================================
-- INSERTS: PRODUCTOS (80 PRODUCTOS REALES)
-- ============================================

-- CATEGORÍA: MOLCAJETES Y PARRILLADAS (15)
INSERT INTO products (name, description, category, price, preparation_time) VALUES
('Molcajete Castillo 3kg', 'Camarón, pulpo, ostión, pescado, callo de hacha en salsa especial', 'MOLCAJETES', 1250.00, 30),
('Molcajete Mar y Tierra 2kg', 'Camarón, arrachera, costilla, chorizo, queso fundido', 'MOLCAJETES', 980.00, 30),
('Molcajete Familiar 5kg', 'Mix completo de mariscos para toda la familia', 'MOLCAJETES', 1850.00, 35),
('Parrillada Imperial', 'Langosta, camarón gigante, pulpo, ostión gratinado', 'PARRILLADAS', 1550.00, 35),
('Parrillada Castillo', 'Camarón, pescado, pulpo, calamar a las brasas', 'PARRILLADAS', 890.00, 30),
('Parrillada Mixta', 'Mariscos y carnes premium a la parrilla', 'PARRILLADAS', 1120.00, 30),
('Molcajete Verde', 'Mariscos en salsa verde de cilantro picante', 'MOLCAJETES', 850.00, 25),
('Molcajete Rojo', 'Mariscos en salsa roja de chile guajillo', 'MOLCAJETES', 850.00, 25),
('Molcajete Diabla', 'Mariscos en salsa de chile de árbol extra picante', 'MOLCAJETES', 880.00, 25),
('Parrillada de Pulpo', 'Pulpo entero a las brasas con vegetales', 'PARRILLADAS', 680.00, 25),
('Parrillada de Langosta', 'Langosta completa con mantequilla de ajo', 'PARRILLADAS', 1350.00, 30),
('Molcajete Azteca', 'Mariscos con nopales, queso panela y salsa morita', 'MOLCAJETES', 920.00, 28),
('Parrillada Vallarta', 'Mix de pescados y mariscos estilo costa', 'PARRILLADAS', 990.00, 30),
('Molcajete Seafood', 'Langostinos, almejas, mejillones en salsa blanca', 'MOLCAJETES', 1100.00, 32),
('Parrillada Personal', 'Porción individual de mariscos mixtos', 'PARRILLADAS', 420.00, 20);

-- CATEGORÍA: CAMARONES (20)
INSERT INTO products (name, description, category, price, preparation_time) VALUES
('Camarón Cucaracha', 'Camarón entero frito crujiente con salsa especial', 'CAMARONES', 350.00, 15),
('Camarón a la Diabla', 'Camarón en salsa picante de chile de árbol', 'CAMARONES', 320.00, 15),
('Camarón al Mojo de Ajo', 'Camarón salteado en aceite de ajo', 'CAMARONES', 320.00, 15),
('Camarón Empanizado', 'Camarón rebozado con coco y salsa agridulce', 'CAMARONES', 300.00, 15),
('Camarón Zarandeado', 'Camarón abierto en salsa especial asado', 'CAMARONES', 340.00, 20),
('Camarón Relleno', 'Camarón relleno de queso y envuelto en tocino', 'CAMARONES', 380.00, 20),
('Camarón Costa Azul', 'Camarón gratinado con queso manchego', 'CAMARONES', 360.00, 18),
('Camarón al Vapor', 'Camarón cocido al vapor con verduras', 'CAMARONES', 290.00, 12),
('Camarón Aguachile', 'Camarón marinado en limón con chile serrano', 'CAMARONES', 310.00, 10),
('Camarón Borracho', 'Camarón flameado en tequila y cerveza', 'CAMARONES', 340.00, 15),
('Camarón Bangkok', 'Camarón en salsa de tamarindo estilo thai', 'CAMARONES', 360.00, 18),
('Camarón Gobernador', 'Camarón con chile poblano y queso', 'CAMARONES', 350.00, 18),
('Camarón Mantequilla', 'Camarón en salsa de mantequilla y epazote', 'CAMARONES', 330.00, 15),
('Camarón Chipotle', 'Camarón en salsa cremosa de chipotle', 'CAMARONES', 340.00, 15),
('Camarón Tropical', 'Camarón con piña y salsa teriyaki', 'CAMARONES', 350.00, 18),
('Camarón Culichi', 'Camarón en salsa verde de poblano y cilantro', 'CAMARONES', 360.00, 18),
('Camarón Gigante', 'Camarón U12 preparado a tu gusto', 'CAMARONES', 450.00, 20),
('Camarón Mariposa', 'Camarón abierto al grill con mantequilla', 'CAMARONES', 370.00, 18),
('Camarón Vallarta', 'Camarón envuelto en tocino gratinado', 'CAMARONES', 390.00, 20),
('Camarón Mix (3 estilos)', 'Combinación de 3 preparaciones diferentes', 'CAMARONES', 380.00, 20);

-- CATEGORÍA: PESCADOS (15)
INSERT INTO products (name, description, category, price, preparation_time) VALUES
('Pescado Zarandeado', 'Pescado entero asado con salsa especial', 'PESCADOS', 380.00, 25),
('Filete a la Mantequilla', 'Filete de pescado en salsa de mantequilla', 'PESCADOS', 280.00, 15),
('Filete Empanizado', 'Filete rebozado crujiente con papas', 'PESCADOS', 260.00, 15),
('Pescado Frito Entero', 'Mojarra o tilapia frita completa', 'PESCADOS', 250.00, 20),
('Filete al Mojo de Ajo', 'Filete salteado en aceite de ajo', 'PESCADOS', 280.00, 15),
('Pescado a la Talla', 'Pescado mariposa con chile guajillo', 'PESCADOS', 360.00, 25),
('Filete Veracruzano', 'Filete con alcaparras, aceitunas y tomate', 'PESCADOS', 290.00, 18),
('Pescado al Vapor', 'Pescado cocido al vapor con verduras', 'PESCADOS', 270.00, 15),
('Filete Tropical', 'Filete con salsa de mango y habanero', 'PESCADOS', 310.00, 18),
('Pescado Frito Entero Relleno', 'Mojarra rellena de mariscos', 'PESCADOS', 320.00, 25),
('Filete a la Diabla', 'Filete en salsa picante de chile de árbol', 'PESCADOS', 290.00, 15),
('Pescado Culichí', 'Pescado en salsa verde de poblano', 'PESCADOS', 300.00, 18),
('Filete Gratinado', 'Filete cubierto con queso manchego', 'PESCADOS', 310.00, 20),
('Pescado Especial Castillo', 'Pescado en salsa secreta de la casa', 'PESCADOS', 340.00, 20),
('Filete Almendrado', 'Filete con costra de almendra', 'PESCADOS', 320.00, 18);

-- CATEGORÍA: TORRES Y CEVICHES (15)
INSERT INTO products (name, description, category, price, preparation_time) VALUES
('Torre Imperial', 'Camarón, pulpo, ostión, aguacate en capas', 'TORRES', 420.00, 15),
('Torre Castillo', 'Camarón cocido y crudo con pepino', 'TORRES', 350.00, 12),
('Torre de Atún', 'Atún fresco con aguacate y sésamo', 'TORRES', 380.00, 12),
('Torre Mixta', 'Combinación de pescados y mariscos', 'TORRES', 390.00, 15),
('Ceviche de Pescado', 'Pescado marinado en limón con verduras', 'CEVICHES', 180.00, 10),
('Ceviche de Camarón', 'Camarón cocido con pico de gallo', 'CEVICHES', 220.00, 10),
('Ceviche Mixto', 'Pescado, camarón y pulpo marinados', 'CEVICHES', 240.00, 12),
('Ceviche Negro', 'Ceviche con salsa de tinta de calamar', 'CEVICHES', 260.00, 12),
('Ceviche de Pulpo', 'Pulpo cocido marinado con chile serrano', 'CEVICHES', 250.00, 12),
('Torre de Ceviche', 'Ceviche presentado en torre con tostadas', 'TORRES', 280.00, 12),
('Aguachile Verde', 'Camarón crudo en salsa verde picante', 'CEVICHES', 230.00, 10),
('Aguachile Rojo', 'Camarón crudo en salsa roja de chile seco', 'CEVICHES', 230.00, 10),
('Aguachile Negro', 'Camarón en salsa de chile pasilla', 'CEVICHES', 250.00, 10),
('Torre de Aguachile', 'Aguachile en presentación torre', 'TORRES', 320.00, 12),
('Ceviche Acapulco', 'Ceviche estilo guerrerense picante', 'CEVICHES', 210.00, 10);

-- CATEGORÍA: SOPAS Y CALDOS (8)
INSERT INTO products (name, description, category, price, preparation_time) VALUES
('Caldo 7 Mares', 'Caldo con todos los mariscos de la casa', 'CALDOS', 380.00, 25),
('Caldo de Camarón', 'Caldo de camarón con verduras', 'CALDOS', 280.00, 20),
('Caldo de Pescado', 'Caldo de pescado estilo Sinaloa', 'CALDOS', 250.00, 20),
('Caldo de Jaiba', 'Caldo de jaiba entera con verduras', 'CALDOS', 320.00, 25),
('Sopa de Mariscos', 'Crema de mariscos estilo francés', 'SOPAS', 220.00, 18),
('Levanta Muertos', 'Caldo picante de mariscos y cerveza', 'CALDOS', 350.00, 20),
('Caldo Castillo', 'Caldo especial de la casa super completo', 'CALDOS', 420.00, 25),
('Consomé de Camarón', 'Consomé concentrado con camarón', 'CALDOS', 180.00, 15);

-- CATEGORÍA: BEBIDAS (7)
INSERT INTO products (name, description, category, price, preparation_time) VALUES
('Michelada Preparada', 'Cerveza con clamato y chamoy', 'BEBIDAS', 85.00, 5),
('Margarita Clásica', 'Margarita con tequila premium', 'BEBIDAS', 120.00, 5),
('Piña Colada', 'Cóctel de piña y coco', 'BEBIDAS', 110.00, 5),
('Agua de Horchata', 'Agua fresca del día 1L', 'BEBIDAS', 45.00, 2),
('Refresco 600ml', 'Coca Cola, Sprite, Fanta', 'BEBIDAS', 35.00, 2),
('Cerveza Nacional', 'Corona, Modelo, Pacífico', 'BEBIDAS', 50.00, 2),
('Jugo Natural', 'Naranja o toronja recién exprimido', 'BEBIDAS', 55.00, 5);

-- ============================================
-- INSERTS: INGREDIENTES (30)
-- ============================================
INSERT INTO ingredients (name, unit, current_stock, min_stock, cost_per_unit) VALUES
('Camarón Mediano', 'kg', 150.00, 20.00, 180.00),
('Camarón Grande', 'kg', 80.00, 15.00, 250.00),
('Camarón Gigante U12', 'kg', 40.00, 10.00, 380.00),
('Pulpo', 'kg', 60.00, 10.00, 220.00),
('Pescado (Filete)', 'kg', 100.00, 20.00, 120.00),
('Pescado Entero', 'kg', 80.00, 15.00, 90.00),
('Ostión', 'docena', 50.00, 10.00, 120.00),
('Callo de Hacha', 'kg', 30.00, 8.00, 280.00),
('Langosta', 'kg', 20.00, 5.00, 650.00),
('Calamar', 'kg', 45.00, 10.00, 150.00),
('Jaiba', 'kg', 35.00, 8.00, 140.00),
('Atún Fresco', 'kg', 25.00, 5.00, 320.00),
('Chile de Árbol', 'kg', 5.00, 1.00, 80.00),
('Chile Guajillo', 'kg', 4.00, 1.00, 70.00),
('Chile Poblano', 'kg', 8.00, 2.00, 50.00),
('Ajo', 'kg', 10.00, 2.00, 45.00),
('Cebolla', 'kg', 25.00, 5.00, 20.00),
('Tomate', 'kg', 30.00, 8.00, 25.00),
('Limón', 'kg', 40.00, 10.00, 30.00),
('Cilantro', 'kg', 8.00, 2.00, 35.00),
('Aguacate', 'kg', 35.00, 8.00, 60.00),
('Queso Manchego', 'kg', 20.00, 5.00, 180.00),
('Mantequilla', 'kg', 15.00, 3.00, 120.00),
('Aceite', 'litro', 30.00, 10.00, 45.00),
('Sal', 'kg', 50.00, 10.00, 15.00),
('Cerveza', 'litro', 100.00, 20.00, 25.00),
('Tequila', 'litro', 20.00, 5.00, 350.00),
('Tocino', 'kg', 12.00, 3.00, 95.00),
('Pan Molido', 'kg', 10.00, 2.00, 40.00),
('Tortillas', 'kg', 50.00, 10.00, 18.00);

-- ============================================
-- INSERTS: RECETAS (Ejemplos - 40 relaciones)
-- ============================================
INSERT INTO recipes (product_id, ingredient_id, quantity_needed) VALUES
-- Molcajete Castillo 3kg
(1, 1, 0.800), (1, 4, 0.400), (1, 7, 6.000), (1, 5, 0.400), (1, 8, 0.200),
(1, 16, 0.100), (1, 17, 0.150), (1, 13, 0.050), (1, 19, 0.200),

-- Camarón Cucaracha
(16, 1, 0.400), (16, 24, 0.100), (16, 25, 0.020), (16, 13, 0.030),

-- Camarón a la Diabla
(17, 1, 0.400), (17, 13, 0.080), (17, 16, 0.050), (17, 17, 0.100), (17, 24, 0.080),

-- Camarón al Mojo de Ajo
(18, 1, 0.400), (18, 16, 0.150), (18, 23, 0.100), (18, 24, 0.080),

-- Pescado Zarandeado
(31, 6, 1.000), (31, 14, 0.100), (31, 16, 0.080), (31, 19, 0.150), (31, 20, 0.050),

-- Filete a la Mantequilla
(32, 5, 0.300), (32, 23, 0.120), (32, 16, 0.050), (32, 25, 0.020),

-- Torre Imperial
(46, 1, 0.200), (46, 4, 0.150), (46, 7, 3.000), (46, 21, 0.150), (46, 19, 0.100),

-- Caldo 7 Mares
(61, 1, 0.150), (61, 4, 0.100), (61, 5, 0.150), (61, 11, 0.100), (61, 10, 0.100),
(61, 17, 0.100), (61, 18, 0.100), (61, 20, 0.030);

-- ============================================
-- DATOS INICIALES DE PRUEBA
-- ============================================

-- Crear una orden de ejemplo
INSERT INTO orders (table_id, user_id, status, total, notes) VALUES
(1, 2, 'PENDING', 0, 'Sin cebolla por favor');

-- Items de la orden
INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal) VALUES
(1, 16, 2, 350.00, 700.00),
(1, 68, 2, 85.00, 170.00);

-- Actualizar total de la orden
UPDATE orders SET total = 870.00 WHERE id = 1;

-- Actualizar mesa como ocupada
UPDATE tables SET status = 'OCCUPIED' WHERE id = 1;

-- ============================================
-- VISTAS ÚTILES
-- ============================================

CREATE VIEW v_active_orders AS
SELECT 
    o.id,
    o.table_id,
    t.table_number,
    o.user_id,
    u.name as waiter_name,
    o.status,
    o.total,
    o.notes,
    o.created_at,
    COUNT(oi.id) as items_count
FROM orders o
JOIN tables t ON o.table_id = t.id
JOIN users u ON o.user_id = u.id
LEFT JOIN order_items oi ON o.id = oi.order_id
WHERE o.status IN ('PENDING', 'PREPARING', 'READY', 'DELIVERED')
GROUP BY o.id;

CREATE VIEW v_low_stock_ingredients AS
SELECT 
    id,
    name,
    unit,
    current_stock,
    min_stock,
    cost_per_unit,
    ROUND((current_stock / min_stock) * 100, 2) as stock_percentage
FROM ingredients
WHERE current_stock <= min_stock
ORDER BY stock_percentage ASC;

CREATE VIEW v_daily_sales AS
SELECT 
    DATE(o.created_at) as sale_date,
    COUNT(o.id) as total_orders,
    SUM(o.total) as total_sales,
    AVG(o.total) as average_ticket
FROM orders o
WHERE o.status = 'PAID'
GROUP BY DATE(o.created_at)
ORDER BY sale_date DESC;

-- ============================================
-- PROCEDIMIENTOS ALMACENADOS
-- ============================================

DELIMITER //

CREATE PROCEDURE sp_close_cash_cut(
    IN p_cut_id INT,
    IN p_closing_amount DECIMAL(10,2)
)
BEGIN
    DECLARE v_total_sales DECIMAL(10,2);
    DECLARE v_total_cash DECIMAL(10,2);
    DECLARE v_total_card DECIMAL(10,2);
    DECLARE v_total_transfer DECIMAL(10,2);
    
    -- Calcular totales del día
    SELECT 
        COALESCE(SUM(o.total), 0),
        COALESCE(SUM(CASE WHEN p.payment_method = 'CASH' THEN p.amount ELSE 0 END), 0),
        COALESCE(SUM(CASE WHEN p.payment_method = 'CARD' THEN p.amount ELSE 0 END), 0),
        COALESCE(SUM(CASE WHEN p.payment_method = 'TRANSFER' THEN p.amount ELSE 0 END), 0)
    INTO v_total_sales, v_total_cash, v_total_card, v_total_transfer
    FROM orders o
    LEFT JOIN payments p ON o.id = p.order_id
    WHERE o.status = 'PAID'
    AND DATE(o.created_at) = CURDATE();
    
    -- Actualizar corte
    UPDATE cash_cuts
    SET closing_amount = p_closing_amount,
        total_sales = v_total_sales,
        total_cash = v_total_cash,
        total_card = v_total_card,
        total_transfer = v_total_transfer,
        closed_at = NOW()
    WHERE id = p_cut_id;
END //

DELIMITER ;

-- ============================================
-- TRIGGERS
-- ============================================

DELIMITER //

CREATE TRIGGER tr_update_table_status_after_order
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    UPDATE tables SET status = 'OCCUPIED' WHERE id = NEW.table_id;
END //

CREATE TRIGGER tr_update_table_status_after_payment
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF NEW.status = 'PAID' THEN
        UPDATE tables SET status = 'AVAILABLE' WHERE id = NEW.table_id;
    END IF;
END //

DELIMITER ;

-- ============================================
-- PERMISOS Y USUARIOS
-- ============================================

-- Crear usuario de aplicación (opcional)
-- CREATE USER 'castillo_app'@'localhost' IDENTIFIED BY 'castillo_secure_2025';
-- GRANT ALL PRIVILEGES ON mariscos_castillo_db.* TO 'castillo_app'@'localhost';
-- FLUSH PRIVILEGES;

-- ============================================
-- FIN DEL SCRIPT
-- ============================================

SELECT 'Base de datos MARISCOS CASTILLO creada exitosamente!' as mensaje;
SELECT COUNT(*) as total_productos FROM products;
SELECT COUNT(*) as total_ingredientes FROM ingredients;
SELECT COUNT(*) as total_mesas FROM tables;
