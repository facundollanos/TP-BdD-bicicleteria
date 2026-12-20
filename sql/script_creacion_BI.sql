USE [GD2C_2026];
SET NOCOUNT ON;
SET XACT_ABORT ON;

GO

IF SCHEMA_ID('TASKS_MANAGERS') IS NULL
    THROW 51100, 'Primero ejecutar script_creacion_inicial.sql.', 1;
IF OBJECT_ID('TASKS_MANAGERS.VENTA','U') IS NULL
   OR OBJECT_ID('TASKS_MANAGERS.COMPRA','U') IS NULL
   OR OBJECT_ID('TASKS_MANAGERS.ALQUILER','U') IS NULL
   OR OBJECT_ID('TASKS_MANAGERS.REPARACION','U') IS NULL
    THROW 51101, 'Falta el modelo transaccional.', 1;

GO

DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V01_FACTURACION_VENTAS_MENSUAL;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V02_TICKET_PROMEDIO;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V03_PORCENTAJE_VENTAS_TIPO;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V04_HORAS_ALQUILER;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V05_TOP_CATEGORIAS_ALQUILER;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V06_DESVIO_REPARACIONES;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V07_RANKING_REPUESTOS;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V08_PORCENTAJE_INGRESOS_REPARACION;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V09_UNIDADES_COMPRADAS;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V10_COMPRAS_MENSUALES;
DROP VIEW IF EXISTS TASKS_MANAGERS.BI_V11_FACTURACION_NEGOCIO;
DROP PROCEDURE IF EXISTS TASKS_MANAGERS.sp_bi_cargar_datos;
DROP PROCEDURE IF EXISTS TASKS_MANAGERS.sp_bi_cargar_facturacion;
DROP PROCEDURE IF EXISTS TASKS_MANAGERS.sp_bi_cargar_reparaciones;
DROP PROCEDURE IF EXISTS TASKS_MANAGERS.sp_bi_cargar_alquileres;
DROP PROCEDURE IF EXISTS TASKS_MANAGERS.sp_bi_cargar_compras;
DROP PROCEDURE IF EXISTS TASKS_MANAGERS.sp_bi_cargar_ventas;
DROP PROCEDURE IF EXISTS TASKS_MANAGERS.sp_bi_cargar_dimensiones;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_HECHO_VENTA;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_HECHO_COMPRA;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_HECHO_COMPRA_TOTAL;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_HECHO_ALQUILER;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_HECHO_REPARACION;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_HECHO_REPUESTO;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_HECHO_INGRESO_REPARACION;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_HECHO_FACTURACION;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_LINEA_NEGOCIO;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_TIPO_INGRESO;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_CATEGORIA_REPUESTO;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_CATEGORIA_BICICLETA;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_TIPO_PRODUCTO;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_RANGO_ETARIO;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_LOCAL;
DROP TABLE IF EXISTS TASKS_MANAGERS.BI_TIEMPO;

GO

CREATE TABLE TASKS_MANAGERS.BI_TIEMPO (
    id_tiempo INT NOT NULL,
    anio INT NULL,
    trimestre INT NULL,
    mes INT NULL,
    CONSTRAINT PK_BI_TIEMPO PRIMARY KEY (id_tiempo)
);

CREATE TABLE TASKS_MANAGERS.BI_LOCAL (
    id_local INT NOT NULL,
    nombre VARCHAR(255) NULL,
    direccion VARCHAR(255) NULL,
    localidad VARCHAR(255) NULL,
    provincia VARCHAR(255) NULL,
    CONSTRAINT PK_BI_LOCAL PRIMARY KEY (id_local)
);

CREATE TABLE TASKS_MANAGERS.BI_RANGO_ETARIO (
    id_rango_etario INT NOT NULL,
    descripcion VARCHAR(255) NOT NULL,
    edad_desde INT NULL,
    edad_hasta INT NULL,
    CONSTRAINT PK_BI_RANGO_ETARIO PRIMARY KEY (id_rango_etario)
);

CREATE TABLE TASKS_MANAGERS.BI_TIPO_PRODUCTO (
    id_tipo_producto INT NOT NULL,
    tipo_producto VARCHAR(255) NOT NULL,
    CONSTRAINT PK_BI_TIPO_PRODUCTO PRIMARY KEY (id_tipo_producto)
);

CREATE TABLE TASKS_MANAGERS.BI_CATEGORIA_BICICLETA (
    id_categoria_bicicleta INT NOT NULL,
    categoria VARCHAR(255) NOT NULL,
    CONSTRAINT PK_BI_CATEGORIA_BICICLETA PRIMARY KEY (id_categoria_bicicleta)
);

CREATE TABLE TASKS_MANAGERS.BI_CATEGORIA_REPUESTO (
    id_categoria_repuesto INT NOT NULL,
    categoria VARCHAR(255) NOT NULL,
    CONSTRAINT PK_BI_CATEGORIA_REPUESTO PRIMARY KEY (id_categoria_repuesto)
);

CREATE TABLE TASKS_MANAGERS.BI_TIPO_INGRESO (
    id_tipo_ingreso INT NOT NULL,
    tipo_ingreso VARCHAR(255) NOT NULL,
    CONSTRAINT PK_BI_TIPO_INGRESO PRIMARY KEY (id_tipo_ingreso)
);

CREATE TABLE TASKS_MANAGERS.BI_LINEA_NEGOCIO (
    id_linea_negocio INT NOT NULL,
    linea_negocio VARCHAR(255) NOT NULL,
    CONSTRAINT PK_BI_LINEA_NEGOCIO PRIMARY KEY (id_linea_negocio)
);

