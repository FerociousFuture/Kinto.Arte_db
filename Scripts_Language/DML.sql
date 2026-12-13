-- ============================================================================
-- Total de registros: 129
-- ============================================================================

USE kinto_arte_db;

-- ----------------------------------------------------------------------------
-- 1. CATEGORIAS (6 registros)
-- ----------------------------------------------------------------------------
INSERT INTO categorias (nombre, descripcion) VALUES
('Figuras navideñas', 'Figuras decorativas de temporada navideña en impresión 3D'),
('Llaveros', 'Llaveros temáticos, articulados y personalizados'),
('Esferas personalizadas', 'Esferas navideñas decorativas con nombre personalizado'),
('Cortadores de galletas', 'Moldes cortadores temáticos y personalizados para repostería'),
('Detalles y macetas', 'Piezas decorativas, macetas tipo bloque y regalos especiales'),
('Temporada y colecciones', 'Ediciones especiales, sets temáticos y piezas coleccionables');

-- ----------------------------------------------------------------------------
-- 2. INSUMOS (12 registros)
-- ----------------------------------------------------------------------------
INSERT INTO insumos (nombre, unidad_medida, stock_actual, stock_minimo, costo_unitario) VALUES
('Filamento PLA Rojo', 'kg', 9.50, 2.00, 320.00),
('Filamento PLA Blanco/Crema', 'kg', 12.40, 3.00, 310.00),
('Filamento PLA Café/Madera', 'kg', 7.80, 2.00, 340.00),
('Filamento PLA Verde', 'kg', 8.20, 2.00, 320.00),
('Filamento PLA Rosa/Pastel', 'kg', 5.60, 1.50, 330.00),
('Filamento PLA Negro', 'kg', 10.20, 2.00, 310.00),
('Filamento PLA Azul Cielo', 'kg', 6.10, 1.50, 325.00),
('Filamento PLA Naranja', 'kg', 5.40, 1.50, 325.00),
('Filamento PLA Morado', 'kg', 4.90, 1.50, 330.00),
('Filamento PLA Amarillo', 'kg', 5.20, 1.50, 320.00),
('Argolla metálica para llavero', 'pz', 320.00, 50.00, 2.50),
('Listón decorativo para esfera', 'm', 55.00, 10.00, 4.00);

-- ----------------------------------------------------------------------------
-- 3. PRODUCTOS (24 registroscategorias)
-- ----------------------------------------------------------------------------
INSERT INTO productos (
    id_categoria, codigo_catalogo, nombre, medida_o_formato,
    textura_o_acabado, es_personalizable, precio_mayoreo, precio_venta_rec, minimo_mayoreo, activo
) VALUES
(1, 'KIN-P2-49', 'Casca nueces', '22 cm', 'Mate liso', FALSE, 90.00, 200.00, 6, TRUE),
(1, 'KIN-P2-50', 'Casca nueces', '12 cm', 'Estriado / detalle', FALSE, 55.00, 90.00, 6, TRUE),
(1, 'KIN-P2-51', 'Reno texturizado', '12 cm', 'Texturizado acanalado', FALSE, 92.00, 170.00, 6, TRUE),
(1, 'KIN-P2-52', 'Reno', '12 cm', 'Texturizado acanalado', FALSE, 85.00, 150.00, 6, TRUE),
(1, 'KIN-P3-49', 'Casca nueces detallado', '17 cm', 'Detallado', FALSE, 80.00, 160.00, 6, TRUE),
(1, 'KIN-P3-50', 'Arbol de navidad', '15 cm', 'Acanalado', FALSE, 55.00, 90.00, 6, TRUE),
(1, 'KIN-P3-51', 'Kit de figuras navideñas', '12, 11 y 10 cm', 'Acanalado / set', FALSE, 92.00, 170.00, 6, TRUE),
(1, 'KIN-P3-52', 'Arbol con escamas', '15 cm', 'Escamas con estrella', FALSE, 110.00, 160.00, 6, TRUE),
(1, 'KIN-P4-49', 'Arbol espiral con textura', '15 cm', 'Espiral con textura', FALSE, 95.00, 150.00, 6, TRUE),
(1, 'KIN-P4-50', 'Arbol espiral', '15 cm', 'Espiral liso', FALSE, 95.00, 150.00, 6, TRUE),
(1, 'KIN-P4-51', 'Oso polar', '7 cm', 'Estándar', FALSE, 55.00, 80.00, 6, TRUE),
(1, 'KIN-P4-52', 'Santa Clause', '7 cm', 'Estándar', FALSE, 72.00, 95.00, 6, TRUE),
(2, 'KIN-IMG-LLV01', 'Llaveros de la semana', 'Varios modelos', 'Articulado / personajes', TRUE, 35.00, 55.00, 6, TRUE),
(3, 'KIN-IMG-ESF01', 'Esfera navideña personalizada', 'Estándar colgante', 'Multicolor con nombre', TRUE, 45.00, 75.00, 6, TRUE),
(2, 'KIN-IMG-MAR01', 'Llavero del mar', 'Varios modelos marinos', 'Articulado', FALSE, 35.00, 55.00, 6, TRUE),
(5, 'KIN-IMG-FLO01', 'Maceta floral tipo bloque', 'Escritorio', 'Ensamble tipo bloque', TRUE, 65.00, 110.00, 6, TRUE),
(4, 'KIN-IMG-GAL01', 'Cortadores de galletas personalizados', 'Set / unidad', 'Borde de corte', TRUE, 38.00, 65.00, 6, TRUE),
(2, 'KIN-IMG-NOM01', 'Llavero con nombre personalizado', 'Nombre en relieve', 'Doble capa / color', TRUE, 32.00, 50.00, 6, TRUE),
(2, 'KIN-IMG-MNC01', 'Llavero estilo Minecraft', 'Articulado', 'Pixel / articulado', FALSE, 35.00, 50.00, 6, TRUE),
(2, 'KIN-IMG-TAMA01', 'Llavero tipo Tamagotchi', 'Portátil', 'Carcasa con detalle', TRUE, 36.00, 58.00, 6, TRUE),
(3, 'KIN-IMG-ESF02', 'Esfera navideña nombre doble capa', 'Colgante', 'Relieve multicolor', TRUE, 48.00, 80.00, 6, TRUE),
(4, 'KIN-IMG-GAL02', 'Cortador galleta personaje tierno', 'Unidad', 'Borde limpio', TRUE, 35.00, 60.00, 6, TRUE),
(5, 'KIN-IMG-FLO02', 'Maceta bloque flor amarilla', 'Escritorio', 'Bloque con flores', FALSE, 68.00, 115.00, 6, TRUE),
(6, 'KIN-IMG-SET01', 'Pack 6 llaveros temáticos', '6 piezas', 'Surtido', FALSE, 180.00, 270.00, 6, FALSE);

