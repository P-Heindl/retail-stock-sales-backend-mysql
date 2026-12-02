-- Stock por sucursal y producto 
-- (mostrando nombre de sucursal, categoria, producto, cantidad actual y stock minimo).
use schema_negocio;
select s.nombre_sucursal as sucursal, 
c.nombre_categoria as categoria, 
p.nombre_producto as producto, 
st.cantidad as cantidad, 
st.stock_minimo as stock_minimo
from stock as st
join sucursal as s 
	on st.sucursal_id_sucursal = s.id_sucursal
join producto as p
	on st.producto_id_producto = p.id_producto
join categoria as c
	on p.categoria_id_categoria = c.id_categoria;
    
-- Alerta de reposición / stock bajo 
-- (productos donde cantidad <= stock_minimo o cantidad = 0, 
-- ideal para lo que ya cargaste con cantidad = 0 en stock).

select p.nombre_producto as producto,
st.cantidad as cantidad,
st.stock_minimo as stock_minimo,
s.nombre_sucursal as Sucursal
from producto as p
left join stock as st
	on st.producto_id_producto = p.id_producto
left join sucursal as s
	on st.sucursal_id_sucursal = s.id_sucursal
where st.cantidad = 0 or st.cantidad < st.stock_minimo;


-- Usuarios y sus roles (con JOIN entre usuario, rol_usuario y rol, para ver quién tiene más de un rol).

select concat(u.nombre, ' ', u.apellido) as Usuario,
		group_concat(r.nombre_rol order by r.nombre_rol separator ', ' ) as Roles,
        count(*) as Cantidad_roles
from rol_usuario as ru
join usuario as u
	on ru.usuario_id_usuario = u.id_usuario
join rol as r
	on ru.rol_id_rol = r.id_rol
group by u.id_usuario, u.nombre, u.apellido
having count(*) > 1; 



-- Conteo de productos por categoría (GROUP BY + COUNT): 
-- para mostrar cuántas referencias cargaste en cada categoría 
-- (incluyendo categorías con 0 productos si hacés LEFT JOIN desde categoria).

select c.nombre_categoria as Categoria,
count(p.id_producto) as Conteo_producto
from categoria as c
left join producto as p
	on c.id_categoria = p.categoria_id_categoria
group by c.id_categoria, c.nombre_categoria;


-- Catalogo de productos con su categoria y precio: simple y prolija 
-- (id_producto, codigo_barras, nombre_producto, nombre_categoria, precio), 
-- ideal para un listado de catalogo.

select c.nombre_categoria as Categoria,
p.id_producto as ID,
p.nombre_producto as Producto,
p.codigo_barras as Codigo_de_barras,
p.precio as Precio
from producto as p
join categoria as c
	on c.id_categoria = p.categoria_id_categoria
ORDER BY c.nombre_categoria, p.nombre_producto;
