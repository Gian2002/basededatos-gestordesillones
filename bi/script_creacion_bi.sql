-- -------------- --
-- USO DE ESQUEMA --
-- -------------- --

USE [GD1C2025];
GO


-- --------------------- --
-- PROCEDURES AUXILIARES --
-- --------------------- --

IF OBJECT_ID('DROP_TABLE_GROUP.BI_borrar_fks') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_borrar_fks
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_borrar_fks AS
BEGIN
    DECLARE @query nvarchar(255) 
    DECLARE query_cursor CURSOR FOR 
    SELECT 'ALTER TABLE ' 
        + object_schema_name(k.parent_object_id) 
        + '.[' + Object_name(k.parent_object_id) 
        + '] DROP CONSTRAINT ' + k.NAME query 
    FROM sys.foreign_keys k
    WHERE Object_name(k.parent_object_id) LIKE 'BI_%'

    OPEN query_cursor 
    FETCH NEXT FROM query_cursor INTO @query 
    WHILE @@FETCH_STATUS = 0 
    BEGIN 
        EXEC sp_executesql @query 
        FETCH NEXT FROM query_cursor INTO @query 
    END

    CLOSE query_cursor 
    DEALLOCATE query_cursor 
END
GO 

IF OBJECT_ID('DROP_TABLE_GROUP.BI_borrar_tablas') IS NOT NULL 
  DROP PROCEDURE DROP_TABLE_GROUP.BI_borrar_tablas
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_borrar_tablas AS
BEGIN
    DECLARE @query nvarchar(255) 
    DECLARE query_cursor CURSOR FOR  
        SELECT 'DROP TABLE DROP_TABLE_GROUP.' + name
        FROM  sys.tables 
        WHERE schema_id = (
            SELECT schema_id 
            FROM sys.schemas
            WHERE name = 'DROP_TABLE_GROUP'
        ) AND name LIKE 'BI_%'
    
    OPEN query_cursor 
    FETCH NEXT FROM query_cursor INTO @query 
    WHILE @@FETCH_STATUS = 0 
    BEGIN 
        EXEC sp_executesql @query 
        FETCH NEXT FROM query_cursor INTO @query 
    END 

    CLOSE query_cursor 
    DEALLOCATE query_cursor
END
GO 

IF OBJECT_ID('DROP_TABLE_GROUP.BI_borrar_procedimientos') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_borrar_procedimientos
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_borrar_procedimientos AS
BEGIN
    DECLARE @query nvarchar(255) 
    DECLARE query_cursor CURSOR FOR  
        SELECT 'DROP PROCEDURE DROP_TABLE_GROUP.' + name
        FROM  sys.procedures 
        WHERE schema_id = (SELECT schema_id FROM sys.schemas WHERE name = 'DROP_TABLE_GROUP') AND name LIKE 'bi_migrar_%'
    
    OPEN query_cursor 
    FETCH NEXT FROM query_cursor INTO @query 
    WHILE @@FETCH_STATUS = 0 
    BEGIN 
        EXEC sp_executesql @query 
        FETCH NEXT FROM query_cursor INTO @query 
    END 

    CLOSE query_cursor 
    DEALLOCATE query_cursor 
END
GO 


-- --------------------------------------- --
-- ELIMINACION DE TABLAS, FKS Y PROCEDURES --
-- --------------------------------------- --

EXEC DROP_TABLE_GROUP.BI_borrar_fks;
EXEC DROP_TABLE_GROUP.BI_borrar_tablas;
EXEC DROP_TABLE_GROUP.BI_borrar_procedimientos;

GO


-- ------------------ --
-- CREACION DE TABLAS --
-- ------------------ --

-- Dimensiones

CREATE TABLE DROP_TABLE_GROUP.BI_tiempo (
    tiempo_id INT IDENTITY(1,1), 
    tiempo_anio INT NOT NULL,
    tiempo_cuatrimestre INT NOT NULL,
    tiempo_mes INT NOT NULL,
    CONSTRAINT CHK_TiempoCuatrimestre CHECK (tiempo_cuatrimestre between 1 AND 4),
    CONSTRAINT CHK_TiempoMes CHECK (tiempo_mes between 1 AND 12)
);

CREATE TABLE DROP_TABLE_GROUP.BI_ubicacion (
    ubicacion_id BIGINT IDENTITY(1,1),
    ubicacion_localidad_nombre NVARCHAR(255) NOT NULL,
    ubicacion_provincia_nombre NVARCHAR(255) NOT NULL
);

CREATE TABLE DROP_TABLE_GROUP.BI_sucursal (
    sucursal_id BIGINT IDENTITY(1,1),
    sucursal_direccion NVARCHAR(255) NOT NULL
);

CREATE TABLE DROP_TABLE_GROUP.BI_tipo_material (
    tipo_material_id BIGINT IDENTITY(1,1),
    tipo_material_nombre NVARCHAR(255) NOT NULL
);

CREATE TABLE DROP_TABLE_GROUP.BI_rango_etario (
    rango_etario_id INT IDENTITY(1, 1),
    rango_etario_descripcion NVARCHAR(16) NOT NULL,
	CONSTRAINT CHK_rango_etario_descripcion CHECK (rango_etario_descripcion IN ('JUVENTUD', 'ADULTEZ_TEMPRANA', 'ADULTEZ_MEDIA', 'ADULTEZ_AVANZADA'))
);