ALTER TABLE TASKS_MANAGERS.BI_TIEMPO ADD CONSTRAINT CK_BI_TIEMPO CHECK ((id_tiempo=0 AND anio IS NULL AND trimestre IS NULL AND mes IS NULL) OR (id_tiempo>0 AND anio IS NOT NULL AND mes BETWEEN 1 AND 12 AND trimestre=(mes+2)/3 AND id_tiempo=anio*100+mes));

CREATE TABLE TASKS_MANAGERS.BI_HECHO_VENTA (
    id_tiempo INT NOT NULL,
    id_local INT NOT NULL,
    id_rango_etario INT NOT NULL,
    id_tipo_producto INT NOT NULL,
    cantidad_ventas BIGINT NOT NULL,
    unidades BIGINT NULL,
    importe NUMERIC(38,2) NULL,
    CONSTRAINT PK_BI_HECHO_VENTA PRIMARY KEY (id_tiempo, id_local, id_rango_etario, id_tipo_producto),
    CONSTRAINT FK_BI_HECHO_VENTA_id_tiempo FOREIGN KEY (id_tiempo) REFERENCES TASKS_MANAGERS.BI_TIEMPO (id_tiempo),
    CONSTRAINT FK_BI_HECHO_VENTA_id_local FOREIGN KEY (id_local) REFERENCES TASKS_MANAGERS.BI_LOCAL (id_local),
    CONSTRAINT FK_BI_HECHO_VENTA_id_rango_etario FOREIGN KEY (id_rango_etario) REFERENCES TASKS_MANAGERS.BI_RANGO_ETARIO (id_rango_etario),
    CONSTRAINT FK_BI_HECHO_VENTA_id_tipo_producto FOREIGN KEY (id_tipo_producto) REFERENCES TASKS_MANAGERS.BI_TIPO_PRODUCTO (id_tipo_producto)
);

CREATE TABLE TASKS_MANAGERS.BI_HECHO_COMPRA (
    id_tiempo INT NOT NULL,
    id_local INT NOT NULL,
    id_tipo_producto INT NOT NULL,
    cantidad_compras BIGINT NOT NULL,
    unidades BIGINT NULL,
    importe_detalles NUMERIC(38,2) NULL,
    CONSTRAINT PK_BI_HECHO_COMPRA PRIMARY KEY (id_tiempo, id_local, id_tipo_producto),
    CONSTRAINT FK_BI_HECHO_COMPRA_id_tiempo FOREIGN KEY (id_tiempo) REFERENCES TASKS_MANAGERS.BI_TIEMPO (id_tiempo),
    CONSTRAINT FK_BI_HECHO_COMPRA_id_local FOREIGN KEY (id_local) REFERENCES TASKS_MANAGERS.BI_LOCAL (id_local),
    CONSTRAINT FK_BI_HECHO_COMPRA_id_tipo_producto FOREIGN KEY (id_tipo_producto) REFERENCES TASKS_MANAGERS.BI_TIPO_PRODUCTO (id_tipo_producto)
);

CREATE TABLE TASKS_MANAGERS.BI_HECHO_COMPRA_TOTAL (
    id_tiempo INT NOT NULL,
    id_local INT NOT NULL,
    cantidad_compras BIGINT NOT NULL,
    importe NUMERIC(38,2) NULL,
    CONSTRAINT PK_BI_HECHO_COMPRA_TOTAL PRIMARY KEY (id_tiempo, id_local),
    CONSTRAINT FK_BI_HECHO_COMPRA_TOTAL_id_tiempo FOREIGN KEY (id_tiempo) REFERENCES TASKS_MANAGERS.BI_TIEMPO (id_tiempo),
    CONSTRAINT FK_BI_HECHO_COMPRA_TOTAL_id_local FOREIGN KEY (id_local) REFERENCES TASKS_MANAGERS.BI_LOCAL (id_local)
);

CREATE TABLE TASKS_MANAGERS.BI_HECHO_ALQUILER (
    id_tiempo INT NOT NULL,
    id_local INT NOT NULL,
    id_categoria_bicicleta INT NOT NULL,
    cantidad_alquileres BIGINT NOT NULL,
    cantidad_con_duracion BIGINT NOT NULL,
    horas NUMERIC(38,6) NULL,
    CONSTRAINT PK_BI_HECHO_ALQUILER PRIMARY KEY (id_tiempo, id_local, id_categoria_bicicleta),
    CONSTRAINT FK_BI_HECHO_ALQUILER_id_tiempo FOREIGN KEY (id_tiempo) REFERENCES TASKS_MANAGERS.BI_TIEMPO (id_tiempo),
    CONSTRAINT FK_BI_HECHO_ALQUILER_id_local FOREIGN KEY (id_local) REFERENCES TASKS_MANAGERS.BI_LOCAL (id_local),
    CONSTRAINT FK_BI_HECHO_ALQUILER_id_categoria_bicicleta FOREIGN KEY (id_categoria_bicicleta) REFERENCES TASKS_MANAGERS.BI_CATEGORIA_BICICLETA (id_categoria_bicicleta)
);

CREATE TABLE TASKS_MANAGERS.BI_HECHO_REPARACION (
    id_tiempo INT NOT NULL,
    id_local INT NOT NULL,
    cantidad_reparaciones BIGINT NOT NULL,
    cantidad_con_desvio BIGINT NOT NULL,
    dias_desvio NUMERIC(38,6) NULL,
    CONSTRAINT PK_BI_HECHO_REPARACION PRIMARY KEY (id_tiempo, id_local),
    CONSTRAINT FK_BI_HECHO_REPARACION_id_tiempo FOREIGN KEY (id_tiempo) REFERENCES TASKS_MANAGERS.BI_TIEMPO (id_tiempo),
    CONSTRAINT FK_BI_HECHO_REPARACION_id_local FOREIGN KEY (id_local) REFERENCES TASKS_MANAGERS.BI_LOCAL (id_local)
);

