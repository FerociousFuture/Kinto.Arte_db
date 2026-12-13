-- ============================================================================
-- 10 CONSULTAS COMPLEJAS
-- ============================================================================

USE kinto_arte_db;

-- 1. Ingresos totales, unidades vendidas y diferencia vs precio mayoreo por categoría
SELECT
    c.nombre AS categoria,
    COUNT(DISTINCT dp.id_pedido) AS total_pedidos,
    SUM(dp.cantidad) AS unidades_vendidas,
    SUM(dp.cantidad * dp.precio_unitario) AS ingreso_total,
    SUM(dp.cantidad * (dp.precio_unitario - p.precio_mayoreo)) AS diferencia_vs_mayoreo
FROM categorias c
JOIN productos p ON p.id_categoria = c.id_categoria
JOIN detalle_pedido dp ON dp.id_producto = p.id_producto
JOIN pedidos pe ON pe.id_pedido = dp.id_pedido
WHERE pe.estado <> 'CANCELADO'
GROUP BY c.id_categoria, c.nombre
HAVING SUM(dp.cantidad) >= 5
ORDER BY ingreso_total DESC;

-- 2. Ranking de clientes por gasto total y porcentaje de participación sobre ventas válidas
SELECT
    cl.id_cliente,
    cl.nombre,
    cl.tipo,
    cl.municipio,
    COALESCE(SUM(dp.cantidad * dp.precio_unitario), 0.00) AS total_comprado,
    ROUND(
        COALESCE(SUM(dp.cantidad * dp.precio_unitario), 0.00) * 100.0 /
        NULLIF(SUM(SUM(dp.cantidad * dp.precio_unitario)) OVER (), 0),
        2
    ) AS porcentaje_ventas,
    DENSE_RANK() OVER (
        ORDER BY COALESCE(SUM(dp.cantidad * dp.precio_unitario), 0.00) DESC
    ) AS ranking_cliente
FROM clientes cl
LEFT JOIN pedidos pe ON pe.id_cliente = cl.id_cliente AND pe.estado <> 'CANCELADO'
LEFT JOIN detalle_pedido dp ON dp.id_pedido = pe.id_pedido
GROUP BY cl.id_cliente, cl.nombre, cl.tipo, cl.municipio
ORDER BY total_comprado DESC;

-- 3. Productos cuyo precio de venta recomendado supera el promedio de su categoría
SELECT
    p.codigo_catalogo,
    p.nombre AS producto,
    c.nombre AS categoria,
    p.precio_venta_rec,
    ROUND(cat_prom.promedio_categoria, 2) AS promedio_categoria
FROM productos p
JOIN categorias c ON c.id_categoria = p.id_categoria
JOIN (
    SELECT id_categoria, AVG(precio_venta_rec) AS promedio_categoria
    FROM productos
    GROUP BY id_categoria
) cat_prom ON cat_prom.id_categoria = p.id_categoria
WHERE p.precio_venta_rec > cat_prom.promedio_categoria
ORDER BY c.nombre, p.precio_venta_rec DESC;

-- 4. Requerimiento total de insumos para pedidos activos (PENDIENTE o EN_PRODUCCION)
SELECT
    i.id_insumo,
    i.nombre AS insumo,
    i.unidad_medida,
    i.stock_actual,
    SUM(dp.cantidad * pi.cantidad_por_pieza) AS insumo_requerido,
    (i.stock_actual - SUM(dp.cantidad * pi.cantidad_por_pieza)) AS saldo_proyectado
FROM pedidos pe
JOIN detalle_pedido dp ON dp.id_pedido = pe.id_pedido
JOIN producto_insumo pi ON pi.id_producto = dp.id_producto
JOIN insumos i ON i.id_insumo = pi.id_insumo
WHERE pe.estado IN ('PENDIENTE', 'EN_PRODUCCION')
GROUP BY i.id_insumo, i.nombre, i.unidad_medida, i.stock_actual
ORDER BY saldo_proyectado ASC;

-- 5. Productos más vendidos con ranking dentro de cada categoría
SELECT
    c.nombre AS categoria,
    p.nombre AS producto,
    COALESCE(SUM(dp.cantidad), 0) AS unidades_vendidas,
    RANK() OVER (
        PARTITION BY c.id_categoria
        ORDER BY COALESCE(SUM(dp.cantidad), 0) DESC
    ) AS ranking_en_categoria