CREATE TABLE DROP_TABLE_GROUP.BI_estado_pedido (
    estado_pedido_id BIGINT NOT NULL,
    estado_pedido_estado NVARCHAR(255) NOT NULL
);

CREATE TABLE DROP_TABLE_GROUP.BI_turno (
    turno_id INT IDENTITY(1,1),
	turno_descripcion NVARCHAR(255) NOT NULL,
	turno_hora_inicio INT NOT NULL,
	turno_hora_fin INT NOT NULL
);

CREATE TABLE DROP_TABLE_GROUP.BI_modelo (
    modelo_id BIGINT IDENTITY(1,1),
	modelo_nombre NVARCHAR(255) NOT NULL
);



/*
-- ¿Será mas correcto con tablas separadas?

CREATE TABLE DROP_TABLE_GROUP.BI_localidad (
    localidad_id BIGINT IDENTITY(1,1),
    localidad_nombre NVARCHAR(255) NOT NULL
);

CREATE TABLE DROP_TABLE_GROUP.BI_provincia (
    provincia_id BIGINT NOT NULL,
    provincia_nombre NVARCHAR(255) NOT NULL
);
*/

-- Hechos

-- Envios

CREATE TABLE DROP_TABLE_GROUP.BI_hecho_envios (
    hecho_envios_tiempo_id INT NOT NULL,
    hecho_envios_ubicacion_cliente_id BIGINT NOT NULL,
    hecho_envios_cantidad DECIMAL(18, 0) NOT NULL,
    hecho_envios_cantidad_cumplidos DECIMAL(18, 0) NOT NULL,
    hecho_envios_costo_total DECIMAL(18, 2) NOT NULL
    );

--Ventas

CREATE TABLE DROP_TABLE_GROUP.BI_hecho_ventas (
    hecho_ventas_ubicacion_sucursal_id BIGINT NOT NULL,
    hecho_ventas_tiempo_id INT NOT NULL,
    hecho_ventas_rango_etario_cliente_id INT NOT NULL,
    hecho_ventas_modelo_id BIGINT NOT NULL,
    hecho_ventas_cantidad DECIMAL(18, 2) NOT NULL,
	hecho_ventas_facturacion_total DECIMAL(18, 2) NOT NULL
    );

-- Compras

CREATE TABLE DROP_TABLE_GROUP.BI_hecho_compras (
    hecho_compras_sucursal_id BIGINT NOT NULL,
    hecho_compras_tiempo_id INT NOT NULL,
	hecho_compras_material_id BIGINT NOT NULL,
	hecho_compras_importe_total DECIMAL(18,2) NOT NULL,
    hecho_compras_cantidad INT NOT NULL
    );

-- Pedidos

CREATE TABLE DROP_TABLE_GROUP.BI_hecho_pedidos (
    hecho_pedidos_sucursal_id BIGINT NOT NULL,
    hecho_pedidos_tiempo_id INT NOT NULL,
	hecho_pedidos_turno_id INT NOT NULL,
	hecho_pedidos_estado_pedido_id BIGINT NOT NULL,
    hecho_pedidos_cantidad DECIMAL(18,2) NOT NULL,
	hecho_pedidos_tiempo_fabricacion_total DECIMAL(18,2) NOT NULL,
	hecho_pedidos_cantidad_facturados DECIMAL(18,2) NOT NULL
    );

-- ------------------------ --
-- CREACION DE PRIMARY KEYS --
-- ------------------------ --

-- Dimensiones

ALTER TABLE DROP_TABLE_GROUP.BI_tiempo
ADD CONSTRAINT PK_BI_Tiempo PRIMARY KEY (tiempo_id);

ALTER TABLE DROP_TABLE_GROUP.BI_ubicacion
ADD CONSTRAINT PK_BI_Ubicacion PRIMARY KEY (ubicacion_id);

ALTER TABLE DROP_TABLE_GROUP.BI_sucursal
ADD CONSTRAINT PK_BI_Sucursal PRIMARY KEY (sucursal_id);

ALTER TABLE DROP_TABLE_GROUP.BI_tipo_material
ADD CONSTRAINT PK_BI_Tipo_Material PRIMARY KEY (tipo_material_id);

ALTER TABLE DROP_TABLE_GROUP.BI_rango_etario
ADD CONSTRAINT PK_BI_Rango_Etario PRIMARY KEY (rango_etario_id);

ALTER TABLE DROP_TABLE_GROUP.BI_estado_pedido
ADD CONSTRAINT PK_BI_Estado_Pedido PRIMARY KEY (estado_pedido_id);

ALTER TABLE DROP_TABLE_GROUP.BI_turno
ADD CONSTRAINT PK_BI_Turno PRIMARY KEY (turno_id);

ALTER TABLE DROP_TABLE_GROUP.BI_modelo
ADD CONSTRAINT PK_BI_Modelo PRIMARY KEY (modelo_id);

/*
ALTER TABLE DROP_TABLE_GROUP.BI_localidad
ADD CONSTRAINT PK_BI_Localidad PRIMARY KEY (localidad_id);

ALTER TABLE DROP_TABLE_GROUP.BI_provincia
ADD CONSTRAINT PK_BI_Provincia PRIMARY KEY (provincia_id);
*/
-- Hechos

-- Envios

ALTER TABLE DROP_TABLE_GROUP.BI_hecho_envios
ADD CONSTRAINT PK_BI_HechoEnvios PRIMARY KEY (hecho_envios_tiempo_id, hecho_envios_ubicacion_cliente_id);

