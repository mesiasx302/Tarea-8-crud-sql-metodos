-- ============================================================================
-- 02_crud_clientes.sql — CRUD de la tabla padre: clientes (MySQL)
-- ============================================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_crear_cliente//
CREATE PROCEDURE sp_crear_cliente(
    IN p_nombre VARCHAR(120),
    IN p_email  VARCHAR(150),
    IN p_activo BOOLEAN
)
BEGIN
    DECLARE v_nombre VARCHAR(120);
    DECLARE v_email  VARCHAR(150);

    SET v_nombre = TRIM(p_nombre);
    SET v_email  = LOWER(TRIM(p_email));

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

    INSERT INTO clientes (nombre, email, activo)
    VALUES (v_nombre, v_email, IFNULL(p_activo, TRUE));

    SELECT LAST_INSERT_ID() AS id_cliente_creado;
END//

DROP PROCEDURE IF EXISTS sp_listar_clientes//
CREATE PROCEDURE sp_listar_clientes(
    IN p_solo_activos BOOLEAN
)
BEGIN
    SELECT id_cliente, nombre, email, activo
    FROM clientes
    WHERE (p_solo_activos IS NULL OR activo = p_solo_activos)
    ORDER BY id_cliente ASC;
END//

DROP PROCEDURE IF EXISTS sp_obtener_cliente//
CREATE PROCEDURE sp_obtener_cliente(
    IN p_id_cliente INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el cliente indicado.';
    END IF;

    SELECT id_cliente, nombre, email, activo
    FROM clientes
    WHERE id_cliente = p_id_cliente;
END//

DROP PROCEDURE IF EXISTS sp_actualizar_cliente//
CREATE PROCEDURE sp_actualizar_cliente(
    IN p_id_cliente INT,
    IN p_nombre     VARCHAR(120),
    IN p_email      VARCHAR(150),
    IN p_activo     BOOLEAN
)
BEGIN
    DECLARE v_nombre VARCHAR(120);
    DECLARE v_email  VARCHAR(150);

    SET v_nombre = TRIM(p_nombre);
    SET v_email  = LOWER(TRIM(p_email));

    IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el cliente a actualizar.';
    END IF;

    IF v_nombre IS NULL OR v_nombre = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El nombre del cliente es obligatorio.';
    END IF;

    IF v_email IS NULL OR v_email = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El email del cliente es obligatorio.';
    END IF;

    IF EXISTS (SELECT 1 FROM clientes WHERE email = v_email AND id_cliente <> p_id_cliente) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error UNIQUE: el email ya pertenece a otro cliente.';
    END IF;

    UPDATE clientes
    SET nombre = v_nombre,
        email  = v_email,
        activo = p_activo
    WHERE id_cliente = p_id_cliente;

    SELECT ROW_COUNT() AS filas_actualizadas;
END//

DROP PROCEDURE IF EXISTS sp_eliminar_cliente//
CREATE PROCEDURE sp_eliminar_cliente(
    IN p_id_cliente INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM clientes WHERE id_cliente = p_id_cliente) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No existe el cliente a eliminar.';
    END IF;

    DELETE FROM clientes WHERE id_cliente = p_id_cliente;
    SELECT ROW_COUNT() AS filas_eliminadas;
END//

DELIMITER ;
