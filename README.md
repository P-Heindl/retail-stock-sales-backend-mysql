# retail-stock-sales-backend-mysql

Base de datos MySQL para un negocio retail con varias sucursales: usuarios con roles, catálogo de productos, compras a proveedores, ventas y control de stock por sucursal. Incluye datos de prueba y consultas de reporte. La capa de API en Python (FastAPI) está en desarrollo.

> **Estado:** proyecto en desarrollo. El repositorio se actualiza a medida que se completa cada etapa.

## Estado del proyecto

- [x] Modelo de datos y DER (MySQL Workbench)
- [x] Script de creación de tablas (`01_schema_negocio.sql`)
- [x] Reglas de integridad con `CHECK` y `UNIQUE` (`02_constraints.sql`)
- [x] Datos de prueba (`03_seed.sql`)
- [x] Consultas de reporte (`04_queries_reports.sql`)
- [ ] Stored procedures: registro de ventas y recepción de compras
- [ ] API REST con FastAPI
- [ ] Importación de datos desde CSV (ETL) con validación de filas
- [ ] Tests automatizados con `pytest`
- [ ] `RUNBOOK.md`: puesta en marcha y errores comunes

## Modelo de datos

![Diagrama entidad-relación](docs/der_modelo_relacional.png)

| Tabla | Para qué sirve |
|---|---|
| `usuario` | Personas del sistema. Si trabajan en una sucursal, la referencian (opcional). |
| `rol` | Catálogo de roles: Cliente, Empleado, Admin. |
| `rol_usuario` | Relación N:M: un usuario puede tener varios roles. |
| `sucursal` | Locales del negocio. |
| `categoria` | Categorías de productos. |
| `producto` | Catálogo, con código de barras único y precio. |
| `stock` | Cantidad y stock mínimo de cada producto en cada sucursal (PK compuesta). |
| `proveedor` | Proveedores, con CUIT único. |
| `compra` / `detalle_compra` | Compras a proveedores: cabecera y una fila por producto. |
| `venta` / `detalle_venta` | Ventas: cabecera (sucursal, empleado, cliente) y una fila por producto. |

### Decisiones de diseño

- **Cabecera y detalle:** los datos de toda la operación (quién, dónde, cuándo, estado) van en `compra` y `venta`. El detalle guarda producto, cantidad y precio.
- **Precio al momento:** `detalle_venta` y `detalle_compra` guardan el precio unitario de ese momento, así un cambio de precio no altera operaciones pasadas.
- **Stock por sucursal:** la clave primaria de `stock` es (producto, sucursal).
- **Roles:** empleado y cliente no son tablas separadas, son roles de `usuario`. Un empleado que también compra tiene los dos roles.
- **Venta con dos usuarios:** `id_empleado` e `id_cliente` son opcionales. Sin empleado, es una compra online; sin cliente, es un consumidor final.
- **Compra con estado:** una compra nace `PENDIENTE` (pedido al proveedor) y pasa a `RECIBIDA` cuando llega la mercadería.

### Reglas en la base de datos

Definidas en `02_constraints.sql`:

- Precios y cantidades de los detalles mayores a 0.
- Stock y stock mínimo nunca negativos.
- Totales de compra y venta mayores o iguales a 0.
- Estados limitados: compra (`PENDIENTE`, `RECIBIDA`, `CANCELADA`) y venta (`PENDIENTE`, `COMPLETADA`, `ANULADA`).
- Valores únicos: correo, DNI, código de barras, CUIT, nombre de rol y de categoría.

## Cómo ejecutarlo

**Requisitos:** MySQL 8.0.16 o superior (necesario para que los `CHECK` se apliquen). Verificalo con `SELECT VERSION();`.

Ejecutá los scripts de la carpeta `sql/` en este orden:

```bash
mysql -u root -p < sql/01_schema_negocio.sql
mysql -u root -p < sql/02_constraints.sql
mysql -u root -p < sql/03_seed.sql
```

También podés abrir cada archivo en MySQL Workbench desde una conexión activa y ejecutarlo con el rayo.

Para empezar de cero: `DROP SCHEMA IF EXISTS schema_negocio;` y repetir los tres pasos.

## Datos de prueba

- Los datos son **ficticios y de ejemplo**. Los nombres de marcas, productos y direcciones se usan solo como referencia: el proyecto no tiene vínculo con ninguna empresa.
- Hay 3 sucursales, 3 roles, productos de varias categorías y usuarios con distintos roles (incluido uno con dos roles).
- Incluye casos para probar: productos sin stock y productos por debajo del mínimo.
- Los usuarios tienen un valor provisional en `password_hash`. Se reemplazará por hashes reales de bcrypt cuando se implemente el login en la API.

## Consultas de reporte

`04_queries_reports.sql` contiene:

- stock por sucursal y producto,
- alerta de reposición (productos en o por debajo del stock mínimo),
- usuarios con más de un rol,
- cantidad de productos por categoría,
- catálogo de productos con su categoría y precio.

## Próximos pasos

1. **Stored procedures** (`05_stored_procedures.sql`):
   - `sp_registrar_venta`: valida stock, registra la venta y su detalle, descuenta el stock y calcula el total en una transacción.
   - `sp_recibir_compra`: marca la compra como recibida y suma el stock.
2. **API en FastAPI** que invoque esos procedimientos y se encargue de la autenticación, los permisos por rol y la validación de datos de entrada.
3. **ETL** de un CSV de productos, con reporte de las filas inválidas.
4. **Tests** con `pytest` y un `RUNBOOK.md`.

## Estructura del repositorio

```
├── docs/
│   ├── der_modelo_relacional.png
│   └── negocio.mwb
├── sql/
│   ├── 01_schema_negocio.sql
│   ├── 02_constraints.sql
│   ├── 03_seed.sql
│   └── 04_queries_reports.sql
├── api/            # próximamente
├── tests/          # próximamente
├── .gitignore
└── README.md
```

## English summary

A MySQL database for a multi-branch retail business: users with roles, product catalog, purchases from suppliers, sales, and per-branch stock. The repository includes the schema, integrity constraints (`CHECK` and `UNIQUE`), sample data, and reporting queries. Stored procedures for registering sales and receiving purchases, and a Python REST API (FastAPI) with automated tests, are the next steps.

Requirements: MySQL 8.0.16 or later. Run the scripts in `sql/` in numeric order. All sample data is fictitious and has no affiliation with any company.

## Autor

Pablo Heindl ([@P-Heindl](https://github.com/P-Heindl))