CREATE TABLE TASKS_MANAGERS.BI_HECHO_REPUESTO (
    id_tiempo INT NOT NULL,
    id_local INT NOT NULL,
    id_categoria_repuesto INT NOT NULL,
    unidades BIGINT NULL,
    importe NUMERIC(38,2) NULL,
    CONSTRAINT PK_BI_HECHO_REPUESTO PRIMARY KEY (id_tiempo, id_local, id_categoria_repuesto),
    CONSTRAINT FK_BI_HECHO_REPUESTO_id_tiempo FOREIGN KEY (id_tiempo) REFERENCES TASKS_MANAGERS.BI_TIEMPO (id_tiempo),
    CONSTRAINT FK_BI_HECHO_REPUESTO_id_local FOREIGN KEY (id_local) REFERENCES TASKS_MANAGERS.BI_LOCAL (id_local),
    CONSTRAINT FK_BI_HECHO_REPUESTO_id_categoria_repuesto FOREIGN KEY (id_categoria_repuesto) REFERENCES TASKS_MANAGERS.BI_CATEGORIA_REPUESTO (id_categoria_repuesto)
);

CREATE TABLE TASKS_MANAGERS.BI_HECHO_INGRESO_REPARACION (
    id_tiempo INT NOT NULL,
    id_local INT NOT NULL,
    id_tipo_ingreso INT NOT NULL,
    importe NUMERIC(38,2) NULL,
    CONSTRAINT PK_BI_HECHO_INGRESO_REPARACION PRIMARY KEY (id_tiempo, id_local, id_tipo_ingreso),
    CONSTRAINT FK_BI_HECHO_INGRESO_REPARACION_id_tiempo FOREIGN KEY (id_tiempo) REFERENCES TASKS_MANAGERS.BI_TIEMPO (id_tiempo),
    CONSTRAINT FK_BI_HECHO_INGRESO_REPARACION_id_local FOREIGN KEY (id_local) REFERENCES TASKS_MANAGERS.BI_LOCAL (id_local),
    CONSTRAINT FK_BI_HECHO_INGRESO_REPARACION_id_tipo_ingreso FOREIGN KEY (id_tipo_ingreso) REFERENCES TASKS_MANAGERS.BI_TIPO_INGRESO (id_tipo_ingreso)
);

CREATE TABLE TASKS_MANAGERS.BI_HECHO_FACTURACION (
    id_tiempo INT NOT NULL,
    id_local INT NOT NULL,
    id_linea_negocio INT NOT NULL,
    cantidad_operaciones BIGINT NOT NULL,
    importe NUMERIC(38,2) NULL,
    CONSTRAINT PK_BI_HECHO_FACTURACION PRIMARY KEY (id_tiempo, id_local, id_linea_negocio),
    CONSTRAINT FK_BI_HECHO_FACTURACION_id_tiempo FOREIGN KEY (id_tiempo) REFERENCES TASKS_MANAGERS.BI_TIEMPO (id_tiempo),
    CONSTRAINT FK_BI_HECHO_FACTURACION_id_local FOREIGN KEY (id_local) REFERENCES TASKS_MANAGERS.BI_LOCAL (id_local),
    CONSTRAINT FK_BI_HECHO_FACTURACION_id_linea_negocio FOREIGN KEY (id_linea_negocio) REFERENCES TASKS_MANAGERS.BI_LINEA_NEGOCIO (id_linea_negocio)
);

GO

CREATE INDEX IX_BI_HECHO_VENTA_id_local ON TASKS_MANAGERS.BI_HECHO_VENTA (id_local, id_tiempo);

CREATE INDEX IX_BI_HECHO_VENTA_id_rango_etario ON TASKS_MANAGERS.BI_HECHO_VENTA (id_rango_etario, id_tiempo);

CREATE INDEX IX_BI_HECHO_VENTA_id_tipo_producto ON TASKS_MANAGERS.BI_HECHO_VENTA (id_tipo_producto, id_tiempo);

CREATE INDEX IX_BI_HECHO_COMPRA_id_local ON TASKS_MANAGERS.BI_HECHO_COMPRA (id_local, id_tiempo);

CREATE INDEX IX_BI_HECHO_COMPRA_id_tipo_producto ON TASKS_MANAGERS.BI_HECHO_COMPRA (id_tipo_producto, id_tiempo);

CREATE INDEX IX_BI_HECHO_COMPRA_TOTAL_id_local ON TASKS_MANAGERS.BI_HECHO_COMPRA_TOTAL (id_local, id_tiempo);

CREATE INDEX IX_BI_HECHO_ALQUILER_id_local ON TASKS_MANAGERS.BI_HECHO_ALQUILER (id_local, id_tiempo);

CREATE INDEX IX_BI_HECHO_ALQUILER_id_categoria_bicicleta ON TASKS_MANAGERS.BI_HECHO_ALQUILER (id_categoria_bicicleta, id_tiempo);

CREATE INDEX IX_BI_HECHO_REPARACION_id_local ON TASKS_MANAGERS.BI_HECHO_REPARACION (id_local, id_tiempo);

CREATE INDEX IX_BI_HECHO_REPUESTO_id_local ON TASKS_MANAGERS.BI_HECHO_REPUESTO (id_local, id_tiempo);

CREATE INDEX IX_BI_HECHO_REPUESTO_id_categoria_repuesto ON TASKS_MANAGERS.BI_HECHO_REPUESTO (id_categoria_repuesto, id_tiempo);

CREATE INDEX IX_BI_HECHO_INGRESO_REPARACION_id_local ON TASKS_MANAGERS.BI_HECHO_INGRESO_REPARACION (id_local, id_tiempo);

CREATE INDEX IX_BI_HECHO_INGRESO_REPARACION_id_tipo_ingreso ON TASKS_MANAGERS.BI_HECHO_INGRESO_REPARACION (id_tipo_ingreso, id_tiempo);

