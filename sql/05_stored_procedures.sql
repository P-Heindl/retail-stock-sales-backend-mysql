use schema_negocio;

drop procedure if exists sp_recibir_compra;
DELIMITER $$
create procedure sp_recibir_compra
(
	-- in = datos de entrada
	-- datos para comparar los id pedidos
    in p_id_usuario int,
    in p_id_sucursal int,
    in p_id_proveedor int,
    in p_id_producto int,
    
    -- precio y cantidad de productos
    in p_cantidad int,
    in p_precio_unitario_compra decimal(10,2),
    
	-- out = datos de salida
    -- resolucion
    out c_id_compra int,
    out c_resultado int,
    out c_mensaje varchar(200)
)

-- main, etiqueta que nos siver para salir del procedimiento
main: begin
-- compra, detalle, stock y actualizar compra
	
    -- variable local
	declare v_total decimal(10,2);
    declare v_error varchar(200);

	-- si mysql falla.
	declare exit handler for sqlexception
    begin
    get diagnostics condition 1 v_error = message_text;
    rollback;
    set c_id_compra = NULL;
    set c_resultado = -99;
    set c_mensaje = concat('Error inesperado: ', v_error);
    end;
	
    
    
    
    -- cantidad menor a 1.
	if p_cantidad is null or p_cantidad <= 0 then
    set c_resultado = -1;
    set c_mensaje = 'La cantidad debe ser mayor a 0';
    leave main;
    end if;
    
    -- precio menor a 1.
    if p_precio_unitario_compra is null or p_precio_unitario_compra <= 0 then
    set c_resultado = -2;
    set c_mensaje = 'El precio unitario debe ser mayor a 0';
    leave main;
    end if;
    
    -- id de usuario no encontrado o esta inactivo.
    if not exists (select 1 
					from usuario 
                    where id_usuario = p_id_usuario
                    and activo = 1) then
    set c_resultado = -3;
    set c_mensaje = 'No se encontro el id del usuario o esta inactivo';
    leave main;
    end if;
    
    -- id de sucursal no encontrado
    if not exists (select 1 
					from sucursal 
                    where id_sucursal = p_id_sucursal) then
    set c_resultado = -3;
    set c_mensaje = 'No se encontro el id de la sucursal';
    leave main;
    end if;
    
	-- id de proveedor no encontrado o esta inactivo
    if not exists (select 1
					from proveedor 
                    where id_proveedor = p_id_proveedor
                    and activo = 1) then
    set c_resultado = -3;
    set c_mensaje = 'No se encontro el id del proveedor o esta inactivo';
    leave main;
    end if;
    
    -- id de producto no encontrado o inactivo
    if not exists (select 1 
		from producto 
		where id_producto = p_id_producto 
        and activo = 1) then
    set c_resultado = -3;
    set c_mensaje = 'No se encontro el id del producto o esta inactivo';
    leave main;
    end if;
    
	-- el producto debe de venderse en esa sucursal
    if not exists (select 1 
					from stock 
                    where producto_id_producto = p_id_producto
					and sucursal_id_sucursal = p_id_sucursal) then
    set c_resultado = -4;
    set c_mensaje = 'El producto no se vende en esa sucursal';
    leave main;
    end if;
    
    
    -- calculo, cantidad x precios unitarios
    set v_total = p_cantidad * p_precio_unitario_compra;
    
    -- 
    start transaction;
    
    -- fecha_hora_compra se completa sola
    insert into compra (sucursal_id_sucursal, 
    proveedor_id_proveedor, 
    usuario_id_usuario, 
    fecha_recepcion_compra, 
    total_compra, 
    estado_compra) values
    (p_id_sucursal,
    p_id_proveedor,
    p_id_usuario,
    now(),
    v_total,
    'RECIBIDA');
    
    -- el id compra es autoincremental
    set c_id_compra = last_insert_id();
    
    
    insert into detalle_compra (compra_id_compra,
    producto_id_producto, 
    precio_unitario_compra, 
    cantidad) values
    (c_id_compra,
    p_id_producto,
    p_precio_unitario_compra,
    p_cantidad);
    
    update stock
    set cantidad = cantidad + p_cantidad
    where producto_id_producto = p_id_producto
    and sucursal_id_sucursal = p_id_sucursal;
    
    commit;
    
    set c_resultado = 0;
    set c_mensaje = 'Compra registrada y stock actualizado con exito';
    