-- Ventas

ALTER TABLE DROP_TABLE_GROUP.BI_hecho_ventas
ADD CONSTRAINT PK_BI_HechoVentas PRIMARY KEY   (hecho_ventas_ubicacion_sucursal_id, hecho_ventas_tiempo_id,
												hecho_ventas_rango_etario_cliente_id,
												hecho_ventas_modelo_id);

-- Compras

ALTER TABLE DROP_TABLE_GROUP.BI_hecho_compras
ADD CONSTRAINT PK_BI_HechoCompras PRIMARY KEY  (hecho_compras_sucursal_id,
												hecho_compras_tiempo_id,
												hecho_compras_material_id);

-- Pedidos

ALTER TABLE DROP_TABLE_GROUP.BI_hecho_pedidos
ADD CONSTRAINT PK_BI_HechoPedidos PRIMARY KEY  (hecho_pedidos_sucursal_id,
												hecho_pedidos_tiempo_id,
												hecho_pedidos_turno_id,
												hecho_pedidos_estado_pedido_id);

-- ------------------------ --
-- CREACION DE FOREIGN KEYS
-- ------------------------ --

-- Envios

ALTER TABLE DROP_TABLE_GROUP.BI_hecho_envios
ADD CONSTRAINT FK_BI_HechoEnvios_Tiempo FOREIGN KEY (hecho_envios_tiempo_id) 
							REFERENCES DROP_TABLE_GROUP.BI_tiempo(tiempo_id),
    CONSTRAINT FK_BI_HechoEnvios_UbicacionCliente FOREIGN KEY (hecho_envios_ubicacion_cliente_id) 
							REFERENCES DROP_TABLE_GROUP.BI_ubicacion(ubicacion_id);

-- Ventas

ALTER TABLE DROP_TABLE_GROUP.BI_hecho_ventas
ADD CONSTRAINT FK_BI_HechoVentas_UbicacionSucursal FOREIGN KEY (hecho_ventas_ubicacion_sucursal_id)
							REFERENCES DROP_TABLE_GROUP.BI_ubicacion(ubicacion_id),
	CONSTRAINT FK_BI_HechoVentas_Tiempo	FOREIGN KEY (hecho_ventas_tiempo_id) 
							REFERENCES DROP_TABLE_GROUP.BI_tiempo(tiempo_id),
    CONSTRAINT FK_BI_HechoVentas_RangoEtario FOREIGN KEY (hecho_ventas_rango_etario_cliente_id) 
							REFERENCES DROP_TABLE_GROUP.BI_rango_etario(rango_etario_id),
    CONSTRAINT FK_BI_HechoVentas_Modelo FOREIGN KEY (hecho_ventas_modelo_id) 
							REFERENCES DROP_TABLE_GROUP.BI_modelo(modelo_id);

-- Compras

ALTER TABLE DROP_TABLE_GROUP.BI_hecho_compras
ADD CONSTRAINT FK_BI_HechoCompras_Sucursal FOREIGN KEY (hecho_compras_sucursal_id)
							REFERENCES DROP_TABLE_GROUP.BI_sucursal(sucursal_id),
	CONSTRAINT FK_BI_HechoCompras_Tiempo FOREIGN KEY (hecho_compras_tiempo_id) 
							REFERENCES DROP_TABLE_GROUP.BI_tiempo(tiempo_id),
    CONSTRAINT FK_BI_HechoCompras_Material FOREIGN KEY (hecho_compras_material_id) 
							REFERENCES DROP_TABLE_GROUP.BI_tipo_material(tipo_material_id);

-- Pedidos

ALTER TABLE DROP_TABLE_GROUP.BI_hecho_pedidos
ADD CONSTRAINT FK_BI_HechoPedidos_Sucursal FOREIGN KEY (hecho_pedidos_sucursal_id)
							REFERENCES DROP_TABLE_GROUP.BI_sucursal(sucursal_id),
	CONSTRAINT FK_BI_HechoPedidos_Tiempo	FOREIGN KEY (hecho_pedidos_tiempo_id) 
							REFERENCES DROP_TABLE_GROUP.BI_tiempo(tiempo_id),
    CONSTRAINT FK_BI_HechoPedidos_Turno FOREIGN KEY (hecho_pedidos_turno_id) 
							REFERENCES DROP_TABLE_GROUP.BI_turno(turno_id),
    CONSTRAINT FK_BI_HechoPedidos_EstadoPedido FOREIGN KEY (hecho_pedidos_estado_pedido_id) 
							REFERENCES DROP_TABLE_GROUP.BI_estado_pedido(estado_pedido_id);

-- ------------------------------------ --
-- FUNCIONES AUXILIARES DE LA MIGRACION --
-- ------------------------------------ --

IF OBJECT_ID('DROP_TABLE_GROUP.BI_obtener_tiempo_cuatrimestre') IS NOT NULL 
    DROP FUNCTION DROP_TABLE_GROUP.BI_obtener_tiempo_cuatrimestre;