CREATE INDEX IX_BI_HECHO_FACTURACION_id_local ON TASKS_MANAGERS.BI_HECHO_FACTURACION (id_local, id_tiempo);

CREATE INDEX IX_BI_HECHO_FACTURACION_id_linea_negocio ON TASKS_MANAGERS.BI_HECHO_FACTURACION (id_linea_negocio, id_tiempo);

GO

CREATE PROCEDURE TASKS_MANAGERS.sp_bi_cargar_dimensiones
AS
BEGIN
    SET NOCOUNT ON;
INSERT INTO TASKS_MANAGERS.BI_TIEMPO (id_tiempo,anio,trimestre,mes) VALUES (0,NULL,NULL,NULL);
INSERT INTO TASKS_MANAGERS.BI_TIEMPO (id_tiempo,anio,trimestre,mes)
SELECT YEAR(fecha)*100+MONTH(fecha), YEAR(fecha), DATEPART(QUARTER,fecha), MONTH(fecha)
FROM (
    SELECT fecha_hora AS fecha FROM TASKS_MANAGERS.VENTA
    UNION SELECT fecha FROM TASKS_MANAGERS.COMPRA
    UNION SELECT fecha_inicio FROM TASKS_MANAGERS.ALQUILER
    UNION SELECT fecha_ingreso FROM TASKS_MANAGERS.REPARACION
) AS fechas
WHERE fecha IS NOT NULL
GROUP BY YEAR(fecha), DATEPART(QUARTER,fecha), MONTH(fecha);

INSERT INTO TASKS_MANAGERS.BI_LOCAL (id_local,nombre,direccion,localidad,provincia)
VALUES (0,NULL,NULL,NULL,NULL);
INSERT INTO TASKS_MANAGERS.BI_LOCAL (id_local,nombre,direccion,localidad,provincia)
SELECT l.id_local,l.nombre,l.direccion,lo.nombre,p.nombre
FROM TASKS_MANAGERS.LOCAL AS l
LEFT JOIN TASKS_MANAGERS.LOCALIDAD AS lo ON lo.id_localidad=l.id_localidad
LEFT JOIN TASKS_MANAGERS.PROVINCIA AS p ON p.id_provincia=lo.id_provincia;

INSERT INTO TASKS_MANAGERS.BI_RANGO_ETARIO (id_rango_etario,descripcion,edad_desde,edad_hasta)
VALUES (0,'Sin edad válida',NULL,NULL), (1,'Hasta 25 años inclusive',0,25),
       (2,'De 26 a 35 años',26,35), (3,'De 36 a 50 años',36,50),
       (4,'Mayores de 50 años',51,NULL);

INSERT INTO TASKS_MANAGERS.BI_TIPO_PRODUCTO (id_tipo_producto,tipo_producto)
VALUES (0,'Sin tipo informado');
INSERT INTO TASKS_MANAGERS.BI_TIPO_PRODUCTO (id_tipo_producto,tipo_producto)
SELECT id_tipo_producto,tipo_producto FROM TASKS_MANAGERS.TIPO_PRODUCTO;
INSERT INTO TASKS_MANAGERS.BI_CATEGORIA_BICICLETA (id_categoria_bicicleta,categoria)
VALUES (0,'Sin categoría informada');
INSERT INTO TASKS_MANAGERS.BI_CATEGORIA_BICICLETA (id_categoria_bicicleta,categoria)
SELECT id_categoria_bicicleta,categoria FROM TASKS_MANAGERS.CATEGORIA_BICICLETA;
INSERT INTO TASKS_MANAGERS.BI_CATEGORIA_REPUESTO (id_categoria_repuesto,categoria)
VALUES (0,'Sin categoría informada');
INSERT INTO TASKS_MANAGERS.BI_CATEGORIA_REPUESTO (id_categoria_repuesto,categoria)
SELECT id_categoria_repuesto,categoria FROM TASKS_MANAGERS.CATEGORIA_REPUESTO;
INSERT INTO TASKS_MANAGERS.BI_TIPO_INGRESO (id_tipo_ingreso,tipo_ingreso)
VALUES (1,'Mano de Obra'),(2,'Repuestos');
INSERT INTO TASKS_MANAGERS.BI_LINEA_NEGOCIO (id_linea_negocio,linea_negocio)
VALUES (1,'Ventas'),(2,'Alquileres'),(3,'Reparaciones');
END;

GO

CREATE PROCEDURE TASKS_MANAGERS.sp_bi_cargar_ventas
AS
BEGIN
    SET NOCOUNT ON;
INSERT INTO TASKS_MANAGERS.BI_HECHO_VENTA
    (id_tiempo,id_local,id_rango_etario,id_tipo_producto,cantidad_ventas,unidades,importe)
SELECT COALESCE(YEAR(v.fecha_hora) * 100 + MONTH(v.fecha_hora),0), COALESCE(v.id_local,0), rango.id_rango_etario,
       COALESCE(p.id_tipo_producto,0), COUNT_BIG(DISTINCT v.nro_venta),
       CASE WHEN SUM(CASE WHEN CONVERT(BIGINT,d.cantidad) IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(CONVERT(BIGINT,d.cantidad),0)) END,
       CASE WHEN SUM(CASE WHEN d.subtotal IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(d.subtotal,0)) END
FROM TASKS_MANAGERS.VENTA AS v
JOIN TASKS_MANAGERS.DETALLE_VENTA AS d ON d.nro_venta=v.nro_venta
LEFT JOIN TASKS_MANAGERS.PRODUCTO AS p ON p.cod_producto=d.cod_producto
LEFT JOIN TASKS_MANAGERS.CLIENTE AS c ON c.id_cliente=v.id_cliente
CROSS APPLY (SELECT DATEDIFF(YEAR,c.fecha_nacimiento,v.fecha_hora)
    - CASE WHEN DATEADD(YEAR,DATEDIFF(YEAR,c.fecha_nacimiento,v.fecha_hora),CONVERT(DATE,c.fecha_nacimiento))
                > CONVERT(DATE,v.fecha_hora) THEN 1 ELSE 0 END AS edad) AS e