end $$

delimiter ;


use schema_negocio;
drop procedure if exists sp_registrar_venta;
DELIMITER $$
create procedure sp_registrar_venta
(
	-- in = datos de entrada
	-- datos para comparar los id pedidos
    in p_id_empleado int,
    in p_id_cliente int,
    in p_id_sucursal int,
    in p_id_producto int,
    
    -- precio y cantidad de productos
    in p_cantidad int,
    
	-- out = datos de salida
    -- resolucion
    out c_id_venta int,
    out c_resultado int,
    out c_mensaje varchar(200)
)

main: begin
-- vender, detalle, stock y actualizar venta
	
    -- variables locales
    declare v_error varchar(200);
	declare v_total decimal(10,2);
    declare v_precio decimal(10,2);
    declare v_stock int;

	-- si mysql falla.
	declare exit handler for sqlexception
    begin
    get diagnostics condition 1 v_error = message_text;
    rollback;
    set c_id_venta = NULL;
    set c_resultado = -99;
    set c_mensaje = concat('Error inesperado: ', v_error);
    end;
	
    
    
    
    -- cantidad menor a 1.
	if p_cantidad is null or p_cantidad <= 0 then
    set c_resultado = -1;
    set c_mensaje = 'La cantidad debe ser mayor a 0';
    leave main;
    end if;

    
    -- una venta necesita un empleado o un cliente
    if p_id_empleado is NULL and p_id_cliente is NULL then
    set c_resultado = -3;
    set c_mensaje = 'La venta necesita un empleado o un cliente';
    leave main;
    end if;
    
    -- el id debe ser activo y tener el rol empleado.
    if p_id_empleado is not NULL and not exists (
		select 1
        from usuario as u
        join rol_usuario as ru
        on ru.usuario_id_usuario = u.id_usuario
        join rol as r
        on r.id_rol = ru.rol_id_rol
        where u.id_usuario = p_id_empleado
        and u.activo =1
        and r.nombre_rol = 'Empleado') then
    set c_resultado = -3;
    set c_mensaje = 'Empleado no existe, esta inactivo o no tiene rol de empleado';
    leave main;
    end if;
    
    -- el id debe ser activo y tener rol de cliente.
    if p_id_cliente is not NULL and not exists (
		select 1
        from usuario as u
        join rol_usuario as ru
        on ru.usuario_id_usuario = u.id_usuario
        join rol as r
        on r.id_rol = ru.rol_id_rol
        where u.id_usuario = p_id_cliente
        and u.activo = 1
        and r.nombre_rol = 'Cliente') then
    set c_resultado = -3;
    set c_mensaje = 'Cliente no existe, esta inactivo o no tiene rol de cliente';
    leave main;
    end if;
    
    -- id de sucursal no encontrado
    if not exists (select 1 
					from sucursal 
					where id_sucursal = p_id_sucursal) then
    set c_resultado = -3;
    set c_mensaje = 'No se encontro el id de la sucursal';
    leave main;
    end if;
    
    -- id de producto no encontrado o no activo
    if not exists (select 1 
					from producto 
                    where id_producto = p_id_producto 
                    and activo = 1) then
    set c_resultado = -3;
    set c_mensaje = 'No se encontro el id del producto o esta inactivo';
    leave main;
    end if;
    
	-- el producto debe de venderse en esa sucursal
    if not exists (select 1 
					from stock 
					where producto_id_producto = p_id_producto
					and sucursal_id_sucursal = p_id_sucursal) then
    set c_resultado = -4;
    set c_mensaje = 'El producto no se vende en esa sucursal';
    leave main;
    end if;
    
    if p_id_empleado is not NULL and not exists 
					(select 1 
                    from usuario 
                    where id_usuario = p_id_empleado
					and sucursal_id_sucursal = p_id_sucursal) then
    set c_resultado = -5;
    set c_mensaje = 'El empleado no pertenece a esa sucursal';
    leave main;
    end if;
    
    -- calculo, cantidad x precios unitarios
    
    select precio into v_precio
    from producto
    where id_producto = p_id_producto;
    
    set v_total = p_cantidad * v_precio;
    
    -- 
    start transaction;
    
    select cantidad into v_stock
    from stock
    where producto_id_producto = p_id_producto
    and sucursal_id_sucursal = p_id_sucursal
    for update;
    
    if v_stock < p_cantidad then
    rollback;
    set c_resultado = -6;
    set c_mensaje = 'Stock insuficiente, no se pudo realizar la venta';
    leave main;
    end if;
    
    -- fecha_hora_venta se completa sola
    insert into venta (sucursal_id_sucursal,
    id_empleado,
    id_cliente,
    total_venta,
    estado_venta) values
    (p_id_sucursal,
    p_id_empleado,
    p_id_cliente,
    v_total,
    'COMPLETADA');
    
    -- el id venta es autoincremental
    set c_id_venta = last_insert_id();
    
    
    insert into detalle_venta (venta_id_venta,
    producto_id_producto,
    precio_unitario_venta,
    cantidad) values
    (c_id_venta,
    p_id_producto,
    v_precio,
    p_cantidad);
    
    update stock
    set cantidad = cantidad - p_cantidad
    where producto_id_producto = p_id_producto
    and sucursal_id_sucursal = p_id_sucursal;
    
    commit;
    
    set c_resultado = 0;
    set c_mensaje = 'Venta registrada y stock actualizado con exito';
    
