-- recibimos la compra con exito
CALL sp_recibir_compra(1, 1, 1, 1, 10, 2000.00, @id, @res, @msg);
SELECT @id, @res, @msg;

-- caso de error -1
CALL sp_recibir_compra(1, 1, 1, 1, 0, 2000.00, @id, @res, @msg);
SELECT @id, @res, @msg;

-- caso de error -2
CALL sp_recibir_compra(1, 1, 1, 1, 10, 0, @id, @res, @msg);
SELECT @id, @res, @msg;

-- caso de error -3
CALL sp_recibir_compra(1, 1, 1, 999, 10, 2000.00, @id, @res, @msg);
SELECT @id, @res, @msg;

-- caso de error -4
CALL sp_recibir_compra(1, 2, 1, 2, 10, 2000.00, @id, @res, @msg);
SELECT @id, @res, @msg;

-- verificación del caso exitoso
SELECT * FROM compra ORDER BY id_compra DESC LIMIT 1;
SELECT * FROM detalle_compra ORDER BY compra_id_compra DESC LIMIT 1;
SELECT * FROM stock WHERE producto_id_producto = 1 AND sucursal_id_sucursal = 1;


-- recibimos la venta con exito
call sp_registrar_venta(1, 4, 1, 2, 3, @id, @res, @msg);
select @id, @res, @msg;
select * from detalle_venta order by venta_id_venta desc limit 1;

-- modificamos la venta
update producto set precio = 6000 where id_producto = 2;
call sp_registrar_venta(1, 4, 1, 2, 1, @id, @res, @msg);
select * from detalle_venta order by venta_id_venta;   -- 5210 en la primera, 6000 en la segunda
update producto set precio = 5210 where id_producto = 2;

-- confirmamos que las tablas activo funcionen

-- desactivamos
update producto set activo = 0 where id_producto = 3;

call sp_registrar_venta(1, 4, 1, 3, 1, @id, @res, @msg);
select @id, @res, @msg;      -- esperado: -3, "no se encontro ... o esta inactivo"

call sp_recibir_compra(1, 1, 1, 3, 5, 1000.00, @id, @res, @msg);
select @id, @res, @msg;      -- esperado: -3

-- reactivamos
update producto set activo = 1 where id_producto = 3;
call sp_registrar_venta(1, 4, 1, 3, 1, @id, @res, @msg);
select @id, @res, @msg;      -- esperado: 0


-- confirmamos si se anula la venta

select * from venta where id_venta = 1;
select * from stock where producto_id_producto = 2 and sucursal_id_sucursal = 1;

call sp_anular_venta(1, @res, @msg);
select @res, @msg; -- primera vez: 0, segunda vez: -4 y fijarse que el id 1 tenga estado anulado

call sp_anular_venta(999, @res, @msg);
select @res, @msg; -- -3

call sp_anular_venta(NULL, @res, @msg); 
select @res, @msg; -- -3