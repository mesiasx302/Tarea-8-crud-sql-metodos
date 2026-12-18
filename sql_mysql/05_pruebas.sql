-- ============================================================================
-- 05_pruebas.sql — Casos de prueba CRUD y JOINs (MySQL)
-- ============================================================================

-- 1. Crear clientes
CALL sp_crear_cliente('María González', 'maria.gonzalez@ejemplo.com', TRUE);
CALL sp_crear_cliente('Carlos Mendoza', 'carlos.mendoza@ejemplo.com', TRUE);
CALL sp_crear_cliente('Lucía Paredes', 'lucia.paredes@ejemplo.com', FALSE);

-- 2. Leer y actualizar clientes
CALL sp_listar_clientes(NULL);
CALL sp_obtener_cliente(1);
CALL sp_actualizar_cliente(3, 'Lucía Paredes', 'lucia.paredes@ejemplo.com', TRUE);

-- 3. Crear pedidos
CALL sp_crear_pedido(1, 145.50, 'PAGADO', '2026-12-01');
CALL sp_crear_pedido(1, 89.00, 'PENDIENTE', NULL);
CALL sp_crear_pedido(2, 320.75, 'PAGADO', NULL);

-- 4. Leer y actualizar pedidos
CALL sp_listar_pedidos(NULL);
CALL sp_listar_pedidos(1);
CALL sp_obtener_pedido(1);
CALL sp_actualizar_pedido(2, 1, 95.00, 'PAGADO', NULL);

-- 5. Consultas combinadas (JOINs)
CALL sp_resumen_clientes_pedidos();
CALL sp_detalle_pedidos_con_cliente(NULL);

-- 6. Eliminar pedido y cliente
CALL sp_eliminar_pedido(2);
CALL sp_eliminar_cliente(3);

-- 7. Alta compuesta (cliente + primer pedido)
CALL sp_crear_cliente_con_pedido('Ana Martínez', 'ana@correo.com', 210.00, 'PENDIENTE');
