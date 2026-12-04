use schema_negocio;

-- CHECKS para verificar la modificacion o el ingreso de cada fila.
-- si no cumple la condicion, rechaza la operacion con un error.
-- complementa la validacion de la API. 
-- REQUIRIMIENTO: utilizar la version de mysql 8.0.16 para que se puedan aplicar.

-- ALTER TABLE para la modificacion de una tabla existente.
-- ADD constraint para agregar una restriccion, le añado el prefijo chk_ para encontrarla mejor.
-- CHECK (...) es la condicion a cumplir.

alter table producto
	add constraint chk_producto_precio 
    check(precio > 0);
-- no se aceptan productos con precios en negativo o sin precio
    
alter table stock
	add constraint chk_stock_minimo 
    check (stock_minimo >= 0),
    
    add constraint chk_stock_cantidad 
    check (cantidad >= 0);
-- no se aceptan stock a deber o en negativo
-- ayuda a evitar las ventas simultaneas que descuentan de mas

alter table detalle_venta
	add constraint chk_dv_precio 
    check (precio_unitario_venta > 0),
    add constraint chk_dv_cantidad 
    check (cantidad > 0);
    
alter table detalle_compra
	add constraint chk_dc_precio 
    check (precio_unitario_compra > 0),
    
    add constraint chk_dc_cantidad 
    check (cantidad > 0);

	
-- en los detalles siempre debe haber un precio y una cantidad mayor a 0

alter table compra
	add constraint chk_total_compra 
    check (total_compra >= 0),
    
	add constraint chk_estado_compra 
    check (estado_compra in ('PENDIENTE','RECIBIDA', 'CANCELADA'));

alter table venta
	add constraint chk_total_venta 
    check (total_venta >= 0),
    
	add constraint chk_estado_venta 
    check (estado_venta in ('PENDIENTE','COMPLETADA', 'ANULADA'));

-- en las compra y venta de productos su estado debe de mostrar si esta pendiente o completa/recibida.
-- ambos no aceptan que el total sea negativo.
	
alter table rol
	add constraint uq_rol_nombre unique (nombre_rol);
    
alter table categoria
	add constraint uq_categoria_nombre unique (nombre_categoria);
    
-- verificamos si el producto se sigue vendiendo o si el usuario/proveedor se le sigue vendiendo/comprando.
-- utiliza tinyint que funciona como un booleano, ocupando 1 byte solamente, 0 inactivo y 1 activo.
    
alter table producto
	add constraint chk_producto_activo check (activo in (0,1));
    
alter table usuario
	add constraint chk_usuario_activo check (activo in (0,1));
    
alter table proveedor
	add constraint chk_proveedor_activo check (activo in (0,1));