end $$

delimiter ;




use schema_negocio;

drop procedure if exists sp_anular_venta;
DELIMITER $$
create procedure sp_anular_venta
(
	-- solo necesitamos la venta
    in p_id_venta int,
    
    -- aclaramos el resultado de la misma
    out c_resultado int,
    out c_mensaje varchar(200)
)

main: begin
-- anulamos una venta ya registrada, devolviendo el stock de lo pedido.
-- cambia el estado de la venta a anulada, pero no se borra.
-- se guarda para el historial.
	
    -- variables locales
    declare v_error varchar(200);
    declare v_estado varchar(200);
    

	-- si mysql falla.
	declare exit handler for sqlexception
    begin
    get diagnostics condition 1 v_error = message_text;
    rollback;
    set c_resultado = -99;
    set c_mensaje = concat('Error inesperado: ', v_error);
    end;
	
    set c_resultado = 0;
    set c_mensaje = '';
    
    -- la venta debe de existir
    if p_id_venta is NULL and not exists (
		select 1
        from venta
        where id_venta = p_id_venta)then
    set c_resultado = -3;
    set c_mensaje = 'No se encontro la venta';
    leave main;
    end if;
    
    start transaction;
    
    -- para evitar la duplicacion de venta 
    -- mediante dos solicitudes de anulacion a la misma venta,
    -- se lee el estado y se bloquea la fila de venta
    -- (por orden de llegada).
    
    select estado_venta into v_estado
    from venta
    where id_venta = p_id_venta
    for update;
    
    -- la venta debe estar completada
    if v_estado <> 'COMPLETADA' then
    rollback;
    set c_resultado = -4;
    set c_mensaje = concat('No es posible anular la venta, su estado es: ', v_estado);
    leave main;
    end if;
    
    -- se devuelve el stock de la venta 
    -- primero llamamos a stock, lo enlazamos con venta con el id de sucursal
    -- luego hacemos lo mismo con venta y detalle venta
    -- seguimos enlazando los productos de stock y detalle venta
    -- le sumamos la cantidad de detalle a stock
    -- confirmamos que coincida el id de venta con el id enviado.
    update stock as st
    join venta as v
    on v.sucursal_id_sucursal = st.sucursal_id_sucursal
    join detalle_venta as dv
    on dv.venta_id_venta = v.id_venta
    and dv.producto_id_producto = st.producto_id_producto
    set st.cantidad = st.cantidad + dv.cantidad
    where v.id_venta = p_id_venta;
    
    update venta
    set estado_venta = 'ANULADA'
    where id_venta = p_id_venta;
    
    commit;
    
    set c_mensaje = 'Venta anulada y stock devuelto con exito';
    
end $$

delimiter ;