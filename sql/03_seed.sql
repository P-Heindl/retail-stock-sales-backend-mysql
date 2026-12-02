use schema_negocio;

-- agregamos filas a las tablas existentes con insert.
-- (...) para las columnas a rellenar.
-- values(...), (...) para insertar los valores en orden.


-- seguimos un orden exigido por el uso de las claves foraneas que exigen
-- que lo referenciado exista antes.
-- rol -> sucursal -> categoria -> proveedor -> producto -> usuario 
-- ->rol_usuario -> stock.
-- primero las tablas independientes (sin FK) y luego las que dependen de ellas.

insert into rol (nombre_rol) 
values 
('Cliente'), 
('Empleado'), 
('Admin');
-- catalogo fijo, se agregan tres roles: 
-- cliente, puede ver los productos, comprarlos y ver sus compras.
-- empleado, registra las ventas, registra y compra a proveedores y consulta stock.
-- administradores, lo mismo que el empleado, crea y edita productos, 
-- categorias y precios, gestiona proveedores, usuarios y roles, y ve reportes.

insert into sucursal (nombre_sucursal, 
direccion)
values 
('Carrefour Market', 'Av. Belgrano 422, Avellaneda'), 
('Carrefour Maxi', 'Av. Hipolito Yrigoyen 299, Avellaneda'),
('Carrefour Hipermercado', 'Oliden 450, Lomas de Zamora');

-- crea 3 sucursales.
-- se creo mas de una para probrar que el stock y los empleados se operen en su propia sucursal.

insert into categoria (nombre_categoria, 
descripcion)
values 
('Bebidas', 'Aguas, gaseosas, jugos, vinos y cervezas'), 
('Almacen', 'Productos secos, conservas y condimentos'), 
('Lacteos', 'Leches, yogures, quesos, mantecas y frescos'), 
('Golosinas', NULL),
('Carnes y pescados', 'Carnes vacunas, aves, cerdo, pescados y mariscos'),
('Limpieza', 'Artículos de limpieza del hogar y cuidado ropa'),
('Panadería', 'Panificados, facturas, tortas y repostería'),
('Hogar', 'Bazar, textiles, decoración y uso cotidiano'),
('Electro y tecnología', 'Electrodomésticos, audio, TV y accesorios tech'),
('Congelados', 'Alimentos congelados, comidas listas y helados');

-- se crearon varias categorias con sus descripciones.
-- se acepta el null.

insert into proveedor (nombre_proveedor, 
razon_social, 
cuit, 
email, 
telefono)
values 
('Lacteos Sur', 'Lacteos del Sur SA', '30111111119', 'ventas@lacteossur.test', '1122334455'),
('Pan Norte', 'Panaderia del Norte N', '20033333338', 'pan@alnorte.test', '1166778899');

-- insertamos dos proveedores, datos inventados
-- el cui es unico y debe de tener 11 digitos

insert into producto (categoria_id_categoria, 
codigo_barras, 
nombre_producto, 
precio)
values 
(3, '7790000000051', 'Leche Protein La Serenisima 1L', 2430.00),
(3, '7790000000123', 'Manteca La Serenisima 200g', 5210.00),
(3, '7790000006723', 'Jamon Cocido Feteado 150g', 3700.00),
(3, '7790000001122', 'Yogur Griego Yogurisimo 300g', 5405.00),
(7, '7790000000019', 'Pan de Salvado Carrefuor', 4886.10),
(7, '7790000000377', 'Medialunas con manteca x 12u', 5280.00);

-- insertamos los productos de los proveedores ya aobtenidos.
-- el categoria_id_categoria debe coincidir con el orden de las categorias
-- por eso los productos con el numero 3 coinciden con lacteos
-- y los numeros con 7 coinciden con la panaderia.
-- el codigo de barra es un texto de 13 digitos unico.
-- los precios deben ser mayor a 0.

insert into usuario 
(nombre, apellido, celular, correo_electronico, password_hash, dni, sucursal_id_sucursal)
values 
('Ignacio', 'Lopez', '1123456789', 'iglopez@example.com', '<HASH>', '78124536', 1), 
('Maximo', 'Rodriguez', '1777888999', 'maxz@example.com', '<HASH>', '45454566', 2),
('Rodrigo', 'Chavez', '1112223334', 'rodri@example.com', '<HASH>', '54545477', 3),  
('Lucia', 'DeLuque', '1122223333', 'luciz@example.com', '<HASH>', '22333444', NULL), 
('Jesus', 'Salvador', '1111111110', 'dios@example.com', '<HASH>', '00000001', NULL); 

-- se insertaron usuarios de prueba.
-- password_hash va el hash de bcrypt generado en Python.
-- sucursal_id_sucursal puede ir NULL si no es un empleado.
-- dni y correo son unicos.

insert into rol_usuario (rol_id_rol, 
usuario_id_usuario)
values 
(2, 1),
(2, 2), (1,2),
(2, 3),
(1, 4),
(3, 5);

-- se insertaron roles para cada usuario.
-- rol 1. Cliente, rol 2. Empleado y rol 3. Admin.
-- luego del rol, va el usuario correspondiente, se puede tener más de un rol.
-- la PK compuesta impide repetir el mismo par.

insert into stock (producto_id_producto, 
sucursal_id_sucursal, 
stock_minimo, 
cantidad)
values
(1, 1, 5, 0),
(2, 1, 1, 20),
(3, 1, 10, 15),
(4, 1, 1, 0),
(5, 1, 10, 10),
(6, 1, 12, 0),
(1, 2, 5, 30),
(4, 2, 3, 0),
(1, 3, 10, 11);

-- crea una fila para cada combinacion de producto-sucursal.
-- si no hay fila, el producto no se vende.
-- primero el producto id que corresponde por orden de insercion de procuto.
-- 1 = leche, 2 =manteca, 3 = jamon, 4 = yogur, 5 = pan y 6 = medialunas.
-- segundo seria la sucursal, como hay tres se inserto en esas solamente.
-- 1 = Market, 2 = Maxi y 3 = Hipermercado.
-- tercero esta el stock minimo, indicando la falta de stock.
-- cuarto tenemos la cantidad del producto actual.
-- si falta la fila del producto, la API no sabra si es por falta de stock
-- o por un error.
--