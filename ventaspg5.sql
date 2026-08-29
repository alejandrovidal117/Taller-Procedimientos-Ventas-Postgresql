-- PUNTO 5. Agregar productos a un pedido y actualizar el total
CREATE TYPE ventas.item_pedido AS (
    id_producto INTEGER,
    cantidad INTEGER
);

CREATE OR REPLACE PROCEDURE ventas.agregar_items_pedido(
    IN p_id_pedido INTEGER,
    IN p_items ventas.item_pedido[],
    OUT p_total_pedido NUMERIC(12,2),
    OUT p_mensaje VARCHAR(200)
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_estado ventas.pedidos.estado%TYPE;
    v_item ventas.item_pedido;
    v_nombre_producto VARCHAR(120);
    v_precio NUMERIC(12,2);
    v_stock INTEGER;
    v_subtotal NUMERIC(12,2);
    v_total_acumulado NUMERIC(12,2) := 0;
BEGIN
-- 1-3. Verificar que el pedido exista y este PENDIENTE
    SELECT estado INTO v_estado
    FROM ventas.pedidos
    WHERE id_pedido = p_id_pedido;

    IF v_estado IS NULL THEN
        p_total_pedido := NULL;
        p_mensaje := 'Pedido no existe';
        RETURN;
    ELSIF v_estado <> 'PENDIENTE' THEN
        p_total_pedido := NULL;
        p_mensaje := 'El pedido no puede modificarse';
        RETURN;
    END IF;

-- 4. Recorrer el arreglo de items con FOR
    FOR v_item IN
        SELECT * FROM unnest(p_items)
    LOOP
-- 5. Consultar el producto correspondiente
        SELECT nombre,precio,stock
        INTO v_nombre_producto,v_precio,v_stock
        FROM ventas.productos
        WHERE id_producto = v_item.id_producto;

-- 6. Validaciones con IF / ELSIF
        IF v_nombre_producto IS NULL THEN
            RAISE EXCEPTION 'El producto con id % no existe', v_item.id_producto;
        ELSIF v_item.cantidad <= 0 THEN
            RAISE EXCEPTION 'La cantidad solicitada para el producto % debe ser mayor que 0', v_item.id_producto;
        ELSIF v_stock < v_item.cantidad THEN
            RAISE EXCEPTION 'Stock insuficiente para el producto % (disponible: %, solicitado: %)',
                v_nombre_producto,v_stock,v_item.cantidad;
        ELSE
-- Insertar el detalle, descontar stock y acumular subtotal
            v_subtotal := v_precio * v_item.cantidad;

            INSERT INTO ventas.detalle_pedido (id_pedido, id_producto, cantidad, precio_unitario, subtotal)
            VALUES (p_id_pedido, v_item.id_producto, v_item.cantidad, v_precio, v_subtotal);

            UPDATE ventas.productos
            SET stock = stock - v_item.cantidad
            WHERE id_producto = v_item.id_producto;

            v_total_acumulado := v_total_acumulado + v_subtotal;
        END IF;
    END LOOP;

-- 7. Actualizar el total del pedido
    UPDATE ventas.pedidos
    SET total = v_total_acumulado
    WHERE id_pedido = p_id_pedido;

-- 8. Devolver el total final y el mensaje de exito
    p_total_pedido := v_total_acumulado;
    p_mensaje := 'Productos agregados correctamente';
END;
$$;

-- Ejemplo de ejecucion (usar el id_pedido generado en el Punto 4 para el cliente activo, aqui se asume 1)
CALL ventas.agregar_items_pedido(
    1,
    ARRAY[
        ROW(1, 1)::ventas.item_pedido,
        ROW(2, 2)::ventas.item_pedido,
        ROW(3, 1)::ventas.item_pedido
    ],
    NULL,
    NULL
);

-- Verificación de resultados
SELECT *
FROM ventas.detalle_pedido
WHERE id_pedido = 1;

SELECT id_pedido, estado, total
FROM ventas.pedidos
WHERE id_pedido = 1;

SELECT id_producto, nombre, stock
FROM ventas.productos
ORDER BY id_producto;