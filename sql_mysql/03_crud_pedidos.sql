-- ============================================================================
-- 03_crud_pedidos.sql — CRUD de la tabla hija: pedidos (MySQL)
-- ============================================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_crear_pedido//
CREATE PROCEDURE sp_crear_pedido(
    IN p_id_cliente   INT,
    IN p_total        DECIMAL(10, 2),
    IN p_estado       VARCHAR(20),
    IN p_fecha_pedido DATE
)
BEGIN
    DECLARE v_activo BOOLEAN DEFAULT NULL;

    SELECT activo INTO v_activo
    FROM clientes
    WHERE id_cliente = p_id_cliente;

    IF v_activo IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Violación de FK: el cliente no existe.';
    END IF;

    IF v_activo = FALSE THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Regla de negocio: el cliente está INACTIVO y no puede registrar pedidos.';
    END IF;

    IF p_total IS NULL OR p_total < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El total debe ser mayor o igual a 0.';
    END IF;

    IF p_estado IS NOT NULL AND p_estado NOT IN ('PENDIENTE', 'PAGADO', 'ANULADO') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Estado inválido. Use PENDIENTE, PAGADO o ANULADO.';
    END IF;

    INSERT INTO pedidos (id_cliente, fecha_pedido, total, estado)
    VALUES (
        p_id_cliente,
        IFNULL(p_fecha_pedido, CURRENT_DATE),
        p_total,
        IFNULL(p_estado, 'PENDIENTE')
    );

    SELECT LAST_INSERT_ID() AS id_pedido_creado;
END//

DROP PROCEDURE IF EXISTS sp_listar_pedidos//
CREATE PROCEDURE sp_listar_pedidos(
    IN p_id_cliente INT
)
BEGIN
    SELECT id_pedido, id_cliente, fecha_pedido, total, estado
    FROM pedidos
    WHERE (p_id_cliente IS NULL OR id_cliente = p_id_cliente)
    ORDER BY fecha_pedido DESC, id_pedido DESC;
END//

DROP PROCEDURE IF EXISTS sp_obtener_pedido//
CREATE PROCEDURE sp_obtener_pedido(
    IN p_id_pedido INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pedidos WHERE id_pedido = p_id_pedido) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el pedido indicado.';
    END IF;

    SELECT id_pedido, id_cliente, fecha_pedido, total, estado
    FROM pedidos
    WHERE id_pedido = p_id_pedido;
END//

DROP PROCEDURE IF EXISTS sp_actualizar_pedido//
CREATE PROCEDURE sp_actualizar_pedido(
    IN p_id_pedido    INT,
    IN p_id_cliente   INT,
    IN p_total        DECIMAL(10, 2),
    IN p_estado       VARCHAR(20),
    IN p_fecha_pedido DATE
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pedidos WHERE id_pedido = p_id_pedido) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el pedido a actualizar.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Violación de FK: el cliente no existe.';
    END IF;

    IF p_total IS NULL OR p_total < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El total debe ser mayor o igual a 0.';
    END IF;

    IF p_estado NOT IN ('PENDIENTE', 'PAGADO', 'ANULADO') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Estado inválido. Use PENDIENTE, PAGADO o ANULADO.';
    END IF;

    UPDATE pedidos
    SET id_cliente   = p_id_cliente,
        total        = p_total,
        estado       = p_estado,
        fecha_pedido = IFNULL(p_fecha_pedido, fecha_pedido)
    WHERE id_pedido = p_id_pedido;

    SELECT ROW_COUNT() AS filas_actualizadas;
END//

DROP PROCEDURE IF EXISTS sp_eliminar_pedido//
CREATE PROCEDURE sp_eliminar_pedido(
    IN p_id_pedido INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pedidos WHERE id_pedido = p_id_pedido) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el pedido a eliminar.';
    END IF;

    DELETE FROM pedidos WHERE id_pedido = p_id_pedido;
    SELECT ROW_COUNT() AS filas_eliminadas;
END//

DELIMITER ;
