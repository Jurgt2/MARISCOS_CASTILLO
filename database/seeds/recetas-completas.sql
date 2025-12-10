-- ============================================
-- RECETAS COMPLETAS - MARISCOS CASTILLO
-- Explosión de ingredientes para 20 platillos principales
-- ============================================

USE mariscos_castillo_db;

-- Primero cargamos los 55 ingredientes con stock inicial
INSERT INTO ingredients (code, name, unit, current_stock, min_stock, unit_cost, supplier, category) VALUES
-- MARISCOS
('ING-001', 'Camarón U15 (grande)', 'kg', 50.000, 10.000, 280.00, 'Pescados del Golfo', 'seafood'),
('ING-002', 'Camarón U21 (mediano)', 'kg', 40.000, 10.000, 220.00, 'Pescados del Golfo', 'seafood'),
('ING-003', 'Pulpo español', 'kg', 30.000, 5.000, 320.00, 'Mariscos Frescos SA', 'seafood'),
('ING-004', 'Mojarra fresca', 'kg', 25.000, 5.000, 85.00, 'Pescados del Golfo', 'seafood'),
('ING-005', 'Filete de robalo', 'kg', 20.000, 5.000, 180.00, 'Pescados del Golfo', 'seafood'),
('ING-006', 'Jaiba limpia', 'kg', 15.000, 3.000, 150.00, 'Mariscos Frescos SA', 'seafood'),
('ING-007', 'Hueva de pescado', 'kg', 10.000, 2.000, 120.00, 'Pescados del Golfo', 'seafood'),
('ING-008', 'Ostiones frescos', 'pz', 200.000, 30.000, 8.00, 'Mariscos Frescos SA', 'seafood'),
('ING-009', 'Calamar limpio', 'kg', 12.000, 3.000, 140.00, 'Mariscos Frescos SA', 'seafood'),
('ING-010', 'Almejas frescas', 'kg', 10.000, 2.000, 95.00, 'Mariscos Frescos SA', 'seafood'),

-- CHILES Y ESPECIAS  
('ING-011', 'Chile guajillo', 'kg', 3.000, 0.500, 80.00, 'Abarrotes Central', 'spices'),
('ING-012', 'Chile de árbol', 'kg', 2.000, 0.300, 120.00, 'Abarrotes Central', 'spices'),
('ING-013', 'Chile chipotle', 'kg', 1.500, 0.300, 150.00, 'Abarrotes Central', 'spices'),
('ING-014', 'Chile serrano fresco', 'kg', 2.000, 0.500, 35.00, 'Verduras Frescas', 'vegetables'),
('ING-015', 'Chile jalapeño', 'kg', 1.500, 0.300, 40.00, 'Verduras Frescas', 'vegetables'),
('ING-016', 'Pimienta negra molida', 'kg', 1.000, 0.200, 250.00, 'Abarrotes Central', 'spices'),
('ING-017', 'Comino molido', 'kg', 0.800, 0.150, 180.00, 'Abarrotes Central', 'spices'),
('ING-018', 'Orégano seco', 'kg', 0.500, 0.100, 200.00, 'Abarrotes Central', 'spices'),
('ING-019', 'Hojas de laurel', 'kg', 0.300, 0.050, 150.00, 'Abarrotes Central', 'spices'),
('ING-020', 'Azafrán', 'kg', 0.050, 0.010, 2500.00, 'Especias Premium', 'spices'),

-- VERDURAS
('ING-021', 'Ajo fresco', 'kg', 5.000, 1.000, 45.00, 'Verduras Frescas', 'vegetables'),
('ING-022', 'Cebolla blanca', 'kg', 10.000, 2.000, 18.00, 'Verduras Frescas', 'vegetables'),
('ING-023', 'Cebolla morada', 'kg', 5.000, 1.000, 22.00, 'Verduras Frescas', 'vegetables'),
('ING-024', 'Jitomate bola', 'kg', 15.000, 3.000, 25.00, 'Verduras Frescas', 'vegetables'),
('ING-025', 'Limón verde', 'kg', 10.000, 2.000, 20.00, 'Verduras Frescas', 'vegetables'),
('ING-026', 'Cilantro fresco', 'kg', 3.000, 0.500, 15.00, 'Verduras Frescas', 'vegetables'),
('ING-027', 'Perejil fresco', 'kg', 2.000, 0.300, 18.00, 'Verduras Frescas', 'vegetables'),
('ING-028', 'Pimiento morrón rojo', 'kg', 4.000, 0.800, 38.00, 'Verduras Frescas', 'vegetables'),
('ING-029', 'Zanahoria', 'kg', 6.000, 1.000, 12.00, 'Verduras Frescas', 'vegetables'),
('ING-030', 'Apio', 'kg', 3.000, 0.500, 22.00, 'Verduras Frescas', 'vegetables'),