FROM productos p
JOIN categorias c ON c.id_categoria = p.id_categoria
LEFT JOIN detalle_pedido dp ON dp.id_producto = p.id_producto
LEFT JOIN pedidos pe ON pe.id_pedido = dp.id_pedido AND pe.estado <> 'CANCELADO'
GROUP BY c.id_categoria, c.nombre, p.id_producto, p.nombre
ORDER BY c.nombre, ranking_en_categoria;

-- 6. Auditoría de pedidos mayoristas frente al mínimo de piezas por producto
SELECT
    pe.id_pedido,
    cl.nombre AS cliente,
    p.nombre AS producto,
    dp.cantidad,
    p.minimo_mayoreo,
    CASE
        WHEN dp.cantidad < p.minimo_mayoreo THEN 'DEBAJO DEL MINIMO'
        ELSE 'CUMPLE MINIMO'
    END AS estatus_mayoreo
FROM pedidos pe
JOIN clientes cl ON cl.id_cliente = pe.id_cliente
JOIN detalle_pedido dp ON dp.id_pedido = pe.id_pedido
JOIN productos p ON p.id_producto = dp.id_producto
WHERE pe.es_mayoreo = TRUE;

-- 7. Costo estimado de insumos por pieza y margen bruto frente a mayoreo y venta
SELECT
    p.codigo_catalogo,
    p.nombre AS producto,
    p.precio_mayoreo,
    p.precio_venta_rec,
    ROUND(COALESCE(SUM(pi.cantidad_por_pieza * i.costo_unitario), 0), 2) AS costo_insumos_pieza,
    ROUND(p.precio_mayoreo - COALESCE(SUM(pi.cantidad_por_pieza * i.costo_unitario), 0), 2) AS margen_mayoreo,
    ROUND(p.precio_venta_rec - COALESCE(SUM(pi.cantidad_por_pieza * i.costo_unitario), 0), 2) AS margen_venta
FROM productos p
LEFT JOIN producto_insumo pi ON pi.id_producto = p.id_producto
LEFT JOIN insumos i ON i.id_insumo = pi.id_insumo
GROUP BY p.id_producto, p.codigo_catalogo, p.nombre, p.precio_mayoreo, p.precio_venta_rec
ORDER BY margen_venta DESC;

-- 8. Pedidos con personalización o productos personalizables y su detalle
SELECT
    pe.id_pedido,
    pe.fecha_pedido,
    cl.nombre AS cliente,
    pe.canal_venta,
    pe.estado,
    GROUP_CONCAT(
        CONCAT(p.nombre, ' (', COALESCE(dp.detalle_personalizacion, 'Sin texto'), ')')
        SEPARATOR ' | '
    ) AS items_personalizados
FROM pedidos pe
JOIN clientes cl ON cl.id_cliente = pe.id_cliente
JOIN detalle_pedido dp ON dp.id_pedido = pe.id_pedido
JOIN productos p ON p.id_producto = dp.id_producto
WHERE p.es_personalizable = TRUE OR dp.detalle_personalizacion IS NOT NULL
GROUP BY pe.id_pedido, pe.fecha_pedido, cl.nombre, pe.canal_venta, pe.estado
ORDER BY pe.fecha_pedido DESC;

-- 9. Ventas por municipio, tipo de cliente y canal de venta
SELECT
    COALESCE(cl.municipio, 'Sin especificar') AS municipio,
    cl.tipo,
    pe.canal_venta,
    COUNT(DISTINCT pe.id_pedido) AS total_pedidos,
    SUM(dp.cantidad) AS piezas_vendidas,
    SUM(dp.cantidad * dp.precio_unitario) AS monto_total
FROM pedidos pe
JOIN clientes cl ON cl.id_cliente = pe.id_cliente
JOIN detalle_pedido dp ON dp.id_pedido = pe.id_pedido
WHERE pe.estado <> 'CANCELADO'
GROUP BY COALESCE(cl.municipio, 'Sin especificar'), cl.tipo, pe.canal_venta
ORDER BY monto_total DESC;

-- 10. Productos del catálogo que aún no tienen ningún pedido registrado
SELECT
    p.id_producto,
    p.codigo_catalogo,
    p.nombre AS producto,
    c.nombre AS categoria,
    p.precio_mayoreo,
    p.precio_venta_rec
FROM productos p
JOIN categorias c ON c.id_categoria = p.id_categoria
WHERE NOT EXISTS (
    SELECT 1
    FROM detalle_pedido dp
    WHERE dp.id_producto = p.id_producto
)
ORDER BY c.nombre, p.nombre;