GO
CREATE FUNCTION DROP_TABLE_GROUP.BI_obtener_tiempo_cuatrimestre(@fecha DATE) 
RETURNS INT 
AS 
BEGIN
    DECLARE @cuatrimestre INT;

    SET @cuatrimestre = CASE 
        WHEN MONTH(@fecha) BETWEEN 1 AND 4 THEN 1 
        WHEN MONTH(@fecha) BETWEEN 5 AND 8 THEN 2  
        WHEN MONTH(@fecha) BETWEEN 9 AND 12 THEN 3 
        ELSE NULL
    END;

    RETURN @cuatrimestre;
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.BI_obtener_rango_etario_id') IS NOT NULL 
    DROP FUNCTION DROP_TABLE_GROUP.BI_obtener_rango_etario_id;
GO
CREATE FUNCTION DROP_TABLE_GROUP.BI_obtener_rango_etario_id(@fecha DATE) 
RETURNS INT 
AS 
BEGIN
    DECLARE @idRangoEtario INT;
    DECLARE @edad INT;

    -- Calculamos la edad en base a la fecha actual
    SET @edad = DATEDIFF(YEAR, @fecha, GETDATE()) - 
        CASE 
            WHEN MONTH(@fecha) > MONTH(GETDATE()) OR (MONTH(@fecha) = MONTH(GETDATE()) AND DAY(@fecha) > DAY(GETDATE())) 
            THEN 1 
            ELSE 0 
    END;

    SET @idRangoEtario = CASE 
        WHEN @edad < 25 THEN 1 
        WHEN @edad BETWEEN 25 AND 35 THEN 2  
        WHEN @edad BETWEEN 36 AND 50 THEN 3
        WHEN @edad > 50 THEN 4 
        ELSE NULL
    END;

    RETURN @idRangoEtario;
END;
GO


-- ------------------------------------- --
-- PROCEDURES PARA LA MIGRACION DE DATOS --
-- ------------------------------------- --             

-- Dimensiones

-- Tiempo

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_tiempo') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_tiempo
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_tiempo AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_tiempo (tiempo_anio, tiempo_mes, tiempo_cuatrimestre) 
	SELECT DISTINCT YEAR(f.fact_fecha_hora), MONTH(f.fact_fecha_hora), DROP_TABLE_GROUP.BI_obtener_tiempo_cuatrimestre(f.fact_fecha_hora)
	FROM DROP_TABLE_GROUP.Factura f
	UNION
	SELECT DISTINCT YEAR(p.pedi_fecha), MONTH(p.pedi_fecha), DROP_TABLE_GROUP.BI_obtener_tiempo_cuatrimestre(p.pedi_fecha)
	FROM DROP_TABLE_GROUP.Pedido p
    UNION
	SELECT DISTINCT YEAR(c.comp_fecha), MONTH(c.comp_fecha), DROP_TABLE_GROUP.BI_obtener_tiempo_cuatrimestre(c.comp_fecha)
	FROM DROP_TABLE_GROUP.Compra c
    UNION
	SELECT DISTINCT YEAR(e.envi_fecha_programada), MONTH(e.envi_fecha_programada), DROP_TABLE_GROUP.BI_obtener_tiempo_cuatrimestre(e.envi_fecha_programada)
	FROM DROP_TABLE_GROUP.Envio e
END
GO

-- Ubicación

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_ubicacion') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_ubicacion
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_ubicacion AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_ubicacion (ubicacion_localidad_nombre, ubicacion_provincia_nombre)
	SELECT l.loca_nombre, p.provi_nombre
	FROM DROP_TABLE_GROUP.Localidad l
	JOIN DROP_TABLE_GROUP.Provincia p ON l.loca_provincia_id = p.provi_id
END
GO

-- Sucursal

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_sucursal') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_sucursal
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_sucursal AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_sucursal (sucursal_direccion)
	SELECT s.sucu_direccion
	FROM DROP_TABLE_GROUP.Sucursal s
END
GO

-- Tipo_Material

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_tipo_material') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_tipo_material
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_tipo_material AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_tipo_material (tipo_material_nombre)
	SELECT t.tipo_mate_nombre
	FROM DROP_TABLE_GROUP.Tipo_Material t
END
GO

-- Modelo

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_modelo') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_modelo
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_modelo AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_modelo (modelo_nombre)
	SELECT m.mode_nombre
	FROM DROP_TABLE_GROUP.Modelo m
END
GO

-- Rango_Etario

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_rango_etario') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_rango_etario
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_rango_etario AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_rango_etario (rango_etario_descripcion)
    VALUES ('JUVENTUD'), ('ADULTEZ_TEMPRANA'), ('ADULTEZ_MEDIA'), ('ADULTEZ_AVANZADA');
END
GO

-- Estado_Pedido

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_estado_pedido') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_estado_pedido
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_estado_pedido AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_estado_pedido (estado_pedido_id, estado_pedido_estado)
	SELECT e.esta_pedi_id, e.esta_pedi_estado
	FROM DROP_TABLE_GROUP.Estado_Pedido e
END
GO

-- Turno

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_turno') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_turno
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_turno AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_turno  (turno_descripcion,
											turno_hora_inicio,
											turno_hora_fin)
VALUES  ('Mañana', 8, 14),
		('Tarde', 14, 20)
END
GO

-- Hechos  