-- ----------------------------------------------------------------------------
-- 4. PRODUCTO_INSUMO (33 registros)
-- ----------------------------------------------------------------------------
INSERT INTO producto_insumo (id_producto, id_insumo, cantidad_por_pieza) VALUES
(1, 1, 0.140), (2, 2, 0.065), (3, 3, 0.095), (4, 3, 0.085),
(5, 2, 0.110), (6, 4, 0.070), (7, 2, 0.120), (8, 2, 0.130),
(9, 3, 0.105), (10, 4, 0.100), (11, 2, 0.045), (12, 1, 0.055),
(13, 6, 0.030), (13, 11, 1.000),
(14, 1, 0.045), (14, 12, 0.250),
(15, 7, 0.035), (15, 11, 1.000),
(16, 10, 0.060), (16, 4, 0.030),
(17, 5, 0.040),
(18, 5, 0.025), (18, 11, 1.000),
(19, 4, 0.035), (19, 11, 1.000),
(20, 9, 0.032), (20, 11, 1.000),
(21, 1, 0.050), (21, 12, 0.300),
(22, 5, 0.038),
(23, 10, 0.065), (23, 4, 0.035),
(24, 11, 6.000);

-- ----------------------------------------------------------------------------
-- 5. CLIENTES (14 registros)
-- ----------------------------------------------------------------------------
INSERT INTO clientes (nombre, tipo, telefono, municipio) VALUES
('Karla Mendoza', 'MAYORISTA', '2291112233', 'Veracruz'),
('Luis Alberto Reyes', 'MAYORISTA', '2294445566', 'Boca del Río'),
('Salomé Herrera', 'MENUDEO', '2297778899', 'Veracruz'),
('Arturo Méndez', 'MENUDEO', '2293332211', 'Medellín'),
('Sofía Domínguez', 'MENUDEO', '2296665544', 'Veracruz'),
('Fernanda Morales', 'MAYORISTA', '2299990011', 'Xalapa'),
('Mikel Castellanos', 'MENUDEO', '2292010203', 'Boca del Río'),
('Chloe Morales', 'MENUDEO', '2292040506', 'Veracruz'),
('Zoe Navarrete', 'MENUDEO', '2292070809', 'Alvarado'),
('Emma Vázquez', 'MENUDEO', '2292101112', 'Veracruz'),
('Ivon Delgado', 'MENUDEO', '2292131415', 'Boca del Río'),
('Daniela Cervantes', 'MAYORISTA', '2292161718', 'Veracruz'),
('Jorge Enriquez', 'MAYORISTA', '2292192021', 'Boca del Río'),
('León Ortiz', 'MENUDEO', '2292222324', 'Xalapa');

