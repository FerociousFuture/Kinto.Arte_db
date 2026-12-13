-- ============================================================================
-- 10 VISTAS (5 BASICAS Y 5 COMPLEJAS)
-- ============================================================================

USE kinto_arte_db;

-- ============================================================================
-- 5 VISTAS BASICAS
-- ============================================================================

-- V1 (Básica): Catálogo de productos activos
CREATE OR REPLACE VIEW vw_catalogo_productos_activos AS
SELECT
    id_producto,
    id_categoria,
    codigo_catalogo,
    nombre,
    medida_o_formato,
    textura_o_acabado,
    es_personalizable,
    precio_mayoreo,
    precio_venta_rec,
    minimo_mayoreo
FROM productos
WHERE activo = TRUE;

-- V2 (Básica): Clientes mayoristas
CREATE OR REPLACE VIEW vw_clientes_mayoristas AS
SELECT
    id_cliente,
    nombre,
    tipo,
    telefono,
    municipio,
    registrado_en
FROM clientes
WHERE tipo = 'MAYORISTA';

-- V3 (Básica): Insumos con stock menor o igual al stock mínimo
CREATE OR REPLACE VIEW vw_insumos_alerta_stock AS
SELECT
    id_insumo,
    nombre,
    unidad_medida,
    stock_actual,
    stock_minimo,
    costo_unitario
FROM insumos
WHERE stock_actual <= stock_minimo;

-- V4 (Básica): Pedidos activos (PENDIENTE o EN_PRODUCCION)
CREATE OR REPLACE VIEW vw_pedidos_activos AS
SELECT
    id_pedido,
    id_cliente,
    fecha_pedido,
    canal_venta,
    es_mayoreo,
    estado,
    notas
FROM pedidos
WHERE estado IN ('PENDIENTE', 'EN_PRODUCCION');

-- V5 (Básica): Productos personalizables activos
CREATE OR REPLACE VIEW vw_productos_personalizables AS
SELECT
    id_producto,
    codigo_catalogo,
    nombre,
    medida_o_formato,
    textura_o_acabado,
    precio_mayoreo,
    precio_venta_rec
FROM productos
WHERE es_personalizable = TRUE
  AND activo = TRUE;

-- ============================================================================
-- 5 VISTAS COMPLEJAS
-- ============================================================================

-- V6 (Compleja): Resumen de pedidos con cliente, municipio, piezas e importe
CREATE OR REPLACE VIEW vw_resumen_pedidos AS
SELECT
    pe.id_pedido,
    pe.fecha_pedido,
    cl.nombre AS cliente,
    cl.tipo AS tipo_cliente,
    cl.municipio,
    pe.canal_venta,
    pe.es_mayoreo,
    pe.estado,
    SUM(dp.cantidad) AS total_piezas,
    SUM(dp.cantidad * dp.precio_unitario) AS importe_total
FROM pedidos pe
JOIN clientes cl ON cl.id_cliente = pe.id_cliente
JOIN detalle_pedido dp ON dp.id_pedido = pe.id_pedido
GROUP BY
    pe.id_pedido, pe.fecha_pedido, cl.nombre, cl.tipo,
    cl.municipio, pe.canal_venta, pe.es_mayoreo, pe.estado;

-- V7 (Compleja): Rendimiento de ventas por producto y categoría
CREATE OR REPLACE VIEW vw_rendimiento_productos AS
SELECT
    p.id_producto,
    p.codigo_catalogo,
    p.nombre AS producto,
    c.nombre AS categoria,
    p.precio_mayoreo,
    p.precio_venta_rec,
    COALESCE(SUM(CASE WHEN pe.estado <> 'CANCELADO' THEN dp.cantidad END), 0) AS unidades_vendidas,
    COALESCE(SUM(CASE WHEN pe.estado <> 'CANCELADO' THEN dp.cantidad * dp.precio_unitario END), 0.00) AS ingresos_generados
FROM productos p
JOIN categorias c ON c.id_categoria = p.id_categoria
LEFT JOIN detalle_pedido dp ON dp.id_producto = p.id_producto
LEFT JOIN pedidos pe ON pe.id_pedido = dp.id_pedido
GROUP BY
    p.id_producto, p.codigo_catalogo, p.nombre, c.nombre,
    p.precio_mayoreo, p.precio_venta_rec;

-- V8 (Compleja): Historial y acumulado de compras por cliente
CREATE OR REPLACE VIEW vw_historial_clientes AS
SELECT
    cl.id_cliente,
    cl.nombre AS cliente,
    cl.tipo AS tipo_cliente,
    cl.telefono,
    cl.municipio,
    COUNT(DISTINCT pe.id_pedido) AS pedidos_realizados,
    COALESCE(SUM(CASE WHEN pe.estado <> 'CANCELADO' THEN dp.cantidad END), 0) AS piezas_totales,
    COALESCE(SUM(CASE WHEN pe.estado <> 'CANCELADO' THEN dp.cantidad * dp.precio_unitario END), 0.00) AS gasto_total,
    MAX(pe.fecha_pedido) AS ultimo_pedido
FROM clientes cl
LEFT JOIN pedidos pe ON pe.id_cliente = cl.id_cliente
LEFT JOIN detalle_pedido dp ON dp.id_pedido = pe.id_pedido
GROUP BY cl.id_cliente, cl.nombre, cl.tipo, cl.telefono, cl.municipio;

-- V9 (Compleja): Costo de insumos por pieza y utilidad bruta estimada por producto
CREATE OR REPLACE VIEW vw_costos_insumos_producto AS
SELECT
    p.id_producto,
    p.codigo_catalogo,
    p.nombre AS producto,
    c.nombre AS categoria,
    COUNT(pi.id_insumo) AS total_insumos,
    ROUND(COALESCE(SUM(pi.cantidad_por_pieza * i.costo_unitario), 0), 2) AS costo_materiales_pieza,
    ROUND(p.precio_mayoreo - COALESCE(SUM(pi.cantidad_por_pieza * i.costo_unitario), 0), 2) AS margen_mayoreo_pieza,
    ROUND(p.precio_venta_rec - COALESCE(SUM(pi.cantidad_por_pieza * i.costo_unitario), 0), 2) AS margen_venta_pieza
FROM productos p
JOIN categorias c ON c.id_categoria = p.id_categoria
LEFT JOIN producto_insumo pi ON pi.id_producto = p.id_producto
LEFT JOIN insumos i ON i.id_insumo = pi.id_insumo
GROUP BY
    p.id_producto, p.codigo_catalogo, p.nombre, c.nombre,
    p.precio_mayoreo, p.precio_venta_rec;

-- V10 (Compleja): Ventas mensuales agrupadas por periodo, canal y estado
CREATE OR REPLACE VIEW vw_ventas_mensuales_canal AS
SELECT
    DATE_FORMAT(pe.fecha_pedido, '%Y-%m') AS periodo,
    pe.canal_venta,
    pe.estado,
    COUNT(DISTINCT pe.id_pedido) AS total_pedidos,
    SUM(dp.cantidad) AS total_unidades,
    SUM(dp.cantidad * dp.precio_unitario) AS monto_total
FROM pedidos pe
JOIN detalle_pedido dp ON dp.id_pedido = pe.id_pedido
GROUP BY DATE_FORMAT(pe.fecha_pedido, '%Y-%m'), pe.canal_venta, pe.estado;