-- Hecho envios

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_hecho_envios') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_hecho_envios;
GO
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_hecho_envios
AS
BEGIN
INSERT INTO DROP_TABLE_GROUP.BI_hecho_envios (hecho_envios_tiempo_id, hecho_envios_ubicacion_cliente_id,
                                            hecho_envios_cantidad, hecho_envios_cantidad_cumplidos,
                                            hecho_envios_costo_total)
    SELECT t.tiempo_id,
           u.ubicacion_id,
           COUNT(*) AS cantidad_envios,
           SUM(CASE WHEN e.envi_fecha_entrega = e.envi_fecha_programada THEN 1 ELSE 0 END) AS cantidad_cumplidos,
           SUM(e.envi_importe_traslado + e.envi_importe_subida) AS costo_total
    FROM DROP_TABLE_GROUP.Envio e
    JOIN DROP_TABLE_GROUP.Cliente c ON c.clie_direccion = e.envi_direccion
    JOIN DROP_TABLE_GROUP.Localidad l ON c.clie_localidad_id = l.loca_id
    JOIN DROP_TABLE_GROUP.Provincia p ON l.loca_provincia_id = p.provi_id
    JOIN DROP_TABLE_GROUP.BI_ubicacion u ON u.ubicacion_localidad_nombre = l.loca_nombre AND u.ubicacion_provincia_nombre = p.provi_nombre
    JOIN DROP_TABLE_GROUP.BI_tiempo t ON t.tiempo_anio = DATEPART(YEAR, e.envi_fecha_programada) AND t.tiempo_mes = DATEPART(MONTH, e.envi_fecha_programada)
    GROUP BY t.tiempo_id, u.ubicacion_id;
END;
GO

-- Hecho compas

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_hecho_compras') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_hecho_compras;
GO

CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_hecho_compras AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_hecho_compras (hecho_compras_sucursal_id, hecho_compras_tiempo_id,
                                                   hecho_compras_material_id, hecho_compras_importe_total,
                                                   hecho_compras_cantidad)
    SELECT s_bi.sucursal_id,
           t.tiempo_id,
           tm_bi.tipo_material_id,
           SUM(dc.deta_comp_subTotal) AS importe_total,
           COUNT(DISTINCT c.comp_id) AS cantidad_compras
    FROM DROP_TABLE_GROUP.Compra c
    JOIN DROP_TABLE_GROUP.Detalle_Compra dc ON c.comp_id = dc.deta_comp_compra_id
    JOIN DROP_TABLE_GROUP.Material m ON dc.deta_comp_material_id = m.mate_id
    JOIN DROP_TABLE_GROUP.Tipo_Material tm ON m.mate_tipo_material_id = tm.tipo_mate_id
    JOIN DROP_TABLE_GROUP.BI_tipo_material tm_bi ON tm_bi.tipo_material_nombre = tm.tipo_mate_nombre
    JOIN DROP_TABLE_GROUP.Sucursal s ON c.comp_sucursal_id = s.sucu_id
    JOIN DROP_TABLE_GROUP.BI_sucursal s_bi ON s_bi.sucursal_direccion = s.sucu_direccion
    JOIN DROP_TABLE_GROUP.BI_tiempo t ON t.tiempo_anio = DATEPART(YEAR, c.comp_fecha)
                                      AND t.tiempo_mes = DATEPART(MONTH, c.comp_fecha)
    GROUP BY s_bi.sucursal_id, t.tiempo_id, tm_bi.tipo_material_id;
END
GO

-- Hecho pedidos

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_hecho_pedidos') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_hecho_pedidos;
GO
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_hecho_pedidos AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_hecho_pedidos (
        hecho_pedidos_sucursal_id,
        hecho_pedidos_tiempo_id,
        hecho_pedidos_turno_id,
        hecho_pedidos_estado_pedido_id,
        hecho_pedidos_cantidad,
        hecho_pedidos_tiempo_fabricacion_total,
        hecho_pedidos_cantidad_facturados
    )
    SELECT bs.sucursal_id,
		t.tiempo_id,
        CASE WHEN DATEPART(HOUR, p.pedi_fecha) BETWEEN 8 AND 13 THEN 1
            WHEN DATEPART(HOUR, p.pedi_fecha) BETWEEN 14 AND 19 THEN 2
            ELSE NULL END AS turno_id,
        p.pedi_estado_id,
        COUNT(DISTINCT p.pedi_id) AS cantidad_pedidos,
        SUM(CASE WHEN df.deta_fact_pedido_id IS NOT NULL THEN DATEDIFF(DAY, p.pedi_fecha, f.fact_fecha_hora) ELSE 0 END) AS tiempo_total_fabricacion,
        COUNT(DISTINCT CASE WHEN df.deta_fact_pedido_id IS NOT NULL THEN p.pedi_id ELSE NULL END) AS cantidad_facturados
    FROM DROP_TABLE_GROUP.Pedido p
    JOIN DROP_TABLE_GROUP.Sucursal s ON s.sucu_id = p.pedi_sucursal_id
    JOIN DROP_TABLE_GROUP.BI_sucursal bs ON bs.sucursal_direccion = s.sucu_direccion
    JOIN DROP_TABLE_GROUP.BI_tiempo t ON t.tiempo_anio = YEAR(p.pedi_fecha) 
                                     AND t.tiempo_mes = MONTH(p.pedi_fecha)
    LEFT JOIN DROP_TABLE_GROUP.Detalle_Factura df ON df.deta_fact_pedido_id = p.pedi_id 
    LEFT JOIN DROP_TABLE_GROUP.Factura f ON f.fact_id = df.deta_fact_factura_id
    WHERE DATEPART(HOUR, p.pedi_fecha) BETWEEN 8 AND 13 
       OR DATEPART(HOUR, p.pedi_fecha) BETWEEN 14 AND 19
    GROUP BY 
        bs.sucursal_id,
        t.tiempo_id,
        CASE 
            WHEN DATEPART(HOUR, p.pedi_fecha) BETWEEN 8 AND 13 THEN 1
            WHEN DATEPART(HOUR, p.pedi_fecha) BETWEEN 14 AND 19 THEN 2
        END,
        p.pedi_estado_id;