-- ----------------------------------------------------------------------------
-- 6. PEDIDOS (16 registros)
-- ----------------------------------------------------------------------------
INSERT INTO pedidos (id_cliente, fecha_pedido, canal_venta, es_mayoreo, estado, notas) VALUES
(1, '2026-11-05 10:15:00', 'WHATSAPP', TRUE, 'ENTREGADO', 'Lote inicial cascanueces y renos'),
(2, '2026-11-10 14:30:00', 'INSTAGRAM', TRUE, 'ENTREGADO', 'Llaveros y esferas para exhibición'),
(3, '2026-11-14 09:45:00', 'INSTAGRAM', FALSE, 'ENTREGADO', 'Esfera personalizada Salomé'),
(4, '2026-11-17 16:20:00', 'WHATSAPP', FALSE, 'ENTREGADO', 'Esfera Arturo y llavero Minecraft'),
(5, '2026-11-20 11:10:00', 'PRESENCIAL', FALSE, 'ENTREGADO', 'Llavero Sofi y cortador'),
(6, '2026-11-23 17:05:00', 'WHATSAPP', TRUE, 'ENTREGADO', 'Árboles navideños mayoreo'),
(7, '2026-11-26 12:00:00', 'INSTAGRAM', FALSE, 'ENTREGADO', 'Esfera y reno para Mikel'),
(8, '2026-11-28 15:40:00', 'WHATSAPP', FALSE, 'ENTREGADO', 'Esfera personalizada Chloe'),
(9, '2026-11-30 18:10:00', 'INSTAGRAM', FALSE, 'LISTO', 'Esfera Zoe y llavero del mar'),
(10, '2026-12-02 10:25:00', 'WHATSAPP', FALSE, 'LISTO', 'Esfera personalizada Emma'),
(11, '2026-12-04 13:50:00', 'INSTAGRAM', FALSE, 'EN_PRODUCCION', 'Esfera personalizada Ivon'),
(12, '2026-12-06 16:00:00', 'WHATSAPP', TRUE, 'EN_PRODUCCION', 'Pedido mayorista eventos'),
(13, '2026-12-08 09:30:00', 'WHATSAPP', TRUE, 'PENDIENTE', 'Cortadores de galletas mayoreo'),
(14, '2026-12-09 17:45:00', 'INSTAGRAM', FALSE, 'PENDIENTE', 'Llavero León y Tamagotchi'),
(1, '2026-12-10 11:20:00', 'WHATSAPP', TRUE, 'PENDIENTE', 'Reposición cascanueces y árboles'),
(3, '2026-12-11 19:00:00', 'PRESENCIAL', FALSE, 'CANCELADO', 'Cancelado por cambio de modelo');

-- ----------------------------------------------------------------------------
-- 7. DETALLE_PEDIDO (24 registros)
-- ----------------------------------------------------------------------------
INSERT INTO detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario, detalle_personalizacion) VALUES
(1, 1, 8, 90.00, NULL),
(1, 3, 6, 92.00, NULL),
(2, 13, 12, 35.00, 'Personajes de la semana'),
(2, 14, 10, 45.00, 'Varios nombres navideños'),
(3, 14, 2, 75.00, 'Nombre: Salomé'),
(4, 14, 1, 75.00, 'Nombre: Arturo'),
(4, 19, 2, 50.00, 'Creeper y Esqueleto'),
(5, 18, 1, 50.00, 'Nombre: Sofi'),
(5, 17, 2, 65.00, 'Diseño personalizado'),
(6, 6, 12, 55.00, NULL),
(6, 9, 8, 95.00, NULL),
(7, 14, 1, 75.00, 'Nombre: Mikel'),
(7, 4, 1, 150.00, NULL),
(8, 14, 2, 75.00, 'Nombre: Chloe'),
(9, 14, 1, 75.00, 'Nombre: Zoe'),
(9, 15, 2, 55.00, 'Pulpo y tortuga'),
(10, 14, 1, 75.00, 'Nombre: Emma'),
(11, 14, 2, 75.00, 'Nombre: Ivon'),
(12, 16, 6, 65.00, 'Macetas para mesa'),
(12, 13, 10, 35.00, 'Llaveros de regalo'),
(13, 17, 12, 38.00, 'Cortadores navideños y temáticos'),
(14, 18, 1, 50.00, 'Nombre: León'),
(14, 20, 1, 58.00, 'Carcasa morada'),
(15, 2, 10, 55.00, NULL);