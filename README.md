# retail-stock-sales-backend-mysql
Modelado de datos y lógica de negocio para retail multi-sucursal en MySQL Workbench y SQL, con datos de prueba, reportes y futura integración con API en Python.



# Sistema de Gestión de Ventas, Stock y Abastecimiento Retail (MySQL + Python API)

> **Proyecto en desarrollo activo:** Este repositorio se irá actualizando de forma incremental a medida que se completen las distintas etapas del sistema (modelado de datos, lógica en base de datos, datos de prueba y capa de servicios/API).

## Descripción

Este proyecto modela el flujo operativo central de un negocio comercial / retail multi-sucursal (inspirado en la dinámica operativa de supermercados y cadenas comerciales). Tiene como objetivo el administrar de manera integral los usuarios del sistema (clientes, empleados y administradores), el catálogo de productos, las compras a proveedores, las ventas y el control de stock por sucursal, aplicando validaciones de reglas de negocio desde la base de datos y exponiendo luego la lógica mediante una API REST.

## Objetivos técnicos

- Diseñar un **modelo relacional normalizado** en MySQL que soporte la operatoria diaria de compras, ventas, pedidos a proveedores y control de inventario.
- Implementar **reglas de negocio e integridad de datos** directamente en el motor de base de datos mediante *Stored Procedures*, validaciones y consultas analíticas.
- Proveer un entorno reproducible con **datos de prueba** y **casos de consulta útiles** para reportes operativos.
- Construir a futuro una **API REST en Python (FastAPI)** conectada a MySQL para operar los flujos principales, automatizar tareas y sumar pruebas de regresión.

---

## Estado del proyecto (Roadmap)

- [x] **Etapa 1: Modelado Conceptual y DER (MySQL Workbench)** — Definición de entidades principales (`Usuarios`, `Empleados`, `Clientes`, `Sucursales`, `Proveedores`, `Productos`, `Categorias`, `Stock`, `Pedidos`, `Compras`, `Ventas` y sus tablas de detalle) y cardinalidades.
- [ ] **Etapa 2: Script DDL y Creación de Base de Datos** — Exportación y ajuste de tablas, claves primarias/foráneas, restricciones (`UNIQUE`, `NOT NULL`, `CHECK`) e índices.
- [ ] **Etapa 3: Datos de Prueba (`seed_data.sql`)** — Carga inicial de sucursales, usuarios, proveedores, catálogo de productos, stock y operaciones simuladas.
- [ ] **Etapa 4: Stored Procedures y Lógica de Negocio** — Procedimientos para registro de ventas con descuento y validación de stock, recepción de compras/pedidos, altas/bajas controladas y respuestas estandarizadas.
- [ ] **Etapa 5: Consultas Útiles y Reportes** — Queries con `JOIN` y agregaciones para alertas de stock mínimo, productos más vendidos, historial por sucursal y compras por proveedor.
- [ ] **Etapa 6: API REST en Python + Tests y Runbook** — Endpoints con FastAPI conectados a MySQL, validaciones de entrada, pruebas automatizadas y guía de ejecución.

---

## 🗂️ Estructura proyectada del repositorio

```text
├── docs/
│   └── der_modelo_relacional.png    # Diagrama Entidad-Relación (MySQL Workbench)
├── sql/
│   ├── 01_schema.sql                # Creación de base de datos, tablas y relaciones
│   ├── 02_seed_data.sql             # Datos de prueba para validación y testing
│   ├── 03_stored_procedures.sql     # Procedimientos almacenados y reglas de negocio
│   └── 04_queries_reportes.sql      # Consultas útiles y reportes operativos
├── api/                             # (Próximamente) Backend en Python / FastAPI
├── tests/                           # (Próximamente) Pruebas funcionales y de regresión
├── RUNBOOK.md                       # (Próximamente) Guía de despliegue y solución de errores
└── README.md