END
GO

-- Hecho ventas

IF OBJECT_ID('DROP_TABLE_GROUP.BI_migrar_hecho_ventas') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.BI_migrar_hecho_ventas
GO
CREATE PROCEDURE DROP_TABLE_GROUP.BI_migrar_hecho_ventas AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.BI_hecho_ventas (hecho_ventas_ubicacion_sucursal_id, hecho_ventas_tiempo_id,
                                                  hecho_ventas_rango_etario_cliente_id,hecho_ventas_modelo_id,
                                                  hecho_ventas_cantidad, hecho_ventas_facturacion_total)
    SELECT ub.ubicacion_id,
           t.tiempo_id,
           DROP_TABLE_GROUP.BI_obtener_rango_etario_id(c.clie_fecha_nacimiento),
           m.modelo_id,
           SUM(df.deta_fact_cantidad),
           SUM(df.deta_fact_subtotal)
    FROM DROP_TABLE_GROUP.Detalle_Factura df
    JOIN DROP_TABLE_GROUP.Factura f ON f.fact_id = df.deta_fact_factura_id
    JOIN DROP_TABLE_GROUP.Sillon s ON s.sill_id = df.deta_fact_sillon_id
    JOIN DROP_TABLE_GROUP.Modelo mo ON mo.mode_id = s.sill_modelo_id
    JOIN DROP_TABLE_GROUP.Cliente c ON c.clie_id = f.fact_cliente_id
    JOIN DROP_TABLE_GROUP.Localidad l ON l.loca_id = c.clie_localidad_id
    JOIN DROP_TABLE_GROUP.Provincia p ON p.provi_id = l.loca_provincia_id
    JOIN DROP_TABLE_GROUP.BI_modelo m ON m.modelo_nombre = mo.mode_nombre
    JOIN DROP_TABLE_GROUP.BI_ubicacion ub ON ub.ubicacion_localidad_nombre = l.loca_nombre AND ub.ubicacion_provincia_nombre = p.provi_nombre
    JOIN DROP_TABLE_GROUP.BI_tiempo t ON t.tiempo_anio = YEAR(f.fact_fecha_hora) AND t.tiempo_mes = MONTH(f.fact_fecha_hora)
    GROUP BY ub.ubicacion_id, t.tiempo_id, DROP_TABLE_GROUP.BI_obtener_rango_etario_id(c.clie_fecha_nacimiento), m.modelo_id
END
GO



-- ---------------------------------- --
-- EJECUCION DE LA MIGRACION DE DATOS --
-- ---------------------------------- --

-- Dimensiones
EXEC DROP_TABLE_GROUP.BI_migrar_rango_etario;
EXEC DROP_TABLE_GROUP.BI_migrar_turno;
EXEC DROP_TABLE_GROUP.BI_migrar_estado_pedido;
EXEC DROP_TABLE_GROUP.BI_migrar_tiempo;
EXEC DROP_TABLE_GROUP.BI_migrar_ubicacion;
EXEC DROP_TABLE_GROUP.BI_migrar_sucursal;
EXEC DROP_TABLE_GROUP.BI_migrar_tipo_material;
EXEC DROP_TABLE_GROUP.BI_migrar_modelo;

-- Hechos

EXEC DROP_TABLE_GROUP.BI_migrar_hecho_envios;
EXEC DROP_TABLE_GROUP.BI_migrar_hecho_compras;
EXEC DROP_TABLE_GROUP.BI_migrar_hecho_pedidos;
EXEC DROP_TABLE_GROUP.BI_migrar_hecho_ventas;
GO


-- ------ --
-- VISTAS --
-- ------ --

-- Vista 1

IF OBJECT_ID('DROP_TABLE_GROUP.BI_Ganancias') IS NOT NULL 
    DROP VIEW DROP_TABLE_GROUP.BI_Ganancias
GO 
CREATE VIEW DROP_TABLE_GROUP.BI_Ganancias AS
SELECT hv.hecho_ventas_ubicacion_sucursal_id AS sucursal_id,
       t.tiempo_mes AS mes,
       t.tiempo_anio AS anio,
       SUM(hv.hecho_ventas_facturacion_total) - SUM(hc.hecho_compras_importe_total) AS ganancia
FROM DROP_TABLE_GROUP.BI_hecho_ventas hv
JOIN DROP_TABLE_GROUP.BI_hecho_compras hc ON hv.hecho_ventas_ubicacion_sucursal_id = hc.hecho_compras_sucursal_id
                                          AND hv.hecho_ventas_tiempo_id = hc.hecho_compras_tiempo_id
JOIN DROP_TABLE_GROUP.BI_tiempo t ON hv.hecho_ventas_tiempo_id = t.tiempo_id
GROUP BY hv.hecho_ventas_ubicacion_sucursal_id, t.tiempo_mes, t.tiempo_anio;
GO

-- Vista 2

IF OBJECT_ID('DROP_TABLE_GROUP.BI_FacturaPromedioMensual') IS NOT NULL
    DROP VIEW DROP_TABLE_GROUP.BI_FacturaPromedioMensual;
