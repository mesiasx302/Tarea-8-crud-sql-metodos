-- ============================================================================
-- 04_consultas_join.sql — JOINs y procedimiento transaccional (MySQL)
-- ============================================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_resumen_clientes_pedidos//
CREATE PROCEDURE sp_resumen_clientes_pedidos()
BEGIN
    SELECT
        c.id_cliente,
        c.nombre,
        c.email,
        c.activo,
        COUNT(p.id_pedido)        AS total_pedidos,
        COALESCE(SUM(p.total), 0) AS monto_acumulado
    FROM clientes c
    LEFT JOIN pedidos p ON p.id_cliente = c.id_cliente
    GROUP BY c.id_cliente, c.nombre, c.email, c.activo
    ORDER BY c.id_cliente ASC;
END//

DROP PROCEDURE IF EXISTS sp_detalle_pedidos_con_cliente//
CREATE PROCEDURE sp_detalle_pedidos_con_cliente(
    IN p_id_cliente INT
)
BEGIN
    SELECT
        p.id_pedido,
        p.id_cliente,
        c.nombre AS nombre_cliente,
        c.email  AS email_cliente,
        p.fecha_pedido,
        p.total,
        p.estado
    FROM pedidos p
    INNER JOIN clientes c ON c.id_cliente = p.id_cliente
    WHERE (p_id_cliente IS NULL OR p.id_cliente = p_id_cliente)
    ORDER BY p.fecha_pedido DESC, p.id_pedido DESC;
END//

DROP PROCEDURE IF EXISTS sp_crear_cliente_con_pedido//
CREATE PROCEDURE sp_crear_cliente_con_pedido(
    IN p_nombre       VARCHAR(120),
    IN p_email        VARCHAR(150),
    IN p_total_pedido DECIMAL(10, 2),
    IN p_estado       VARCHAR(20)
)
BEGIN
    DECLARE v_id_cliente INT;
    DECLARE v_nombre     VARCHAR(120);
    DECLARE v_email      VARCHAR(150);
    DECLARE v_estado     VARCHAR(20);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_nombre = TRIM(p_nombre);
    SET v_email  = LOWER(TRIM(p_email));
    SET v_estado = IFNULL(p_estado, 'PENDIENTE');

    START TRANSACTION;

    IF v_nombre IS NULL OR v_nombre = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El nombre del cliente es obligatorio.';
    END IF;

    IF v_email IS NULL OR v_email = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El email del cliente es obligatorio.';
    END IF;

    IF EXISTS (SELECT 1 FROM clientes WHERE email = v_email) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error UNIQUE: el email ya está registrado.';
    END IF;

    IF p_total_pedido IS NULL OR p_total_pedido < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El total del pedido debe ser mayor o igual a 0.';
    END IF;

    IF v_estado NOT IN ('PENDIENTE', 'PAGADO', 'ANULADO') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Estado inválido. Use PENDIENTE, PAGADO o ANULADO.';
    END IF;

    INSERT INTO clientes (nombre, email, activo)
    VALUES (v_nombre, v_email, TRUE);

    SET v_id_cliente = LAST_INSERT_ID();

    INSERT INTO pedidos (id_cliente, fecha_pedido, total, estado)
    VALUES (v_id_cliente, CURRENT_DATE, p_total_pedido, v_estado);

    COMMIT;

    SELECT v_id_cliente AS id_cliente_creado, LAST_INSERT_ID() AS id_pedido_creado;
END//

DELIMITER ;