CROSS APPLY (SELECT CASE
    WHEN c.fecha_nacimiento IS NULL OR v.fecha_hora IS NULL
      OR CONVERT(DATE,c.fecha_nacimiento)>CONVERT(DATE,v.fecha_hora) THEN 0
    WHEN e.edad<=25 THEN 1 WHEN e.edad<=35 THEN 2 WHEN e.edad<=50 THEN 3 ELSE 4 END AS id_rango_etario) AS rango
GROUP BY COALESCE(YEAR(v.fecha_hora) * 100 + MONTH(v.fecha_hora),0),COALESCE(v.id_local,0),rango.id_rango_etario,COALESCE(p.id_tipo_producto,0);
END;

GO

CREATE PROCEDURE TASKS_MANAGERS.sp_bi_cargar_compras
AS
BEGIN
    SET NOCOUNT ON;
INSERT INTO TASKS_MANAGERS.BI_HECHO_COMPRA
    (id_tiempo,id_local,id_tipo_producto,cantidad_compras,unidades,importe_detalles)
SELECT COALESCE(YEAR(c.fecha) * 100 + MONTH(c.fecha),0),COALESCE(c.id_local,0),COALESCE(p.id_tipo_producto,0),
       COUNT_BIG(DISTINCT c.nro_compra),CASE WHEN SUM(CASE WHEN CONVERT(BIGINT,d.cantidad) IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(CONVERT(BIGINT,d.cantidad),0)) END,
       CASE WHEN SUM(CASE WHEN d.subtotal IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(d.subtotal,0)) END
FROM TASKS_MANAGERS.COMPRA AS c
JOIN TASKS_MANAGERS.DETALLE_COMPRA AS d ON d.nro_compra=c.nro_compra
LEFT JOIN TASKS_MANAGERS.PRODUCTO AS p ON p.cod_producto=d.cod_producto
GROUP BY COALESCE(YEAR(c.fecha) * 100 + MONTH(c.fecha),0),COALESCE(c.id_local,0),COALESCE(p.id_tipo_producto,0);

INSERT INTO TASKS_MANAGERS.BI_HECHO_COMPRA_TOTAL (id_tiempo,id_local,cantidad_compras,importe)
SELECT COALESCE(YEAR(c.fecha) * 100 + MONTH(c.fecha),0),COALESCE(c.id_local,0),COUNT_BIG(*),CASE WHEN SUM(CASE WHEN c.total IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(c.total,0)) END
FROM TASKS_MANAGERS.COMPRA AS c
GROUP BY COALESCE(YEAR(c.fecha) * 100 + MONTH(c.fecha),0),COALESCE(c.id_local,0);
END;

GO

CREATE PROCEDURE TASKS_MANAGERS.sp_bi_cargar_alquileres
AS
BEGIN
    SET NOCOUNT ON;
INSERT INTO TASKS_MANAGERS.BI_HECHO_ALQUILER
    (id_tiempo,id_local,id_categoria_bicicleta,cantidad_alquileres,cantidad_con_duracion,horas)
SELECT COALESCE(YEAR(a.fecha_inicio) * 100 + MONTH(a.fecha_inicio),0),COALESCE(a.id_local,0),COALESCE(m.id_categoria_bicicleta,0),
       COUNT_BIG(*),SUM(CONVERT(BIGINT,CASE WHEN dur.horas IS NOT NULL THEN 1 ELSE 0 END)),
       CASE WHEN SUM(CASE WHEN dur.horas IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(dur.horas,0)) END
FROM TASKS_MANAGERS.ALQUILER AS a
LEFT JOIN TASKS_MANAGERS.BICICLETA_ALQUILER AS b ON b.nro_serie=a.nro_serie
LEFT JOIN TASKS_MANAGERS.MODELO_BICICLETA AS m ON m.id_modelo_bicicleta=b.id_modelo_bicicleta
CROSS APPLY (SELECT CASE WHEN a.fecha_devolucion_real>=a.fecha_inicio
    THEN CONVERT(NUMERIC(28,6),DATEDIFF_BIG(MICROSECOND,a.fecha_inicio,a.fecha_devolucion_real))/3600000000
    END AS horas) AS dur
GROUP BY COALESCE(YEAR(a.fecha_inicio) * 100 + MONTH(a.fecha_inicio),0),COALESCE(a.id_local,0),COALESCE(m.id_categoria_bicicleta,0);
END;

GO

CREATE PROCEDURE TASKS_MANAGERS.sp_bi_cargar_reparaciones
AS
BEGIN
    SET NOCOUNT ON;
INSERT INTO TASKS_MANAGERS.BI_HECHO_REPARACION
    (id_tiempo,id_local,cantidad_reparaciones,cantidad_con_desvio,dias_desvio)
SELECT COALESCE(YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso),0),COALESCE(r.id_local,0),COUNT_BIG(*),
       SUM(CONVERT(BIGINT,CASE WHEN desvio.dias IS NOT NULL THEN 1 ELSE 0 END)),
       CASE WHEN SUM(CASE WHEN desvio.dias IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(desvio.dias,0)) END
FROM TASKS_MANAGERS.REPARACION AS r
CROSS APPLY (SELECT CASE WHEN r.fecha_entrega_estimada IS NOT NULL AND r.fecha_entrega_real IS NOT NULL
    THEN CONVERT(NUMERIC(28,6),DATEDIFF_BIG(MICROSECOND,r.fecha_entrega_estimada,r.fecha_entrega_real))/86400000000
    END AS dias) AS desvio
