-- PUNTO 2. Consultar el stock de un producto
CREATE OR REPLACE PROCEDURE ventas.consultar_stock_producto(
    IN p_id_producto INTEGER,
    OUT p_nombre_producto VARCHAR(120),
    OUT p_stock INTEGER,
    OUT p_estado VARCHAR(30)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_existe BOOLEAN;
BEGIN
    -- Verificamos primero si el producto existe
    SELECT EXISTS (
        SELECT 1 FROM ventas.productos WHERE id_producto = p_id_producto
    ) INTO v_existe;

    IF NOT v_existe THEN
        p_nombre_producto := NULL;
        p_stock := NULL;
        p_estado := 'NO EXISTE';
    ELSE
        -- Traemos nombre y stock del producto
        SELECT nombre, stock
        INTO p_nombre_producto, p_stock
        FROM ventas.productos
        WHERE id_producto = p_id_producto;

        IF p_stock = 0 THEN
            p_estado := 'AGOTADO';
        ELSE
            p_estado := 'DISPONIBLE';
        END IF;
    END IF;
END;
$$;

-- Prueba esperada
CALL ventas.consultar_stock_producto(1, NULL, NULL, NULL);
CALL ventas.consultar_stock_producto(999, NULL, NULL, NULL);