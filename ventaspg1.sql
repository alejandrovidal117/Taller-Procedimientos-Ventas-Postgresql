-- PUNTO 1. Registrar un cliente activo 
CREATE OR REPLACE PROCEDURE ventas.registrar_cliente(
    IN p_nombre VARCHAR(100),
    IN p_correo VARCHAR(120),
    IN p_ciudad VARCHAR(80)
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO ventas.clientes (nombre,correo,ciudad,activo)
    VALUES (p_nombre,p_correo,p_ciudad,TRUE);

    -- Reto adicional: confirmar el registro
    RAISE NOTICE 'Cliente % registrado correctamente.',p_nombre;
END;
$$;

-- Prueba esperada
CALL ventas.registrar_cliente('Carlos Perez','carlos@correo.com','Palmira');

SELECT *
FROM ventas.clientes
WHERE correo = 'carlos@correo.com';