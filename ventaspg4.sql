-- PUNTO 4. Crear un pedido y devolver su identificador
CREATE OR REPLACE PROCEDURE ventas.crear_pedido(
    IN p_id_cliente INTEGER,
    OUT p_id_pedido INTEGER,
    OUT p_mensaje VARCHAR(150)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_activo BOOLEAN;
BEGIN
    -- Buscamos el estado 'activo' del cliente (NULL si no existe)
    SELECT activo INTO v_activo
    FROM ventas.clientes
    WHERE id_cliente = p_id_cliente;

    IF v_activo IS NULL THEN
        p_id_pedido := NULL;
        p_mensaje := 'Cliente no existe';
    ELSIF v_activo = FALSE THEN
        p_id_pedido := NULL;
        p_mensaje := 'Cliente inactivo';
    ELSE
        INSERT INTO ventas.pedidos (id_cliente,fecha,estado,total)
        VALUES (p_id_cliente,CURRENT_TIMESTAMP,'PENDIENTE',0)
        RETURNING id_pedido INTO p_id_pedido;

        p_mensaje := 'Pedido creado correctamente';
    END IF;
END;
$$;

-- Prueba esperada
CALL ventas.crear_pedido(1, NULL, NULL);
CALL ventas.crear_pedido(999, NULL, NULL);

SELECT *
FROM ventas.pedidos
ORDER BY id_pedido DESC;

-- Reto adicional: cliente inactivo
INSERT INTO ventas.clientes (nombre,correo,ciudad,activo) VALUES
('Cliente Inactivo','inactivo@correo.com','Pasto',FALSE);

DO $$
DECLARE
	v_id_cliente_inactivo INTEGER;
	v_id_pedido INTEGER;
	v_mensaje VARCHAR(150);
BEGIN
	SELECT id_cliente INTO v_id_cliente_inactivo
	FROM ventas.clientes
	WHERE correo = 'inactivo@correo.com';

CALL ventas.crear_pedido(
	v_id_cliente_inactivo, v_id_pedido, v_mensaje	
);

RAISE NOTICE 'id_pedido: % mensaje: %',v_id_pedido,v_mensaje;
END;
$$;