GROUP BY COALESCE(YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso),0),COALESCE(r.id_local,0);

INSERT INTO TASKS_MANAGERS.BI_HECHO_INGRESO_REPARACION (id_tiempo,id_local,id_tipo_ingreso,importe)
SELECT COALESCE(YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso),0),COALESCE(r.id_local,0),ing.id_tipo_ingreso,CASE WHEN SUM(CASE WHEN ing.importe IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(ing.importe,0)) END
FROM TASKS_MANAGERS.REPARACION AS r
CROSS APPLY (VALUES (1,r.precio_mano_obra),(2,r.precio_repuestos)) AS ing(id_tipo_ingreso,importe)
GROUP BY COALESCE(YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso),0),COALESCE(r.id_local,0),ing.id_tipo_ingreso;

INSERT INTO TASKS_MANAGERS.BI_HECHO_REPUESTO (id_tiempo,id_local,id_categoria_repuesto,unidades,importe)
SELECT COALESCE(YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso),0),COALESCE(r.id_local,0),COALESCE(p.id_categoria_repuesto,0),
       CASE WHEN SUM(CASE WHEN CONVERT(BIGINT,d.cantidad) IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(CONVERT(BIGINT,d.cantidad),0)) END,CASE WHEN SUM(CASE WHEN d.subtotal IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(d.subtotal,0)) END
FROM TASKS_MANAGERS.DETALLE_REPARACION AS d
JOIN TASKS_MANAGERS.REPARACION AS r ON r.nro_reparacion=d.nro_reparacion
LEFT JOIN TASKS_MANAGERS.REPUESTO AS p ON p.cod_repuesto=d.cod_repuesto
GROUP BY COALESCE(YEAR(r.fecha_ingreso) * 100 + MONTH(r.fecha_ingreso),0),COALESCE(r.id_local,0),COALESCE(p.id_categoria_repuesto,0);
END;

GO

CREATE PROCEDURE TASKS_MANAGERS.sp_bi_cargar_facturacion
AS
BEGIN
    SET NOCOUNT ON;
INSERT INTO TASKS_MANAGERS.BI_HECHO_FACTURACION (id_tiempo,id_local,id_linea_negocio,cantidad_operaciones,importe)
SELECT COALESCE(YEAR(fecha_hora) * 100 + MONTH(fecha_hora),0),COALESCE(id_local,0),1,COUNT_BIG(*),CASE WHEN SUM(CASE WHEN total IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(total,0)) END
FROM TASKS_MANAGERS.VENTA
GROUP BY COALESCE(YEAR(fecha_hora) * 100 + MONTH(fecha_hora),0),COALESCE(id_local,0)
UNION ALL
SELECT COALESCE(YEAR(fecha_inicio) * 100 + MONTH(fecha_inicio),0),COALESCE(id_local,0),2,COUNT_BIG(*),CASE WHEN SUM(CASE WHEN importe_total IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(importe_total,0)) END
FROM TASKS_MANAGERS.ALQUILER
GROUP BY COALESCE(YEAR(fecha_inicio) * 100 + MONTH(fecha_inicio),0),COALESCE(id_local,0)
UNION ALL
SELECT COALESCE(YEAR(fecha_ingreso) * 100 + MONTH(fecha_ingreso),0),COALESCE(id_local,0),3,COUNT_BIG(*),CASE WHEN SUM(CASE WHEN precio_total IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(precio_total,0)) END
FROM TASKS_MANAGERS.REPARACION
GROUP BY COALESCE(YEAR(fecha_ingreso) * 100 + MONTH(fecha_ingreso),0),COALESCE(id_local,0);
END;

GO

CREATE PROCEDURE TASKS_MANAGERS.sp_bi_cargar_datos
AS
BEGIN
    SET NOCOUNT ON;
IF EXISTS (SELECT 1 FROM TASKS_MANAGERS.BI_TIEMPO)
    THROW 51102, 'La carga BI requiere tablas vacías; ejecutar el script BI completo para reconstruirlo.', 1;
EXEC TASKS_MANAGERS.sp_bi_cargar_dimensiones;
EXEC TASKS_MANAGERS.sp_bi_cargar_ventas;
EXEC TASKS_MANAGERS.sp_bi_cargar_compras;
EXEC TASKS_MANAGERS.sp_bi_cargar_alquileres;
EXEC TASKS_MANAGERS.sp_bi_cargar_reparaciones;
EXEC TASKS_MANAGERS.sp_bi_cargar_facturacion;
END;

GO

CREATE VIEW TASKS_MANAGERS.BI_V01_FACTURACION_VENTAS_MENSUAL
AS
SELECT t.anio,t.mes,l.id_local,l.nombre AS local,f.importe AS facturacion_ventas
FROM TASKS_MANAGERS.BI_HECHO_FACTURACION AS f
JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
JOIN TASKS_MANAGERS.BI_LOCAL AS l ON l.id_local=f.id_local
WHERE f.id_linea_negocio=1 AND t.id_tiempo<>0;

GO

CREATE VIEW TASKS_MANAGERS.BI_V02_TICKET_PROMEDIO
AS
SELECT t.anio,t.mes,p.id_tipo_producto,p.tipo_producto,r.id_rango_etario,r.descripcion AS rango_etario,
       SUM(f.cantidad_ventas) AS cantidad_ventas,CASE WHEN SUM(CASE WHEN f.importe IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(f.importe,0)) END AS importe_ventas,
       CONVERT(NUMERIC(38,2),(CASE WHEN SUM(CASE WHEN f.importe IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(f.importe,0)) END)/NULLIF(SUM(f.cantidad_ventas),0)) AS ticket_promedio
