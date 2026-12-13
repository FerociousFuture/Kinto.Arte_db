-- ============================================================================
-- PROYECTO FINAL BASE DE DATOS KINTO.ARTE
-- ============================================================================

DROP DATABASE IF EXISTS kinto_arte_db;
CREATE DATABASE kinto_arte_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE kinto_arte_db;

-- ----------------------------------------------------------------------------
-- 1. CATEGORIAS
-- ----------------------------------------------------------------------------
CREATE TABLE categorias (
    id_categoria INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    descripcion VARCHAR(255) NULL,
    CONSTRAINT uq_categorias_nombre UNIQUE (nombre)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. PRODUCTOS
-- ----------------------------------------------------------------------------
CREATE TABLE productos (
    id_producto INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_categoria INT UNSIGNED NOT NULL,
    codigo_catalogo VARCHAR(30) NOT NULL,
    nombre VARCHAR(120) NOT NULL,
    medida_o_formato VARCHAR(80) NULL,
    textura_o_acabado VARCHAR(100) NULL,
    es_personalizable BOOLEAN NOT NULL DEFAULT FALSE,
    precio_mayoreo DECIMAL(10, 2) NOT NULL,
    precio_venta_rec DECIMAL(10, 2) NOT NULL,
    minimo_mayoreo INT UNSIGNED NOT NULL DEFAULT 6,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_productos_codigo UNIQUE (codigo_catalogo),
    CONSTRAINT fk_productos_categoria
        FOREIGN KEY (id_categoria) REFERENCES categorias (id_categoria)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_productos_precios
        CHECK (precio_mayoreo > 0 AND precio_venta_rec >= precio_mayoreo),
    CONSTRAINT chk_productos_minimo_mayoreo
        CHECK (minimo_mayoreo >= 1)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. INSUMOS DE PRODUCCION
-- ----------------------------------------------------------------------------
CREATE TABLE insumos (
    id_insumo INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    unidad_medida VARCHAR(30) NOT NULL,
    stock_actual DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    stock_minimo DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    costo_unitario DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT uq_insumos_nombre UNIQUE (nombre),
    CONSTRAINT chk_insumos_stock
        CHECK (stock_actual >= 0 AND stock_minimo >= 0 AND costo_unitario >= 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. PRODUCTO_INSUMO (Relacion N:M)
-- ----------------------------------------------------------------------------
CREATE TABLE producto_insumo (
    id_producto INT UNSIGNED NOT NULL,
    id_insumo INT UNSIGNED NOT NULL,
    cantidad_por_pieza DECIMAL(10, 3) NOT NULL,
    CONSTRAINT pk_producto_insumo PRIMARY KEY (id_producto, id_insumo),
    CONSTRAINT fk_prod_ins_producto
        FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_prod_ins_insumo
        FOREIGN KEY (id_insumo) REFERENCES insumos (id_insumo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_prod_ins_cantidad
        CHECK (cantidad_por_pieza > 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. CLIENTES
-- ----------------------------------------------------------------------------
CREATE TABLE clientes (
    id_cliente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre_completo VARCHAR(120) NOT NULL,
    tipo_cliente ENUM('MAYORISTA', 'MENUDEO') NOT NULL DEFAULT 'MENUDEO',
    telefono VARCHAR(25) NULL,
    correo VARCHAR(120) NULL,
    ciudad VARCHAR(80) NULL,
    registrado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_clientes_correo UNIQUE (correo)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. PEDIDOS
-- ----------------------------------------------------------------------------
CREATE TABLE pedidos (
    id_pedido INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT UNSIGNED NOT NULL,
    fecha_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    canal_venta ENUM('WHATSAPP', 'INSTAGRAM', 'PRESENCIAL', 'OTRO') NOT NULL DEFAULT 'WHATSAPP',
    es_mayoreo BOOLEAN NOT NULL DEFAULT FALSE,
    estado ENUM('PENDIENTE', 'EN_PRODUCCION', 'LISTO', 'ENTREGADO', 'CANCELADO') NOT NULL DEFAULT 'PENDIENTE',
    notas VARCHAR(255) NULL,
    CONSTRAINT fk_pedidos_cliente
        FOREIGN KEY (id_cliente) REFERENCES clientes (id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 7. DETALLE_PEDIDO
-- ----------------------------------------------------------------------------
CREATE TABLE detalle_pedido (
    id_detalle INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT UNSIGNED NOT NULL,
    id_producto INT UNSIGNED NOT NULL,
    cantidad INT UNSIGNED NOT NULL,
    precio_unitario DECIMAL(10, 2) NOT NULL,
    detalle_personalizacion VARCHAR(180) NULL,
    CONSTRAINT fk_detalle_pedido
        FOREIGN KEY (id_pedido) REFERENCES pedidos (id_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_detalle_producto
        FOREIGN KEY (id_producto) REFERENCES productos (id_producto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_detalle_cantidad
        CHECK (cantidad > 0),
    CONSTRAINT chk_detalle_precio
        CHECK (precio_unitario > 0)
) ENGINE=InnoDB;