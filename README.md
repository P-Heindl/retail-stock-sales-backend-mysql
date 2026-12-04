# retail-stock-sales-backend-mysql

Base de datos MySQL para un negocio retail con varias sucursales: usuarios con roles, catálogo de productos, compras a proveedores, ventas y control de stock por sucursal. Incluye datos de prueba y consultas de reporte. La capa de API en Python (FastAPI) está en desarrollo.

> **Estado:** proyecto en desarrollo. El repositorio se actualiza a medida que se completa cada etapa.

## Estado del proyecto

- [x] Modelo de datos y DER (MySQL Workbench)
- [x] Script de creación de tablas
- [x] Reglas de integridad con `CHECK` y `UNIQUE`
- [x] Datos de prueba
- [x] Stored procedures: registro de ventas, recepción de compras y anulación de ventas
- [x] Pruebas manuales de los procedimientos (exitosos y errores)
- [x] Consultas de reporte básicas
- [ ] API REST con FastAPI
- [ ] Importación de datos desde CSV (ETL) con validación de filas
- [ ] Tests automatizados con `pytest`
- [ ] `RUNBOOK.md`: puesta en marcha y errores comunes
- [ ] Mejora: ventas y compras con varios productos

## Modelo de datos

![Diagrama entidad-relación](docs/der_modelo_relacional.png)

| Tabla | Para qué sirve |
|---|---|
| `usuario` | Personas del sistema. Si trabajan en una sucursal, la referencian (opcional). Tiene baja lógica (`activo`).|
| `rol` | Catálogo de roles: Cliente, Empleado, Admin. |
| `rol_usuario` | Relación N:M: un usuario puede tener varios roles. |
| `sucursal` | Locales del negocio. |
| `categoria` | Categorías de productos. |
| `producto` | Catálogo, con código de barras único y precio. Tiene baja lógica (`activo`).|
| `stock` | Cantidad y stock mínimo de cada producto en cada sucursal (PK compuesta). |
| `proveedor` | Proveedores, con CUIT único. Tiene baja lógica (`activo`)|
| `compra` / `detalle_compra` | Compras a proveedores: cabecera y una fila por producto. |
| `venta` / `detalle_venta` | Ventas: cabecera (sucursal, empleado, cliente) y una fila por producto. |

### Decisiones de diseño

- **Cabecera y detalle:** los datos de toda la operación (quién, dónde, cuándo, estado) van en `compra` y `venta`. El detalle guarda producto, cantidad y precio.
- **Precio al momento:** `detalle_venta` y `detalle_compra` guardan el precio unitario de ese momento, así un cambio de precio no altera operaciones pasadas.
- **El precio de venta** lo decide la base: `sp_registrar_venta` lee el precio de `producto.precio` en lugar de recibirlo como parámetro, para que quien invoque el procedimiento no pueda falsearlo.
- **Stock por sucursal:** la clave primaria de `stock` es (producto, sucursal). Si no hay fila para esa combinación, el producto no se vende en esa sucursal.
- **Roles:** empleado y cliente no son tablas separadas, son roles de `usuario`. Un empleado que también compra tiene los dos roles.
- **Venta con dos usuarios:** `id_empleado` e `id_cliente` son opcionales, pero debe existir al menos uno. Sin empleado, es una venta online; sin cliente, es un consumidor final.
- **Baja lógica:** productos, usuarios y proveedores no se borran, se desactivan (`activo = 0`). Las FK protegen el historial de ventas y compras, y los procedimientos rechazan registros inactivos.
- **Anular no es borrar:** una venta anulada queda en la base con estado `ANULADA` y su stock se devuelve. Los reportes de ventas deben filtrar `estado_venta` = `'COMPLETADA'`.
- **Estados de compra:** hoy `sp_recibir_compra` registra la compra directamente como `RECIBIDA`. `PENDIENTE` y `CANCELADA` quedan permitidos por la base para un futuro flujo de pedidos.

### Reglas en la base de datos

Definidas en `02_constraints.sql`:

- Precios y cantidades de los detalles mayores a 0.
- Stock y stock mínimo nunca negativos.
- Totales de compra y venta mayores o iguales a 0.
- Estados limitados: compra (`PENDIENTE`, `RECIBIDA`, `CANCELADA`) y venta (`PENDIENTE`, `COMPLETADA`, `ANULADA`).
- `activo` solo puede valer 0 o 1.
- Valores únicos: correo, DNI, código de barras, CUIT, nombre de rol y de categoría.

## Stored procedures

Definidos en `05_stored_procedures.sql`. Cada uno devuelve un código (`c_resultado`) y un mensaje (`c_mensaje`) por parámetros de salida, y trabaja dentro de una transacción: si algo falla, no se guarda nada.

| Procedimiento |	Qué hace |
|---|---|
|  `sp_recibir_compra` |	Registra una compra a un proveedor ya recibida y suma el stock de la sucursal. |
| `sp_registrar_venta` |	Valida roles, sucursal y stock (bloqueando la fila para evitar ventas
simultáneas), registra la venta y descuenta el stock. |
| `sp_anular_venta` |	Anula una venta completada y devuelve el stock. |

## Códigos de resultado

El mismo número puede significar cosas distintas según el procedimiento.

| Procedimiento |	Código |	Significado |
|---|---|---|
| todos |	0 |	Éxito. |
| compra, venta	| -1 |	Cantidad inválida. |
| compra |	-2 |	Precio unitario inválido. |
|todos |	-3 |	No existe, está inactivo o no tiene el rol requerido. |
| compra, venta |	-4 |	El producto no se vende en esa sucursal. |
| anular |	-4 |	La venta no está en estado COMPLETADA. |
| venta |	-5 |	El empleado no pertenece a esa sucursal. |
| venta |	-6 |	Stock insuficiente. |
| todos |	-99 |	Error inesperado (se deshace la transacción y se devuelve el mensaje de MySQL). |

