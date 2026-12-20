# Base de datos para una bicicletería

Trabajo práctico académico grupal desarrollado con **SQL Server y T-SQL**.
Organiza la información de una bicicletería y construye un modelo de análisis
para consultar su actividad comercial.

## ¿Qué hace?

El proyecto tiene dos partes:

- **Modelo transaccional:** representa clientes, empleados, proveedores, locales,
  productos y bicicletas. Registra ventas, compras, alquileres y reparaciones,
  con sus respectivos detalles.
- **Business Intelligence (BI):** organiza la información en tablas de hechos y
  dimensiones para analizar facturación, compras, alquileres y reparaciones.

La carga parte de una tabla de origen llamada `gd_esquema.Maestra`. Los
procedimientos almacenados distribuyen sus datos en el modelo relacional.
Se incluyen claves primarias y foráneas, restricciones, índices y triggers,
además de controles de migración y registro de inconsistencias.

## Archivos

```text
sql/
├── script_creacion_inicial.sql  # Modelo relacional, migración y controles
└── script_creacion_BI.sql       # Modelo analítico, carga y vistas
```

El modelo BI contiene 11 vistas para consultar, entre otros indicadores:

- Facturación mensual de ventas y ticket promedio.
- Participación de ventas por tipo de producto.
- Horas de alquiler y categorías de bicicletas más alquiladas.
- Desvíos en los tiempos de reparación y ranking de repuestos.
- Unidades compradas, compras mensuales y facturación por línea de negocio.

## Requisitos

- SQL Server 2022 o posterior, con soporte para la sintaxis utilizada.
- Un cliente compatible con T-SQL y separadores de lote `GO`, como SQL Server
  Management Studio o `sqlcmd`.
- Una base llamada `GD2C_2026` que contenga `gd_esquema.Maestra` con la estructura
  esperada por los scripts. No alcanza con crear una tabla vacía con ese nombre.
- Permisos para crear tablas, procedimientos, vistas y triggers.

**La base de origen y sus datos no se incluyen.** Este repositorio publica el
código del trabajo; no permite reproducir la carga completa sin preparar primero
el origen compatible. No es una aplicación web ni tiene una interfaz gráfica.

## Orden de ejecución

Usar una base de práctica: los scripts eliminan y recrean objetos del esquema
`TASKS_MANAGERS`. Volver a ejecutarlos puede reemplazar datos existentes de ese
esquema.

1. Preparar la base de origen y verificar la existencia de `gd_esquema.Maestra`.
2. Ejecutar `sql/script_creacion_inicial.sql` completo. Crea el modelo, carga los
   datos y ejecuta los controles incluidos.
3. Revisar los resultados y las incidencias de migración antes de continuar.
4. Ejecutar `sql/script_creacion_BI.sql` completo. Construye y carga el modelo BI.
5. Consultar las vistas analíticas. Por ejemplo:

```sql
USE [GD2C_2026];
GO

SELECT *
FROM TASKS_MANAGERS.BI_V01_FACTURACION_VENTAS_MENSUAL;

SELECT *
FROM TASKS_MANAGERS.BI_V11_FACTURACION_NEGOCIO;
```

## Alcance de esta publicación

Se incluyen los dos scripts de la entrega de BI. Se excluyen carátulas, PDF,
identificación de integrantes, exportaciones de datos y el historial Git de la
carpeta original. Los nombres de columnas como DNI, teléfono o dirección describen
el modelo; no contienen datos personales cargados en el repositorio.

La preparación para publicación revisó los archivos estáticamente. No se ejecutó
la migración ni se validaron sus resultados contra una base de origen.
