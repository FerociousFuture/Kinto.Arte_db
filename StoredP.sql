-- ============================================================================
-- PROCEDIMIENTOS ALMACENADOS COMPLEJOS
-- ============================================================================

USE kinto_arte_db;

DELIMITER $$

-- ----------------------------------------------------------------------------
-- SP 1: Registrar un pedido nuevo con un producto inicial, aplicando
-- automáticamente precio mayoreo (si es_mayoreo = TRUE y cantidad >= minimo_mayoreo)
-- o precio de venta recomendado en caso contrario.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_registrar_pedido_item$$
CREATE PROCEDURE sp_registrar_pedido_item(
    IN p_id_cliente INT UNSIGNED,
    IN p_id_producto INT UNSIGNED,
    IN p_cantidad INT UNSIGNED,
    IN p_canal_venta ENUM('WHATSAPP', 'INSTAGRAM', 'PRESENCIAL', 'OTRO'),
    IN p_es_mayoreo BOOLEAN,
    IN p_detalle_personalizacion VARCHAR(180),
    IN p_notas VARCHAR(255),
    OUT p_id_pedido INT UNSIGNED,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_cliente_existe INT DEFAULT 0;
    DECLARE v_precio_may DECIMAL(10, 2);
    DECLARE v_precio_ven DECIMAL(10, 2);
    DECLARE v_min_may INT UNSIGNED;
    DECLARE v_precio_aplicado DECIMAL(10, 2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_id_pedido = NULL;
        SET p_mensaje = 'Error SQL al registrar el pedido. Se revirtió la transacción.';
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_cliente_existe
      FROM clientes
     WHERE id_cliente = p_id_cliente;

    SELECT precio_mayoreo, precio_venta_rec, minimo_mayoreo
      INTO v_precio_may, v_precio_ven, v_min_may
      FROM productos
     WHERE id_producto = p_id_producto
       AND activo = TRUE;

    IF v_cliente_existe = 0 THEN
        ROLLBACK;
        SET p_id_pedido = NULL;
        SET p_mensaje = 'El cliente especificado no existe.';
    ELSEIF v_precio_may IS NULL THEN
        ROLLBACK;
        SET p_id_pedido = NULL;
        SET p_mensaje = 'El producto no existe o está inactivo.';
    ELSEIF p_cantidad = 0 THEN
        ROLLBACK;
        SET p_id_pedido = NULL;
        SET p_mensaje = 'La cantidad debe ser mayor a cero.';
    ELSE
        IF p_es_mayoreo = TRUE AND p_cantidad >= v_min_may THEN
            SET v_precio_aplicado = v_precio_may;
        ELSE
            SET v_precio_aplicado = v_precio_ven;
        END IF;

        INSERT INTO pedidos (id_cliente, canal_venta, es_mayoreo, estado, notas)
        VALUES (p_id_cliente, p_canal_venta, p_es_mayoreo, 'PENDIENTE', p_notas);

        SET p_id_pedido = LAST_INSERT_ID();

        INSERT INTO detalle_pedido (
            id_pedido, id_producto, cantidad, precio_unitario, detalle_personalizacion
        ) VALUES (
            p_id_pedido, p_id_producto, p_cantidad, v_precio_aplicado, p_detalle_personalizacion
        );

        COMMIT;
        SET p_mensaje = CONCAT(
            'Pedido #', p_id_pedido, ' registrado correctamente a $',
            FORMAT(v_precio_aplicado, 2), ' por pieza.'
        );
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- SP 2: Pasar un pedido de PENDIENTE a EN_PRODUCCION, verificando primero
-- que exista stock suficiente de todos los insumos requeridos y descontándolos
-- de forma atómica.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_iniciar_produccion_pedido$$
CREATE PROCEDURE sp_iniciar_produccion_pedido(
    IN p_id_pedido INT UNSIGNED,
    OUT p_resultado VARCHAR(255)
)
BEGIN
    DECLARE v_estado_actual VARCHAR(20);
    DECLARE v_faltantes INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_resultado = 'Error crítico al descontar insumos. Operación revertida.';
    END;

    START TRANSACTION;

    SELECT estado INTO v_estado_actual
      FROM pedidos
     WHERE id_pedido = p_id_pedido
     FOR UPDATE;

    IF v_estado_actual IS NULL THEN
        ROLLBACK;
        SET p_resultado = 'El pedido indicado no existe.';
    ELSEIF v_estado_actual <> 'PENDIENTE' THEN
        ROLLBACK;
        SET p_resultado = CONCAT('Solo se pueden iniciar pedidos PENDIENTE. Estado actual: ', v_estado_actual);
    ELSE
        SELECT COUNT(*) INTO v_faltantes
        FROM (
            SELECT
                i.id_insumo
            FROM detalle_pedido dp
            JOIN producto_insumo pi ON pi.id_producto = dp.id_producto
            JOIN insumos i ON i.id_insumo = pi.id_insumo
            WHERE dp.id_pedido = p_id_pedido
            GROUP BY i.id_insumo, i.stock_actual
            HAVING i.stock_actual < SUM(dp.cantidad * pi.cantidad_por_pieza)
        ) sub_faltantes;

        IF v_faltantes > 0 THEN
            ROLLBACK;
            SET p_resultado = CONCAT('Stock insuficiente en ', v_faltantes, ' insumo(s) para iniciar producción.');
        ELSE
            UPDATE insumos i
            JOIN (
                SELECT
                    pi.id_insumo,
                    SUM(dp.cantidad * pi.cantidad_por_pieza) AS consumo_total
                FROM detalle_pedido dp
                JOIN producto_insumo pi ON pi.id_producto = dp.id_producto
                WHERE dp.id_pedido = p_id_pedido
                GROUP BY pi.id_insumo
            ) req ON req.id_insumo = i.id_insumo
            SET i.stock_actual = i.stock_actual - req.consumo_total;

            UPDATE pedidos
               SET estado = 'EN_PRODUCCION'
             WHERE id_pedido = p_id_pedido;

            COMMIT;
            SET p_resultado = CONCAT('Pedido #', p_id_pedido, ' pasado a EN_PRODUCCION e insumos descontados.');
        END IF;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- SP 3: Cancelar un pedido y, si ya estaba EN_PRODUCCION o LISTO, reintegrar
-- automáticamente al inventario los insumos que se habían descontado.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_cancelar_pedido$$
CREATE PROCEDURE sp_cancelar_pedido(
    IN p_id_pedido INT UNSIGNED,
    IN p_motivo_cancelacion VARCHAR(150),
    OUT p_estado_final VARCHAR(255)
)
BEGIN
    DECLARE v_estado_anterior VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_estado_final = 'Error al intentar cancelar el pedido. Transacción revertida.';
    END;

    START TRANSACTION;

    SELECT estado INTO v_estado_anterior
      FROM pedidos
     WHERE id_pedido = p_id_pedido
     FOR UPDATE;

    IF v_estado_anterior IS NULL THEN
        ROLLBACK;
        SET p_estado_final = 'El pedido no existe.';
    ELSEIF v_estado_anterior = 'ENTREGADO' THEN
        ROLLBACK;
        SET p_estado_final = 'No se puede cancelar un pedido que ya fue ENTREGADO.';
    ELSEIF v_estado_anterior = 'CANCELADO' THEN
        ROLLBACK;
        SET p_estado_final = 'El pedido ya se encontraba CANCELADO.';
    ELSE
        IF v_estado_anterior IN ('EN_PRODUCCION', 'LISTO') THEN
            UPDATE insumos i
            JOIN (
                SELECT
                    pi.id_insumo,
                    SUM(dp.cantidad * pi.cantidad_por_pieza) AS cantidad_devolver
                FROM detalle_pedido dp
                JOIN producto_insumo pi ON pi.id_producto = dp.id_producto
                WHERE dp.id_pedido = p_id_pedido
                GROUP BY pi.id_insumo
            ) dev ON dev.id_insumo = i.id_insumo
            SET i.stock_actual = i.stock_actual + dev.cantidad_devolver;
        END IF;

        UPDATE pedidos
           SET estado = 'CANCELADO',
               notas = CONCAT(COALESCE(notas, ''), ' | Cancelado: ', COALESCE(p_motivo_cancelacion, 'Sin motivo'))
         WHERE id_pedido = p_id_pedido;

        COMMIT;
        SET p_estado_final = CONCAT('Pedido #', p_id_pedido, ' cancelado (estado previo: ', v_estado_anterior, ').');
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- SP 4: Reabastecer un insumo y recalcular su costo unitario por promedio
-- ponderado según el stock existente y el costo de la nueva compra.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_reabastecer_insumo$$
CREATE PROCEDURE sp_reabastecer_insumo(
    IN p_id_insumo INT UNSIGNED,
    IN p_cantidad_entrada DECIMAL(10, 2),
    IN p_costo_unitario_compra DECIMAL(10, 2),
    OUT p_stock_final DECIMAL(10, 2),
    OUT p_costo_promedio_final DECIMAL(10, 2)
)
BEGIN
    DECLARE v_stock_actual DECIMAL(10, 2);
    DECLARE v_costo_actual DECIMAL(10, 2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_stock_final = NULL;
        SET p_costo_promedio_final = NULL;
    END;

    START TRANSACTION;

    SELECT stock_actual, costo_unitario
      INTO v_stock_actual, v_costo_actual
      FROM insumos
     WHERE id_insumo = p_id_insumo
     FOR UPDATE;

    IF v_stock_actual IS NULL OR p_cantidad_entrada <= 0 OR p_costo_unitario_compra < 0 THEN
        ROLLBACK;
        SET p_stock_final = NULL;
        SET p_costo_promedio_final = NULL;
    ELSE
        SET p_stock_final = v_stock_actual + p_cantidad_entrada;
        SET p_costo_promedio_final = ROUND(
            ((v_stock_actual * v_costo_actual) + (p_cantidad_entrada * p_costo_unitario_compra)) / p_stock_final,
            2
        );

        UPDATE insumos
           SET stock_actual = p_stock_final,
               costo_unitario = p_costo_promedio_final
         WHERE id_insumo = p_id_insumo;

        COMMIT;
    END IF;
END$$

-- ----------------------------------------------------------------------------
-- SP 5: Actualizar precios de una categoría por porcentaje y promover a
-- MAYORISTA a los clientes de MENUDEO que superen un umbral de compra acumulado.
-- ----------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_ajustar_tarifas_y_clientes$$
CREATE PROCEDURE sp_ajustar_tarifas_y_clientes(
    IN p_id_categoria INT UNSIGNED,
    IN p_porcentaje_ajuste DECIMAL(6, 2),
    IN p_monto_minimo_ascenso DECIMAL(10, 2),
    OUT p_productos_actualizados INT,
    OUT p_clientes_promovidos INT
)
BEGIN
    DECLARE v_factor DECIMAL(10, 4);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_productos_actualizados = 0;
        SET p_clientes_promovidos = 0;
    END;

    START TRANSACTION;

    SET v_factor = 1 + (p_porcentaje_ajuste / 100.0);

    UPDATE productos
       SET precio_mayoreo = ROUND(precio_mayoreo * v_factor, 2),
           precio_venta_rec = ROUND(precio_venta_rec * v_factor, 2)
     WHERE id_categoria = p_id_categoria
       AND activo = TRUE
       AND (precio_mayoreo * v_factor) > 0;

    SET p_productos_actualizados = ROW_COUNT();

    UPDATE clientes cl
    JOIN (
        SELECT pe.id_cliente, SUM(dp.cantidad * dp.precio_unitario) AS total_historico
        FROM pedidos pe
        JOIN detalle_pedido dp ON dp.id_pedido = pe.id_pedido
        WHERE pe.estado <> 'CANCELADO'
        GROUP BY pe.id_cliente
        HAVING SUM(dp.cantidad * dp.precio_unitario) >= p_monto_minimo_ascenso
    ) hist ON hist.id_cliente = cl.id_cliente
       SET cl.tipo = 'MAYORISTA'
     WHERE cl.tipo = 'MENUDEO';

    SET p_clientes_promovidos = ROW_COUNT();

    COMMIT;
END$$

DELIMITER ;