## Cómo ejecutarlo

**Requisitos:** MySQL 8.0.16 o superior (necesario para que los `CHECK` se apliquen). Verificalo con `SELECT VERSION();`.

Ejecutá los scripts de la carpeta `sql/` en este orden:

```bash
mysql -u root -p < sql/00_reset.sql              # opcional: borra y recrea el esquema vacío
mysql -u root -p < sql/01_schema_negocio.sql
mysql -u root -p < sql/02_constraints.sql
mysql -u root -p < sql/03_seed.sql
mysql -u root -p < sql/05_stored_procedures.sql
```

También podés abrir cada archivo en MySQL Workbench desde una conexión activa y ejecutarlo con el rayo.
- `04_queries_reports.sql`: consultas de reporte, para ejecutar a demanda.
- `06_test_sp.sq`l: pruebas de los procedimientos con los resultados esperados en los comentarios. Modifica datos (crea ventas y compras), por eso conviene ejecutarlo sobre una base recién cargada.

Para empezar de cero, ejecutá de nuevo `00_reset.sql` y repetí los pasos.

## Datos de prueba

- Los datos son **ficticios y de ejemplo**. Los nombres de marcas, productos y direcciones se usan solo como referencia: el proyecto no tiene vínculo con ninguna empresa.
- Hay 3 sucursales, 3 roles y productos de varias categorías.
- Los usuarios 1 a 3 son empleados de las sucursales 1 a 3; el usuario 2 también es cliente; el usuario 4 es cliente y el usuario 5 es administrador.
- Incluye casos para probar: productos sin stock y productos por debajo del mínimo.
- Los usuarios tienen un valor provisional en `password_hash`. Se reemplazará por hashes reales de bcrypt cuando se implemente el login en la API.

## Consultas de reporte

`04_queries_reports.sql` contiene:

- stock por sucursal y producto,
- alerta de reposición (productos en o por debajo del stock mínimo),
- usuarios con más de un rol,
- cantidad de productos por categoría,
- catálogo de productos con su categoría y precio.

## Limitaciones conocidas
- Cada venta y cada compra registra un solo producto. Soportar varios requiere que el procedimiento reciba una lista de productos, para conservar la atomicidad de la operación. Está planeado como mejora.
- Los procedimientos validan los datos y las reglas del negocio, pero no la autenticación ni los permisos por rol: eso corresponde a la API.

## Próximos pasos

 1. API en FastAPI que invoque los procedimientos y se encargue de la autenticación, los permisos por rol y la validación de datos de entrada. Los códigos de resultado se traducirán a códigos HTTP (por ejemplo, -3 a 404 y -6 a 409).
 2. ETL de un CSV de productos, con reporte de las filas inválidas.
 3. Tests con pytest y un RUNBOOK.md.
 4. Reportes de ventas por día y sucursal, productos más vendidos y compras por proveedor.

## Estructura del repositorio

```
├── docs/
│   ├── der_modelo_relacional.png
│   └── negocio.mwb
├── sql/
│   ├── 00_reset.sql
│   ├── 01_schema_negocio.sql
│   ├── 02_constraints.sql
│   ├── 03_seed.sql
│   ├── 04_queries_reports.sql
│   ├── 05_stored_procedures.sql
│   └── 06_test_sp.sql
├── api/            # próximamente
├── tests/          # próximamente
├── .gitignore
└── README.md
```

## Uso de IA en el proyecto
Usé asistentes de IA (principalmente Claude) como herramienta de apoyo para revisar el diseño, entender conceptos y revisar código. Esto es lo que delegué y cómo lo validé:
- **Revisión del modelo de datos:** la IA señaló problemas del diagrama, como relaciones que arrastraban columnas duplicadas a las claves primarias, detalle_compra apuntando al proveedor en lugar del producto, y Pedido y Compra representando lo mismo. Rehice el modelo en MySQL Workbench y revisé el SQL exportado tabla por tabla.
- **Tests de prueba:** la IA me ayudó a armar los casos de `06_test_sp.sql` (casos exitosos y de error de cada procedimiento).
- **Errores que aparecieron al validar y corregí:** un estado de compra que fallo el check devolviendo -99 y el porque fallo, el reemplazar `TINYINT(1)` por `TINYINT` para evitar las advertencias y un borrador para este README que incluia tablas que ya no pertenecían al proyecto y que elimine.
- **Criterio:** todo el código se ejecutó y se probó en MySQL antes de incluirlo, y los resultados inesperados se analizaron con el mensaje de error real en lugar de aceptar la propuesta tal cual.

## English summary

A MySQL database for a multi-branch retail business: users with roles, product catalog, purchases from suppliers, sales, and per-branch stock. The repository includes the schema, integrity constraints (`CHECK` and `UNIQUE`), sample data, reporting queries, and stored procedures for registering purchases, registering sales (with stock validation and row locking), and cancelling sales. A Python REST API (FastAPI) with automated tests, are the next steps.

AI assistants were used as a support tool to review the design and the code; every proposal was run and tested in MySQL before being included.

Requirements: MySQL 8.0.16 or later. Run the scripts in `sql/` in numeric order. All sample data is fictitious and has no affiliation with any company.

## Autor

Pablo Heindl ([@P-Heindl](https://github.com/P-Heindl))