GO
CREATE VIEW DROP_TABLE_GROUP.BI_FacturaPromedioMensual AS
SELECT u.ubicacion_provincia_nombre AS provincia,
       t.tiempo_anio AS anio,
       t.tiempo_cuatrimestre AS cuatrimestre,
       SUM(hv.hecho_ventas_facturacion_total) * 1.0 / COUNT(*) AS factura_promedio_mensual
FROM DROP_TABLE_GROUP.BI_hecho_ventas hv
JOIN DROP_TABLE_GROUP.BI_tiempo t ON hv.hecho_ventas_tiempo_id = t.tiempo_id
JOIN DROP_TABLE_GROUP.BI_ubicacion u ON hv.hecho_ventas_ubicacion_sucursal_id = u.ubicacion_id
GROUP BY u.ubicacion_provincia_nombre, t.tiempo_anio, t.tiempo_cuatrimestre;
GO

-- Vista 3

IF OBJECT_ID('DROP_TABLE_GROUP.BI_RendimientoModelos') IS NOT NULL 
    DROP VIEW DROP_TABLE_GROUP.BI_RendimientoModelos;
GO

CREATE VIEW DROP_TABLE_GROUP.BI_RendimientoModelos AS
SELECT t.tiempo_anio,
       t.tiempo_cuatrimestre,
	   u.ubicacion_localidad_nombre,
       r.rango_etario_descripcion,
       m.modelo_nombre,
       SUM(hv.hecho_ventas_cantidad) AS total_vendidos
FROM DROP_TABLE_GROUP.BI_hecho_ventas hv
JOIN DROP_TABLE_GROUP.BI_tiempo t ON hv.hecho_ventas_tiempo_id = t.tiempo_id
JOIN DROP_TABLE_GROUP.BI_ubicacion u ON hv.hecho_ventas_ubicacion_sucursal_id = u.ubicacion_id
JOIN DROP_TABLE_GROUP.BI_rango_etario r ON hv.hecho_ventas_rango_etario_cliente_id = r.rango_etario_id
JOIN DROP_TABLE_GROUP.BI_modelo m ON hv.hecho_ventas_modelo_id = m.modelo_id
WHERE hv.hecho_ventas_modelo_id IN (
    SELECT TOP 3 hv2.hecho_ventas_modelo_id
    FROM DROP_TABLE_GROUP.BI_hecho_ventas hv2
    WHERE hv2.hecho_ventas_tiempo_id = hv.hecho_ventas_tiempo_id
      AND hv2.hecho_ventas_ubicacion_sucursal_id = hv.hecho_ventas_ubicacion_sucursal_id
      AND hv2.hecho_ventas_rango_etario_cliente_id = hv.hecho_ventas_rango_etario_cliente_id
    GROUP BY hv2.hecho_ventas_modelo_id
    ORDER BY SUM(hv2.hecho_ventas_cantidad) DESC
)
GROUP BY 
    t.tiempo_anio,
    t.tiempo_cuatrimestre,
    u.ubicacion_localidad_nombre,
    r.rango_etario_descripcion,
    m.modelo_id,
    m.modelo_nombre;
GO

-- Vista 4

IF OBJECT_ID('DROP_TABLE_GROUP.BI_VolumenPedidos') IS NOT NULL 
    DROP VIEW DROP_TABLE_GROUP.BI_VolumenPedidos
GO 
CREATE VIEW DROP_TABLE_GROUP.BI_VolumenPedidos AS
SELECT hp.hecho_pedidos_sucursal_id AS sucursal_id,
       ti.tiempo_anio,
       ti.tiempo_mes,
       tu.turno_descripcion,
       SUM(hp.hecho_pedidos_cantidad) AS volumen_pedidos
FROM DROP_TABLE_GROUP.BI_hecho_pedidos hp
JOIN DROP_TABLE_GROUP.BI_tiempo ti ON hp.hecho_pedidos_tiempo_id = ti.tiempo_id
JOIN DROP_TABLE_GROUP.BI_turno tu ON hp.hecho_pedidos_turno_id = tu.turno_id
GROUP BY hp.hecho_pedidos_sucursal_id, ti.tiempo_anio, ti.tiempo_mes, tu.turno_descripcion;
GO

-- Vista 5

IF OBJECT_ID('DROP_TABLE_GROUP.BI_ConversionPedidos') IS NOT NULL 
    DROP VIEW DROP_TABLE_GROUP.BI_ConversionPedidos
GO 
CREATE VIEW DROP_TABLE_GROUP.BI_ConversionPedidos AS
SELECT hp.hecho_pedidos_sucursal_id AS sucursal_id,
       t.tiempo_anio,
       t.tiempo_cuatrimestre,
       CASE 
           WHEN SUM(hp.hecho_pedidos_cantidad) = 0 THEN 0
           ELSE SUM(hp.hecho_pedidos_cantidad_facturados) * 100.0 / SUM(hp.hecho_pedidos_cantidad)
       END AS porcentaje_conversion
FROM DROP_TABLE_GROUP.BI_hecho_pedidos hp
JOIN DROP_TABLE_GROUP.BI_tiempo t ON hp.hecho_pedidos_tiempo_id = t.tiempo_id
GROUP BY hp.hecho_pedidos_sucursal_id, t.tiempo_anio, t.tiempo_cuatrimestre;
GO

-- Vista 6