-- LÁCTEOS
('ING-031', 'Mantequilla sin sal', 'kg', 8.000, 2.000, 95.00, 'Lácteos del Norte', 'dairy'),
('ING-032', 'Crema ácida', 'l', 5.000, 1.000, 55.00, 'Lácteos del Norte', 'dairy'),
('ING-033', 'Queso manchego rallado', 'kg', 6.000, 1.000, 180.00, 'Lácteos del Norte', 'dairy'),
('ING-034', 'Queso crema', 'kg', 3.000, 0.500, 95.00, 'Lácteos del Norte', 'dairy'),
('ING-035', 'Leche entera', 'l', 10.000, 2.000, 22.00, 'Lácteos del Norte', 'dairy'),

-- DESPENSA
('ING-036', 'Aceite vegetal', 'l', 15.000, 3.000, 35.00, 'Abarrotes Central', 'pantry'),
('ING-037', 'Aceite de oliva extra virgen', 'l', 5.000, 1.000, 180.00, 'Abarrotes Central', 'pantry'),
('ING-038', 'Salsa inglesa', 'l', 3.000, 0.500, 65.00, 'Abarrotes Central', 'pantry'),
('ING-039', 'Salsa soya', 'l', 2.000, 0.500, 45.00, 'Abarrotes Central', 'pantry'),
('ING-040', 'Clamato', 'l', 20.000, 5.000, 28.00, 'Abarrotes Central', 'pantry'),
('ING-041', 'Salsa Tabasco', 'l', 2.000, 0.300, 85.00, 'Abarrotes Central', 'pantry'),
('ING-042', 'Ketchup', 'l', 3.000, 0.500, 35.00, 'Abarrotes Central', 'pantry'),
('ING-043', 'Mayonesa', 'l', 5.000, 1.000, 48.00, 'Abarrotes Central', 'pantry'),
('ING-044', 'Harina de trigo', 'kg', 10.000, 2.000, 18.00, 'Abarrotes Central', 'pantry'),
('ING-045', 'Pan molido', 'kg', 5.000, 1.000, 35.00, 'Abarrotes Central', 'pantry'),
('ING-046', 'Arroz blanco', 'kg', 20.000, 5.000, 22.00, 'Abarrotes Central', 'pantry'),
('ING-047', 'Frijoles negros', 'kg', 15.000, 3.000, 28.00, 'Abarrotes Central', 'pantry'),
('ING-048', 'Sal de mar', 'kg', 10.000, 2.000, 8.00, 'Abarrotes Central', 'pantry'),
('ING-049', 'Aceitunas verdes', 'kg', 2.000, 0.300, 85.00, 'Abarrotes Central', 'pantry'),
('ING-050', 'Alcaparras', 'kg', 1.000, 0.200, 120.00, 'Abarrotes Central', 'pantry'),

-- LICORES
('ING-051', 'Vino blanco para cocinar', 'l', 5.000, 1.000, 95.00, 'Licores y Vinos', 'liquor'),
('ING-052', 'Tequila blanco', 'l', 3.000, 0.500, 280.00, 'Licores y Vinos', 'liquor'),
('ING-053', 'Cerveza clara', 'l', 10.000, 2.000, 18.00, 'Licores y Vinos', 'liquor'),

-- OTROS
('ING-054', 'Caldo de pescado concentrado', 'l', 5.000, 1.000, 55.00, 'Abarrotes Central', 'pantry'),
('ING-055', 'Tocino ahumado', 'kg', 5.000, 1.000, 95.00, 'Carnes Premium', 'pantry')
ON DUPLICATE KEY UPDATE 
  current_stock = VALUES(current_stock),
  min_stock = VALUES(min_stock),
  unit_cost = VALUES(unit_cost);

-- ============================================
-- RECETAS: 20 PLATILLOS PRINCIPALES
-- ============================================