FROM TASKS_MANAGERS.BI_HECHO_VENTA AS f
JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
JOIN TASKS_MANAGERS.BI_TIPO_PRODUCTO AS p ON p.id_tipo_producto=f.id_tipo_producto
JOIN TASKS_MANAGERS.BI_RANGO_ETARIO AS r ON r.id_rango_etario=f.id_rango_etario
WHERE t.id_tiempo<>0 AND p.tipo_producto IN ('Bicicleta','Accesorio')
GROUP BY t.anio,t.mes,p.id_tipo_producto,p.tipo_producto,r.id_rango_etario,r.descripcion;

GO

CREATE VIEW TASKS_MANAGERS.BI_V03_PORCENTAJE_VENTAS_TIPO
AS
WITH importes AS (
    SELECT t.anio,t.trimestre,l.id_local,l.nombre AS local,p.id_tipo_producto,p.tipo_producto,
           CASE WHEN SUM(CASE WHEN f.importe IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(f.importe,0)) END AS importe_ventas
    FROM TASKS_MANAGERS.BI_HECHO_VENTA AS f
    JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
    JOIN TASKS_MANAGERS.BI_LOCAL AS l ON l.id_local=f.id_local
    JOIN TASKS_MANAGERS.BI_TIPO_PRODUCTO AS p ON p.id_tipo_producto=f.id_tipo_producto
    WHERE t.id_tiempo<>0 AND p.tipo_producto IN ('Bicicleta','Accesorio')
    GROUP BY t.anio,t.trimestre,l.id_local,l.nombre,p.id_tipo_producto,p.tipo_producto
)
SELECT anio,trimestre,id_local,local,id_tipo_producto,tipo_producto,importe_ventas,
       CONVERT(NUMERIC(18,4),CONVERT(NUMERIC(28,6),importe_ventas)
         /NULLIF(SUM(COALESCE(importe_ventas,0)) OVER (PARTITION BY anio,trimestre,id_local),0)*100) AS porcentaje_ventas
FROM importes;

GO

CREATE VIEW TASKS_MANAGERS.BI_V04_HORAS_ALQUILER
AS
SELECT t.anio,t.mes,l.id_local,l.nombre AS local,SUM(f.cantidad_con_duracion) AS alquileres_con_duracion,
       CONVERT(NUMERIC(28,6),SUM(COALESCE(f.horas,0))/NULLIF(SUM(f.cantidad_con_duracion),0)) AS promedio_horas
FROM TASKS_MANAGERS.BI_HECHO_ALQUILER AS f
JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
JOIN TASKS_MANAGERS.BI_LOCAL AS l ON l.id_local=f.id_local
WHERE t.id_tiempo<>0
GROUP BY t.anio,t.mes,l.id_local,l.nombre;

GO

CREATE VIEW TASKS_MANAGERS.BI_V05_TOP_CATEGORIAS_ALQUILER
AS
WITH cantidades AS (
    SELECT t.anio,c.id_categoria_bicicleta,c.categoria,SUM(f.cantidad_alquileres) AS cantidad_alquileres
    FROM TASKS_MANAGERS.BI_HECHO_ALQUILER AS f
    JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
    JOIN TASKS_MANAGERS.BI_CATEGORIA_BICICLETA AS c ON c.id_categoria_bicicleta=f.id_categoria_bicicleta
    WHERE t.id_tiempo<>0 AND c.id_categoria_bicicleta<>0
    GROUP BY t.anio,c.id_categoria_bicicleta,c.categoria
), posiciones AS (
    SELECT anio,id_categoria_bicicleta,categoria,cantidad_alquileres,
           ROW_NUMBER() OVER (PARTITION BY anio ORDER BY cantidad_alquileres DESC,id_categoria_bicicleta) AS puesto
    FROM cantidades
)
SELECT anio,puesto,id_categoria_bicicleta,categoria,cantidad_alquileres FROM posiciones WHERE puesto<=5;

GO

CREATE VIEW TASKS_MANAGERS.BI_V06_DESVIO_REPARACIONES
AS
SELECT t.anio,t.trimestre,l.id_local,l.nombre AS local,
       SUM(f.cantidad_con_desvio) AS reparaciones_con_desvio,
       CONVERT(NUMERIC(28,6),SUM(COALESCE(f.dias_desvio,0))/NULLIF(SUM(f.cantidad_con_desvio),0)) AS desvio_promedio_dias
FROM TASKS_MANAGERS.BI_HECHO_REPARACION AS f
JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
JOIN TASKS_MANAGERS.BI_LOCAL AS l ON l.id_local=f.id_local
WHERE t.id_tiempo<>0
GROUP BY t.anio,t.trimestre,l.id_local,l.nombre;

GO

CREATE VIEW TASKS_MANAGERS.BI_V07_RANKING_REPUESTOS
AS
WITH cantidades AS (
    SELECT t.anio,t.mes,c.id_categoria_repuesto,c.categoria,CASE WHEN SUM(CASE WHEN f.unidades IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(f.unidades,0)) END AS unidades_utilizadas
    FROM TASKS_MANAGERS.BI_HECHO_REPUESTO AS f
    JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
    JOIN TASKS_MANAGERS.BI_CATEGORIA_REPUESTO AS c ON c.id_categoria_repuesto=f.id_categoria_repuesto
    WHERE t.id_tiempo<>0 AND c.id_categoria_repuesto<>0
    GROUP BY t.anio,t.mes,c.id_categoria_repuesto,c.categoria
)
SELECT anio,mes,id_categoria_repuesto,categoria,unidades_utilizadas,
       DENSE_RANK() OVER (PARTITION BY anio,mes ORDER BY unidades_utilizadas DESC) AS puesto
FROM cantidades WHERE unidades_utilizadas IS NOT NULL;

GO

