-- ============================================================================
-- 01_tablas.sql — Definición de tablas e integridad referencial (MySQL)
-- Relación 1:N: clientes (Padre) -> pedidos (Hija)
-- ============================================================================

-- CREATE DATABASE IF NOT EXISTS tienda_crud;
-- USE tienda_crud;

DROP TABLE IF EXISTS pedidos;
DROP TABLE IF EXISTS clientes;

CREATE TABLE clientes (
    id_cliente INT          AUTO_INCREMENT PRIMARY KEY,
    nombre     VARCHAR(120) NOT NULL,
    email      VARCHAR(150) NOT NULL,
    activo     BOOLEAN      NOT NULL DEFAULT TRUE,
    CONSTRAINT clientes_email_key UNIQUE (email),
    CONSTRAINT chk_clientes_nombre CHECK (CHAR_LENGTH(TRIM(nombre)) > 0)
) ENGINE=InnoDB;

CREATE TABLE pedidos (
    id_pedido    INT            AUTO_INCREMENT PRIMARY KEY,
    id_cliente   INT            NOT NULL,
    fecha_pedido DATE           NOT NULL DEFAULT (CURRENT_DATE),
    total        DECIMAL(10, 2) NOT NULL,
    estado       ENUM('PENDIENTE', 'PAGADO', 'ANULADO') NOT NULL DEFAULT 'PENDIENTE',
    CONSTRAINT chk_pedidos_total CHECK (total >= 0),
    CONSTRAINT fk_pedidos_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES clientes (id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE INDEX idx_pedidos_id_cliente ON pedidos (id_cliente);