-- CAMARONES A LA DIABLA
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Camarones a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-001'), 0.200, 'kg', 'Camarones grandes limpios'),
((SELECT id FROM products WHERE name = 'Camarones a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-011'), 0.050, 'kg', 'Chile guajillo hidratado'),
((SELECT id FROM products WHERE name = 'Camarones a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-012'), 0.020, 'kg', 'Chile de árbol'),
((SELECT id FROM products WHERE name = 'Camarones a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.030, 'kg', 'Ajo picado'),
((SELECT id FROM products WHERE name = 'Camarones a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-022'), 0.050, 'kg', 'Cebolla blanca'),
((SELECT id FROM products WHERE name = 'Camarones a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-024'), 0.100, 'kg', 'Jitomate'),
((SELECT id FROM products WHERE name = 'Camarones a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-036'), 0.030, 'l', 'Aceite'),
((SELECT id FROM products WHERE name = 'Camarones a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-031'), 0.020, 'kg', 'Mantequilla');

-- CAMARONES AL MOJO DE AJO
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Camarones al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-001'), 0.200, 'kg', 'Camarones grandes'),
((SELECT id FROM products WHERE name = 'Camarones al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.080, 'kg', 'Ajo en láminas'),
((SELECT id FROM products WHERE name = 'Camarones al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-031'), 0.050, 'kg', 'Mantequilla'),
((SELECT id FROM products WHERE name = 'Camarones al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-037'), 0.030, 'l', 'Aceite de oliva'),
((SELECT id FROM products WHERE name = 'Camarones al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-025'), 0.020, 'kg', 'Limón'),
((SELECT id FROM products WHERE name = 'Camarones al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-027'), 0.010, 'kg', 'Perejil');

-- CAMARONES GRATINADOS
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Camarones Gratinados' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-001'), 0.200, 'kg', 'Camarones grandes'),
((SELECT id FROM products WHERE name = 'Camarones Gratinados' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-033'), 0.150, 'kg', 'Queso manchego rallado'),
((SELECT id FROM products WHERE name = 'Camarones Gratinados' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-032'), 0.050, 'l', 'Crema'),
((SELECT id FROM products WHERE name = 'Camarones Gratinados' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-031'), 0.030, 'kg', 'Mantequilla'),
((SELECT id FROM products WHERE name = 'Camarones Gratinados' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.020, 'kg', 'Ajo');

-- PULPOS A LA DIABLA
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Pulpos a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-003'), 0.250, 'kg', 'Pulpo cocido'),
((SELECT id FROM products WHERE name = 'Pulpos a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-011'), 0.050, 'kg', 'Chile guajillo'),
((SELECT id FROM products WHERE name = 'Pulpos a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-012'), 0.020, 'kg', 'Chile de árbol'),
((SELECT id FROM products WHERE name = 'Pulpos a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.030, 'kg', 'Ajo'),
((SELECT id FROM products WHERE name = 'Pulpos a la Diabla' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-024'), 0.100, 'kg', 'Jitomate');

-- PULPOS AL MOJO DE AJO
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Pulpos al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-003'), 0.250, 'kg', 'Pulpo cocido'),
((SELECT id FROM products WHERE name = 'Pulpos al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.080, 'kg', 'Ajo en láminas'),
((SELECT id FROM products WHERE name = 'Pulpos al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-031'), 0.050, 'kg', 'Mantequilla'),
((SELECT id FROM products WHERE name = 'Pulpos al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-037'), 0.030, 'l', 'Aceite de oliva');

-- PULPOS ENCEBOLLADOS
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Pulpos Encebollados' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-003'), 0.250, 'kg', 'Pulpo cocido'),
((SELECT id FROM products WHERE name = 'Pulpos Encebollados' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-023'), 0.150, 'kg', 'Cebolla morada'),
((SELECT id FROM products WHERE name = 'Pulpos Encebollados' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.020, 'kg', 'Ajo'),
((SELECT id FROM products WHERE name = 'Pulpos Encebollados' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-031'), 0.030, 'kg', 'Mantequilla');

-- FILETE EMPANIZADO
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Filete Empanizado' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-005'), 0.200, 'kg', 'Filete de robalo'),
((SELECT id FROM products WHERE name = 'Filete Empanizado' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-045'), 0.080, 'kg', 'Pan molido'),
((SELECT id FROM products WHERE name = 'Filete Empanizado' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-044'), 0.050, 'kg', 'Harina'),
((SELECT id FROM products WHERE name = 'Filete Empanizado' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-036'), 0.100, 'l', 'Aceite para freír');

-- FILETE AL MOJO DE AJO
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Filete al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-005'), 0.200, 'kg', 'Filete de robalo'),
((SELECT id FROM products WHERE name = 'Filete al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.080, 'kg', 'Ajo en láminas'),
((SELECT id FROM products WHERE name = 'Filete al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-031'), 0.050, 'kg', 'Mantequilla'),
((SELECT id FROM products WHERE name = 'Filete al Mojo de Ajo' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-037'), 0.030, 'l', 'Aceite de oliva');

-- FILETE RELLENO DE MARISCOS
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Filete Relleno de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-005'), 0.200, 'kg', 'Filete de robalo'),
((SELECT id FROM products WHERE name = 'Filete Relleno de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-002'), 0.080, 'kg', 'Camarón mediano picado'),
((SELECT id FROM products WHERE name = 'Filete Relleno de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-003'), 0.050, 'kg', 'Pulpo picado'),
((SELECT id FROM products WHERE name = 'Filete Relleno de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-033'), 0.100, 'kg', 'Queso manchego'),
((SELECT id FROM products WHERE name = 'Filete Relleno de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-032'), 0.050, 'l', 'Crema');

-- SOPA DE MARISCOS
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Sopa de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-002'), 0.100, 'kg', 'Camarón'),
((SELECT id FROM products WHERE name = 'Sopa de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-003'), 0.080, 'kg', 'Pulpo'),
((SELECT id FROM products WHERE name = 'Sopa de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-005'), 0.080, 'kg', 'Pescado'),
((SELECT id FROM products WHERE name = 'Sopa de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-010'), 0.050, 'kg', 'Almejas'),
((SELECT id FROM products WHERE name = 'Sopa de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-054'), 0.500, 'l', 'Caldo de pescado'),
((SELECT id FROM products WHERE name = 'Sopa de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-024'), 0.100, 'kg', 'Jitomate'),
((SELECT id FROM products WHERE name = 'Sopa de Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-022'), 0.050, 'kg', 'Cebolla');

-- CALDO DE CAMARÓN
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Caldo de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-002'), 0.150, 'kg', 'Camarón con cabeza'),
((SELECT id FROM products WHERE name = 'Caldo de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-029'), 0.080, 'kg', 'Zanahoria'),
((SELECT id FROM products WHERE name = 'Caldo de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-030'), 0.050, 'kg', 'Apio'),
((SELECT id FROM products WHERE name = 'Caldo de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-022'), 0.050, 'kg', 'Cebolla'),
((SELECT id FROM products WHERE name = 'Caldo de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-026'), 0.020, 'kg', 'Cilantro');

-- CHILPACHOLE DE JAIBA
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Chilpachole de Jaiba' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-006'), 0.200, 'kg', 'Jaiba limpia'),
((SELECT id FROM products WHERE name = 'Chilpachole de Jaiba' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-011'), 0.050, 'kg', 'Chile guajillo'),
((SELECT id FROM products WHERE name = 'Chilpachole de Jaiba' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-024'), 0.100, 'kg', 'Jitomate'),
((SELECT id FROM products WHERE name = 'Chilpachole de Jaiba' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.030, 'kg', 'Ajo'),
((SELECT id FROM products WHERE name = 'Chilpachole de Jaiba' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-018'), 0.010, 'kg', 'Orégano');

-- COCTEL DE CAMARÓN GRANDE
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Coctel de Camarón Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-001'), 0.180, 'kg', 'Camarón cocido grande'),
((SELECT id FROM products WHERE name = 'Coctel de Camarón Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-040'), 0.200, 'l', 'Clamato'),
((SELECT id FROM products WHERE name = 'Coctel de Camarón Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-042'), 0.030, 'l', 'Ketchup'),
((SELECT id FROM products WHERE name = 'Coctel de Camarón Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-025'), 0.030, 'kg', 'Limón'),
((SELECT id FROM products WHERE name = 'Coctel de Camarón Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-026'), 0.020, 'kg', 'Cilantro'),
((SELECT id FROM products WHERE name = 'Coctel de Camarón Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-022'), 0.040, 'kg', 'Cebolla picada');

-- COCTEL CAMPECHANA GRANDE
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Coctel Campechana Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-002'), 0.100, 'kg', 'Camarón cocido'),
((SELECT id FROM products WHERE name = 'Coctel Campechana Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-003'), 0.080, 'kg', 'Pulpo cocido'),
((SELECT id FROM products WHERE name = 'Coctel Campechana Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-008'), 6.000, 'pz', 'Ostiones'),
((SELECT id FROM products WHERE name = 'Coctel Campechana Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-040'), 0.200, 'l', 'Clamato'),
((SELECT id FROM products WHERE name = 'Coctel Campechana Grande' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-025'), 0.030, 'kg', 'Limón');

-- AGUACHILE
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Aguachile' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-001'), 0.180, 'kg', 'Camarón crudo pelado'),
((SELECT id FROM products WHERE name = 'Aguachile' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-025'), 0.100, 'kg', 'Limón'),
((SELECT id FROM products WHERE name = 'Aguachile' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-014'), 0.050, 'kg', 'Chile serrano'),
((SELECT id FROM products WHERE name = 'Aguachile' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-026'), 0.030, 'kg', 'Cilantro'),
((SELECT id FROM products WHERE name = 'Aguachile' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-023'), 0.050, 'kg', 'Cebolla morada');

-- TACOS DE CAMARÓN
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Tacos de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-002'), 0.150, 'kg', 'Camarón'),
((SELECT id FROM products WHERE name = 'Tacos de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-045'), 0.050, 'kg', 'Pan molido para capeado'),
((SELECT id FROM products WHERE name = 'Tacos de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-036'), 0.050, 'l', 'Aceite'),
((SELECT id FROM products WHERE name = 'Tacos de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-026'), 0.020, 'kg', 'Cilantro'),
((SELECT id FROM products WHERE name = 'Tacos de Camarón' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-022'), 0.030, 'kg', 'Cebolla');

-- ALMEJAS GRATINADAS
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Almejas Gratinadas' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-010'), 0.250, 'kg', 'Almejas frescas'),
((SELECT id FROM products WHERE name = 'Almejas Gratinadas' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-033'), 0.120, 'kg', 'Queso manchego'),
((SELECT id FROM products WHERE name = 'Almejas Gratinadas' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.030, 'kg', 'Ajo picado'),
((SELECT id FROM products WHERE name = 'Almejas Gratinadas' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-031'), 0.040, 'kg', 'Mantequilla');

-- ARROZ CON MARISCOS
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Arroz con Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-046'), 0.150, 'kg', 'Arroz'),
((SELECT id FROM products WHERE name = 'Arroz con Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-002'), 0.100, 'kg', 'Camarón'),
((SELECT id FROM products WHERE name = 'Arroz con Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-003'), 0.080, 'kg', 'Pulpo'),
((SELECT id FROM products WHERE name = 'Arroz con Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-005'), 0.080, 'kg', 'Pescado'),
((SELECT id FROM products WHERE name = 'Arroz con Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-054'), 0.400, 'l', 'Caldo de pescado'),
((SELECT id FROM products WHERE name = 'Arroz con Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-024'), 0.100, 'kg', 'Jitomate'),
((SELECT id FROM products WHERE name = 'Arroz con Mariscos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-028'), 0.050, 'kg', 'Pimiento morrón');

-- CAMARONES BORRACHOS
INSERT INTO recipes (product_id, ingredient_id, quantity, unit, notes) VALUES
((SELECT id FROM products WHERE name = 'Camarones Borrachos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-001'), 0.200, 'kg', 'Camarón grande'),
((SELECT id FROM products WHERE name = 'Camarones Borrachos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-052'), 0.050, 'l', 'Tequila'),
((SELECT id FROM products WHERE name = 'Camarones Borrachos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-031'), 0.040, 'kg', 'Mantequilla'),
((SELECT id FROM products WHERE name = 'Camarones Borrachos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-021'), 0.030, 'kg', 'Ajo'),
((SELECT id FROM products WHERE name = 'Camarones Borrachos' LIMIT 1), (SELECT id FROM ingredients WHERE code = 'ING-025'), 0.020, 'kg', 'Limón');

SELECT '✅ Recetas cargadas exitosamente!' AS mensaje;
SELECT COUNT(DISTINCT product_id) AS productos_con_receta FROM recipes;
SELECT COUNT(*) AS total_ingredientes_en_recetas FROM recipes;