IF OBJECT_ID('DROP_TABLE_GROUP.BI_TiempoPromedioFabricacion') IS NOT NULL 
    DROP VIEW DROP_TABLE_GROUP.BI_TiempoPromedioFabricacion
GO 
CREATE VIEW DROP_TABLE_GROUP.BI_TiempoPromedioFabricacion AS
SELECT hp.hecho_pedidos_sucursal_id AS sucursal_id,
       t.tiempo_anio,
       t.tiempo_cuatrimestre,
       CASE 
           WHEN SUM(hp.hecho_pedidos_cantidad_facturados) = 0 THEN NULL
           ELSE SUM(hp.hecho_pedidos_tiempo_fabricacion_total) * 1.0 / SUM(hp.hecho_pedidos_cantidad_facturados)
       END AS tiempo_promedio_fabricacion_dias
FROM DROP_TABLE_GROUP.BI_hecho_pedidos hp
JOIN DROP_TABLE_GROUP.BI_tiempo t ON hp.hecho_pedidos_tiempo_id = t.tiempo_id
GROUP BY hp.hecho_pedidos_sucursal_id, t.tiempo_anio, t.tiempo_cuatrimestre;
GO

-- Vista 7

IF OBJECT_ID('DROP_TABLE_GROUP.BI_PromedioCompras') IS NOT NULL 
    DROP VIEW DROP_TABLE_GROUP.BI_PromedioCompras
GO 
CREATE VIEW DROP_TABLE_GROUP.BI_PromedioCompras AS
SELECT  t.tiempo_anio,
        t.tiempo_mes,
        CASE 
            WHEN SUM(hc.hecho_compras_cantidad) = 0 THEN NULL
            ELSE SUM(hc.hecho_compras_importe_total) / SUM(hc.hecho_compras_cantidad)
        END AS promedio_compras
FROM DROP_TABLE_GROUP.BI_hecho_compras hc
JOIN DROP_TABLE_GROUP.BI_tiempo t ON hc.hecho_compras_tiempo_id = t.tiempo_id
GROUP BY t.tiempo_anio, t.tiempo_mes;
GO

-- vista 8

IF OBJECT_ID('DROP_TABLE_GROUP.BI_ComprasPorMaterial') IS NOT NULL 
    DROP VIEW DROP_TABLE_GROUP.BI_ComprasPorMaterial
GO 
CREATE VIEW DROP_TABLE_GROUP.BI_ComprasPorMaterial AS
SELECT s.sucursal_direccion,
       tm.tipo_material_nombre,
       t.tiempo_anio,
       t.tiempo_cuatrimestre,
       SUM(hc.hecho_compras_importe_total) AS total_gastado
FROM DROP_TABLE_GROUP.BI_hecho_compras hc
JOIN DROP_TABLE_GROUP.BI_sucursal s ON hc.hecho_compras_sucursal_id = s.sucursal_id
JOIN DROP_TABLE_GROUP.BI_tipo_material tm ON hc.hecho_compras_material_id = tm.tipo_material_id
JOIN DROP_TABLE_GROUP.BI_tiempo t ON hc.hecho_compras_tiempo_id = t.tiempo_id
GROUP BY s.sucursal_direccion, tm.tipo_material_nombre, t.tiempo_anio, t.tiempo_cuatrimestre;
GO

-- Vista 9
IF OBJECT_ID('DROP_TABLE_GROUP.BI_PorcentajeCumplimientoEnvios') IS NOT NULL 
    DROP VIEW DROP_TABLE_GROUP.BI_PorcentajeCumplimientoEnvios
GO 
CREATE VIEW DROP_TABLE_GROUP.BI_PorcentajeCumplimientoEnvios AS
SELECT t.tiempo_anio, t.tiempo_mes, u.ubicacion_provincia_nombre,
    SUM(he.hecho_envios_cantidad_cumplidos) * 100.0 / ISNULL(SUM(he.hecho_envios_cantidad), 0) AS porcentaje_cumplimiento
FROM DROP_TABLE_GROUP.BI_Hecho_Envios he
JOIN DROP_TABLE_GROUP.BI_Tiempo t ON t.tiempo_id = he.hecho_envios_tiempo_id
JOIN DROP_TABLE_GROUP.BI_Ubicacion u ON u.ubicacion_id = he.hecho_envios_ubicacion_cliente_id
GROUP BY t.tiempo_anio, t.tiempo_mes, u.ubicacion_provincia_nombre;
GO

-- Vista 10
IF OBJECT_ID('DROP_TABLE_GROUP.BI_LocalidadesMayorCostoEnvio') IS NOT NULL 
    DROP VIEW DROP_TABLE_GROUP.BI_LocalidadesMayorCostoEnvio
GO 
CREATE VIEW DROP_TABLE_GROUP.BI_LocalidadesMayorCostoEnvio AS
SELECT TOP 3 u.ubicacion_localidad_nombre,
             u.ubicacion_provincia_nombre,
             SUM(he.hecho_envios_costo_total) * 1.0 / ISNULL(SUM(he.hecho_envios_cantidad), 0) AS costo_envio_promedio
FROM DROP_TABLE_GROUP.BI_Hecho_Envios he
JOIN DROP_TABLE_GROUP.BI_Ubicacion u ON u.ubicacion_id = he.hecho_envios_ubicacion_cliente_id
GROUP BY u.ubicacion_localidad_nombre, u.ubicacion_provincia_nombre
ORDER BY costo_envio_promedio DESC;
GO