CREATE VIEW TASKS_MANAGERS.BI_V08_PORCENTAJE_INGRESOS_REPARACION
AS
WITH importes AS (
    SELECT t.anio,t.trimestre,i.id_tipo_ingreso,i.tipo_ingreso,CASE WHEN SUM(CASE WHEN f.importe IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(f.importe,0)) END AS facturacion
    FROM TASKS_MANAGERS.BI_HECHO_INGRESO_REPARACION AS f
    JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
    JOIN TASKS_MANAGERS.BI_TIPO_INGRESO AS i ON i.id_tipo_ingreso=f.id_tipo_ingreso
    WHERE t.id_tiempo<>0
    GROUP BY t.anio,t.trimestre,i.id_tipo_ingreso,i.tipo_ingreso
)
SELECT anio,trimestre,id_tipo_ingreso,tipo_ingreso,facturacion,
       CONVERT(NUMERIC(18,4),CONVERT(NUMERIC(28,6),facturacion)
         /NULLIF(SUM(COALESCE(facturacion,0)) OVER (PARTITION BY anio,trimestre),0)*100) AS porcentaje_facturacion
FROM importes;

GO

CREATE VIEW TASKS_MANAGERS.BI_V09_UNIDADES_COMPRADAS
AS
SELECT t.anio,t.trimestre,p.id_tipo_producto,p.tipo_producto,SUM(f.cantidad_compras) AS cantidad_compras,
       CASE WHEN SUM(CASE WHEN f.unidades IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(f.unidades,0)) END AS unidades_compradas,
       CONVERT(NUMERIC(28,6),CONVERT(NUMERIC(28,6),CASE WHEN SUM(CASE WHEN f.unidades IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(f.unidades,0)) END)
         /NULLIF(SUM(f.cantidad_compras),0)) AS promedio_unidades_por_compra
FROM TASKS_MANAGERS.BI_HECHO_COMPRA AS f
JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
JOIN TASKS_MANAGERS.BI_TIPO_PRODUCTO AS p ON p.id_tipo_producto=f.id_tipo_producto
WHERE t.id_tiempo<>0 AND p.tipo_producto IN ('Bicicleta','Accesorio')
GROUP BY t.anio,t.trimestre,p.id_tipo_producto,p.tipo_producto;

GO

CREATE VIEW TASKS_MANAGERS.BI_V10_COMPRAS_MENSUALES
AS
SELECT t.anio,t.mes,l.id_local,l.nombre AS local,f.cantidad_compras,f.importe AS importe_compras
FROM TASKS_MANAGERS.BI_HECHO_COMPRA_TOTAL AS f
JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
JOIN TASKS_MANAGERS.BI_LOCAL AS l ON l.id_local=f.id_local
WHERE t.id_tiempo<>0;

GO

CREATE VIEW TASKS_MANAGERS.BI_V11_FACTURACION_NEGOCIO
AS
SELECT t.anio,t.mes,l.id_local,l.nombre AS local,
       SUM(CASE WHEN f.id_linea_negocio=1 THEN COALESCE(f.importe,0) ELSE 0 END) AS facturacion_ventas,
       SUM(CASE WHEN f.id_linea_negocio=2 THEN COALESCE(f.importe,0) ELSE 0 END) AS facturacion_alquileres,
       SUM(CASE WHEN f.id_linea_negocio=3 THEN COALESCE(f.importe,0) ELSE 0 END) AS facturacion_reparaciones,
       CASE WHEN SUM(CASE WHEN f.importe IS NOT NULL THEN CONVERT(BIGINT,1) ELSE CONVERT(BIGINT,0) END) = 0 THEN NULL ELSE SUM(COALESCE(f.importe,0)) END AS facturacion_total
FROM TASKS_MANAGERS.BI_HECHO_FACTURACION AS f
JOIN TASKS_MANAGERS.BI_TIEMPO AS t ON t.id_tiempo=f.id_tiempo
JOIN TASKS_MANAGERS.BI_LOCAL AS l ON l.id_local=f.id_local
WHERE t.id_tiempo<>0
GROUP BY t.anio,t.mes,l.id_local,l.nombre;

GO

BEGIN TRY
    BEGIN TRANSACTION;
    EXEC TASKS_MANAGERS.sp_bi_cargar_datos;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

GO

SELECT 'BI_TIEMPO' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_TIEMPO
UNION ALL
SELECT 'BI_LOCAL' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_LOCAL
UNION ALL
SELECT 'BI_RANGO_ETARIO' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_RANGO_ETARIO
UNION ALL
SELECT 'BI_TIPO_PRODUCTO' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_TIPO_PRODUCTO
UNION ALL
SELECT 'BI_CATEGORIA_BICICLETA' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_CATEGORIA_BICICLETA
UNION ALL
SELECT 'BI_CATEGORIA_REPUESTO' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_CATEGORIA_REPUESTO
UNION ALL
SELECT 'BI_TIPO_INGRESO' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_TIPO_INGRESO
UNION ALL
SELECT 'BI_LINEA_NEGOCIO' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_LINEA_NEGOCIO
UNION ALL
SELECT 'BI_HECHO_VENTA' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_HECHO_VENTA
UNION ALL
SELECT 'BI_HECHO_COMPRA' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_HECHO_COMPRA
UNION ALL
SELECT 'BI_HECHO_COMPRA_TOTAL' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_HECHO_COMPRA_TOTAL
UNION ALL
SELECT 'BI_HECHO_ALQUILER' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_HECHO_ALQUILER
UNION ALL
SELECT 'BI_HECHO_REPARACION' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_HECHO_REPARACION
UNION ALL
SELECT 'BI_HECHO_REPUESTO' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_HECHO_REPUESTO
UNION ALL
SELECT 'BI_HECHO_INGRESO_REPARACION' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_HECHO_INGRESO_REPARACION
UNION ALL
SELECT 'BI_HECHO_FACTURACION' AS tabla,COUNT_BIG(*) AS filas FROM TASKS_MANAGERS.BI_HECHO_FACTURACION;
