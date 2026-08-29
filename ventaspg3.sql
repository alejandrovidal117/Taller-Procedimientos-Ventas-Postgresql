-- PUNTO 3. Clasificar productos segun inventario
CREATE OR REPLACE PROCEDURE ventas.clasificar_inventario_producto(
    IN p_id_producto INTEGER,
    OUT p_nombre_producto VARCHAR(120),
    OUT p_stock INTEGER,
    OUT p_clasificacion VARCHAR(30)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_existe BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1 FROM ventas.productos WHERE id_producto = p_id_producto) 
		INTO v_existe;

    IF NOT v_existe THEN
        p_nombre_producto := NULL;
        p_stock := NULL;
        p_clasificacion := 'NO EXISTE';
    ELSE
        SELECT nombre,stock
        INTO p_nombre_producto,p_stock
        FROM ventas.productos
        WHERE id_producto = p_id_producto;

        IF p_stock = 0 THEN
            p_clasificacion := 'AGOTADO';
        ELSIF p_stock BETWEEN 1 AND 5 THEN
            p_clasificacion := 'STOCK CRITICO';
        ELSIF p_stock BETWEEN 6 AND 15 THEN
            p_clasificacion := 'STOCK BAJO';
        ELSE
            p_clasificacion := 'STOCK SUFICIENTE';
        END IF;
    END IF;
END;
$$;

-- Prueba esperada
-- stock 8 STOCK BAJO
CALL ventas.clasificar_inventario_producto(1, NULL, NULL, NULL);

-- stock 4 STOCK CRITICO
CALL ventas.clasificar_inventario_producto(4, NULL, NULL, NULL);

-- no existe
CALL ventas.clasificar_inventario_producto(999, NULL, NULL, NULL); 