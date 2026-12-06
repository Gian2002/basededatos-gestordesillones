-- ------------------- --
-- CREACION DE ESQUEMA --
-- ------------------- --

USE [GD1C2025];
GO
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'DROP_TABLE_GROUP')
BEGIN 
    EXEC ('CREATE SCHEMA DROP_TABLE_GROUP')
END
GO


-- --------------------- --
-- PROCEDURES AUXILIARES --
-- --------------------- --

IF OBJECT_ID('DROP_TABLE_GROUP.borrar_fks') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.borrar_fks
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.borrar_fks AS
BEGIN
    DECLARE @query nvarchar(4000);

    DECLARE query_cursor CURSOR FOR 
    SELECT 'ALTER TABLE ' 
        + QUOTENAME(SCHEMA_NAME(t.schema_id)) + '.' + QUOTENAME(t.name) 
        + ' DROP CONSTRAINT ' + QUOTENAME(fk.name)
    FROM sys.foreign_keys fk
    JOIN sys.tables t ON fk.parent_object_id = t.object_id
    WHERE SCHEMA_NAME(t.schema_id) = 'DROP_TABLE_GROUP';

    OPEN query_cursor;
    FETCH NEXT FROM query_cursor INTO @query;
    WHILE @@FETCH_STATUS = 0 
    BEGIN 
        EXEC sp_executesql @query;
        FETCH NEXT FROM query_cursor INTO @query;
    END;

    CLOSE query_cursor;
    DEALLOCATE query_cursor;
END
GO 

IF OBJECT_ID('DROP_TABLE_GROUP.borrar_tablas') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.borrar_tablas
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.borrar_tablas AS
BEGIN
    DECLARE @query nvarchar(4000);

    DECLARE query_cursor CURSOR FOR  
        SELECT 'DROP TABLE ' + QUOTENAME(SCHEMA_NAME(schema_id)) + '.' + QUOTENAME(name)
        FROM sys.tables 
        WHERE schema_id = SCHEMA_ID('DROP_TABLE_GROUP');

    OPEN query_cursor;
    FETCH NEXT FROM query_cursor INTO @query;
    WHILE @@FETCH_STATUS = 0 
    BEGIN 
        EXEC sp_executesql @query;
        FETCH NEXT FROM query_cursor INTO @query;
    END; 

    CLOSE query_cursor;
    DEALLOCATE query_cursor;
END
GO 

IF OBJECT_ID('DROP_TABLE_GROUP.borrar_procedimientos') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.borrar_procedimientos
GO 
CREATE PROCEDURE DROP_TABLE_GROUP.borrar_procedimientos AS
BEGIN
    DECLARE @query nvarchar(4000);

    DECLARE query_cursor CURSOR FOR  
        SELECT 'DROP PROCEDURE ' + QUOTENAME(SCHEMA_NAME(schema_id)) + '.' + QUOTENAME(name)
        FROM sys.procedures 
        WHERE schema_id = SCHEMA_ID('DROP_TABLE_GROUP') AND name LIKE 'sp_migrar_%';

    OPEN query_cursor;
    FETCH NEXT FROM query_cursor INTO @query;
    WHILE @@FETCH_STATUS = 0 
    BEGIN 
        EXEC sp_executesql @query;
        FETCH NEXT FROM query_cursor INTO @query;
    END; 

    CLOSE query_cursor;
    DEALLOCATE query_cursor;
END
GO

-- --------------------------------------- --
-- ELIMINACION DE TABLAS, FKS Y PROCEDURES --
-- --------------------------------------- --

EXEC DROP_TABLE_GROUP.borrar_fks;
EXEC DROP_TABLE_GROUP.borrar_tablas;
EXEC DROP_TABLE_GROUP.borrar_procedimientos;
GO


-- ------------------ --
-- CREACION DE TABLAS --
-- ------------------ --

CREATE TABLE DROP_TABLE_GROUP.Provincia (
    provi_id BIGINT IDENTITY(1,1) NOT NULL,
    provi_nombre NVARCHAR(255)
);

CREATE TABLE DROP_TABLE_GROUP.Localidad (
    loca_id BIGINT IDENTITY(1,1) NOT NULL,
    loca_provincia_id BIGINT NOT NULL,
    loca_nombre NVARCHAR(255)
);

CREATE TABLE DROP_TABLE_GROUP.Cliente (
    clie_id BIGINT IDENTITY(1,1) NOT NULL,
    clie_dni BIGINT,
    clie_nombre NVARCHAR(255),
    clie_apellido NVARCHAR(255),
    clie_direccion NVARCHAR(255),
    clie_telefono NVARCHAR(255),
    clie_mail NVARCHAR(255),
    clie_fecha_nacimiento DATETIME2(6),
    clie_localidad_id BIGINT NOT NULL
);

CREATE TABLE DROP_TABLE_GROUP.Envio (
    envi_id DECIMAL(18, 0) NOT NULL, -- Posee un codigo en la tabla maestra
    envi_fecha_programada DATETIME2(6),
    envi_fecha_entrega DATETIME2(6),
    envi_importe_traslado DECIMAL(18, 2),
    envi_importe_subida DECIMAL(18, 2),
    envi_direccion NVARCHAR(255)
);

CREATE TABLE DROP_TABLE_GROUP.Sucursal (
    sucu_id BIGINT NOT NULL, -- Posee un codigo en la tabla maestra
    sucu_localidad_id BIGINT NOT NULL,
    sucu_telefono NVARCHAR(255),
    sucu_direccion NVARCHAR(255),
    sucu_mail NVARCHAR(255)
);

CREATE TABLE DROP_TABLE_GROUP.Estado_Pedido (
    esta_pedi_id BIGINT IDENTITY(1,1) NOT NULL,
    esta_pedi_estado NVARCHAR(255)
);

CREATE TABLE DROP_TABLE_GROUP.Pedido (
    pedi_id DECIMAL(18, 0) NOT NULL, -- Posee un codigo en la tabla maestra
    pedi_sucursal_id BIGINT NOT NULL,
    pedi_cliente_id BIGINT NOT NULL,
    pedi_fecha DATETIME2(6),
    pedi_estado_id BIGINT NOT NULL,
    pedi_total DECIMAL(18, 2)
);

CREATE TABLE DROP_TABLE_GROUP.Factura (
    fact_id BIGINT NOT NULL, -- Posee un codigo en la tabla maestra
    fact_fecha_hora DATETIME2(6),
    fact_total DECIMAL(38,2),
    fact_envio_id DECIMAL(18,0) NOT NULL,
    fact_cliente_id BIGINT NOT NULL,
    fact_sucursal_id BIGINT NOT NULL
);

CREATE TABLE DROP_TABLE_GROUP.Tipo_Material (
    tipo_mate_id BIGINT IDENTITY(1,1) NOT NULL,
    tipo_mate_nombre NVARCHAR(255)
);

CREATE TABLE DROP_TABLE_GROUP.Material (
    mate_id BIGINT IDENTITY(1,1) NOT NULL,
    mate_tipo_material_id BIGINT NOT NULL,
    mate_nombre NVARCHAR(255),
    mate_descripcion NVARCHAR(255)
);

CREATE TABLE DROP_TABLE_GROUP.Tela (
    mate_id BIGINT NOT NULL, 
    tela_color NVARCHAR(255),
    tela_textura NVARCHAR(255),
    tela_precio DECIMAL(38, 2)
);

CREATE TABLE DROP_TABLE_GROUP.Madera (
    mate_id BIGINT NOT NULL,
    made_color NVARCHAR(255),
    made_dureza NVARCHAR(255),
    made_precio DECIMAL(38, 2)
);

CREATE TABLE DROP_TABLE_GROUP.Relleno (
    mate_id BIGINT NOT NULL,
    rell_densidad NVARCHAR(255),
    rell_precio DECIMAL(38, 2)
);

CREATE TABLE DROP_TABLE_GROUP.Medida (
    medi_id BIGINT IDENTITY(1,1) NOT NULL,
    medi_alto DECIMAL(18, 2),
    medi_ancho DECIMAL(18, 2),
    medi_profundidad DECIMAL(18, 2),
    medi_precio_extra DECIMAL(18, 2)
);

CREATE TABLE DROP_TABLE_GROUP.Modelo (
    mode_id BIGINT NOT NULL, -- Posee un codigo en la tabla maestra
    mode_nombre NVARCHAR(255),
    mode_descripcion NVARCHAR(255),
    mode_precio_base DECIMAL(18, 2)
);

CREATE TABLE DROP_TABLE_GROUP.Sillon (
    sill_id BIGINT NOT NULL, -- Posee un codigo en la tabla maestra
    sill_medida_id BIGINT NOT NULL,
    sill_modelo_id BIGINT NOT NULL,
    sill_tela_id BIGINT NOT NULL,
    sill_madera_id BIGINT NOT NULL,
    sill_relleno_id BIGINT NOT NULL,
    sill_precio_final DECIMAL(18, 2)
);

CREATE TABLE DROP_TABLE_GROUP.Detalle_Pedido (
    deta_pedi_sillon_id BIGINT NOT NULL,
    deta_pedi_pedido_id DECIMAL(18, 0) NOT NULL,
    deta_pedi_cantidad BIGINT,
    deta_pedi_precio_unitario DECIMAL(18, 2),
    deta_pedi_subtotal DECIMAL(18, 2)
);

CREATE TABLE DROP_TABLE_GROUP.Detalle_Factura (
    deta_fact_factura_id BIGINT NOT NULL,
    deta_fact_pedido_id DECIMAL(18, 0) NOT NULL,
    deta_fact_sillon_id BIGINT NOT NULL,
    deta_fact_cantidad DECIMAL(18, 0),
    deta_fact_precio_unitario DECIMAL(18, 2),
    deta_fact_subtotal DECIMAL(18, 2)
);

CREATE TABLE DROP_TABLE_GROUP.Pedido_Cancelacion (
    pedi_canc_id BIGINT IDENTITY(1,1) NOT NULL,
    pedi_canc_pedido_id DECIMAL(18, 0) NOT NULL,
    pedi_canc_fecha DATETIME2(6),
    pedi_canc_motivo VARCHAR(255)
);

CREATE TABLE DROP_TABLE_GROUP.Proveedor (
    prove_id BIGINT IDENTITY(1,1) NOT NULL,
    prove_localidad_id BIGINT NOT NULL,
    prove_razon_social NVARCHAR(255),
    prove_cuit NVARCHAR(255),
    prove_direccion NVARCHAR(255),
    prove_telefono NVARCHAR(255),
    prove_mail NVARCHAR(255)
);

CREATE TABLE DROP_TABLE_GROUP.Compra (
    comp_id DECIMAL(18, 0) NOT NULL, -- Posee un codigo en la tabla maestra
    comp_fecha DATETIME2(6),
    comp_total DECIMAL(18, 2),
    comp_sucursal_id BIGINT NOT NULL,
    comp_proveedor_id BIGINT NOT NULL
);

CREATE TABLE DROP_TABLE_GROUP.Detalle_Compra (
    deta_comp_material_id BIGINT NOT NULL,
    deta_comp_compra_id DECIMAL(18, 0) NOT NULL,
    deta_comp_precio_unitario DECIMAL(18, 2),
    deta_comp_cantidad DECIMAL(18, 0),
    deta_comp_subTotal DECIMAL(18, 2)
);

-- ------------------------ --
-- CREACION DE PRIMARY KEYS --
-- ------------------------ --

ALTER TABLE DROP_TABLE_GROUP.Provincia
ADD CONSTRAINT PK_Provincia PRIMARY KEY (provi_id);

ALTER TABLE DROP_TABLE_GROUP.Localidad
ADD CONSTRAINT PK_Localidad PRIMARY KEY (loca_id);

ALTER TABLE DROP_TABLE_GROUP.Cliente
ADD CONSTRAINT PK_Cliente PRIMARY KEY (clie_id);

ALTER TABLE DROP_TABLE_GROUP.Envio
ADD CONSTRAINT PK_Envio PRIMARY KEY (envi_id);

ALTER TABLE DROP_TABLE_GROUP.Sucursal
ADD CONSTRAINT PK_Sucursal PRIMARY KEY (sucu_id);

ALTER TABLE DROP_TABLE_GROUP.Estado_Pedido
ADD CONSTRAINT PK_Estado_Pedido PRIMARY KEY (esta_pedi_id);

ALTER TABLE DROP_TABLE_GROUP.Pedido
ADD CONSTRAINT PK_Pedido PRIMARY KEY (pedi_id);

ALTER TABLE DROP_TABLE_GROUP.Factura
ADD CONSTRAINT PK_Factura PRIMARY KEY (fact_id);

ALTER TABLE DROP_TABLE_GROUP.Tipo_Material
ADD CONSTRAINT PK_Tipo_Material PRIMARY KEY (tipo_mate_id);

ALTER TABLE DROP_TABLE_GROUP.Material
ADD CONSTRAINT PK_Material PRIMARY KEY (mate_id);

ALTER TABLE DROP_TABLE_GROUP.Tela
ADD CONSTRAINT PK_Tela PRIMARY KEY (mate_id);

ALTER TABLE DROP_TABLE_GROUP.Madera
ADD CONSTRAINT PK_Madera PRIMARY KEY (mate_id);

ALTER TABLE DROP_TABLE_GROUP.Relleno
ADD CONSTRAINT PK_Relleno PRIMARY KEY (mate_id);

ALTER TABLE DROP_TABLE_GROUP.Medida
ADD CONSTRAINT PK_Medida PRIMARY KEY (medi_id);

ALTER TABLE DROP_TABLE_GROUP.Modelo
ADD CONSTRAINT PK_Modelo PRIMARY KEY (mode_id);

ALTER TABLE DROP_TABLE_GROUP.Sillon
ADD CONSTRAINT PK_Sillon PRIMARY KEY (sill_id);

ALTER TABLE DROP_TABLE_GROUP.Detalle_Pedido
ADD CONSTRAINT PK_Detalle_Pedido PRIMARY KEY (deta_pedi_sillon_id, deta_pedi_pedido_id);

ALTER TABLE DROP_TABLE_GROUP.Detalle_Factura
ADD CONSTRAINT PK_Detalle_Factura PRIMARY KEY (deta_fact_factura_id, deta_fact_pedido_id, deta_fact_sillon_id);

ALTER TABLE DROP_TABLE_GROUP.Pedido_Cancelacion
ADD CONSTRAINT PK_Pedido_Cancelacion PRIMARY KEY (pedi_canc_id);

ALTER TABLE DROP_TABLE_GROUP.Proveedor
ADD CONSTRAINT PK_Proveedor PRIMARY KEY (prove_id);

ALTER TABLE DROP_TABLE_GROUP.Compra
ADD CONSTRAINT PK_Compra PRIMARY KEY (comp_id);

ALTER TABLE DROP_TABLE_GROUP.Detalle_Compra
ADD CONSTRAINT PK_Detalle_Compra PRIMARY KEY (deta_comp_material_id, deta_comp_compra_id);

-- ------------------------ --
-- CREACION DE FOREIGN KEYS
-- ------------------------ --

ALTER TABLE DROP_TABLE_GROUP.Localidad
ADD CONSTRAINT FK_Localidad_Provincia FOREIGN KEY (loca_provincia_id) REFERENCES DROP_TABLE_GROUP.Provincia(provi_id);

ALTER TABLE DROP_TABLE_GROUP.Cliente
ADD CONSTRAINT FK_Cliente_Localidad FOREIGN KEY (clie_localidad_id) REFERENCES DROP_TABLE_GROUP.Localidad(loca_id);

ALTER TABLE DROP_TABLE_GROUP.Sucursal
ADD CONSTRAINT FK_Sucursal_Localidad FOREIGN KEY (sucu_localidad_id) REFERENCES DROP_TABLE_GROUP.Localidad(loca_id);

ALTER TABLE DROP_TABLE_GROUP.Pedido
ADD CONSTRAINT FK_Pedido_Sucursal FOREIGN KEY (pedi_sucursal_id) REFERENCES DROP_TABLE_GROUP.Sucursal(sucu_id),
    CONSTRAINT FK_Pedido_Cliente FOREIGN KEY (pedi_cliente_id) REFERENCES DROP_TABLE_GROUP.Cliente(clie_id),
    CONSTRAINT FK_Pedido_Estado FOREIGN KEY (pedi_estado_id) REFERENCES DROP_TABLE_GROUP.Estado_Pedido(esta_pedi_id);

ALTER TABLE DROP_TABLE_GROUP.Factura
ADD CONSTRAINT FK_Factura_Envio FOREIGN KEY (fact_envio_id) REFERENCES DROP_TABLE_GROUP.Envio(envi_id),
    CONSTRAINT FK_Factura_Cliente FOREIGN KEY (fact_cliente_id) REFERENCES DROP_TABLE_GROUP.Cliente(clie_id),
    CONSTRAINT FK_Factura_Sucursal FOREIGN KEY (fact_sucursal_id) REFERENCES DROP_TABLE_GROUP.Sucursal(sucu_id);

ALTER TABLE DROP_TABLE_GROUP.Material
ADD CONSTRAINT FK_Material_Tipo FOREIGN KEY (mate_tipo_material_id) REFERENCES DROP_TABLE_GROUP.Tipo_Material(tipo_mate_id);

ALTER TABLE DROP_TABLE_GROUP.Tela
ADD CONSTRAINT FK_Tela_Material FOREIGN KEY (mate_id) REFERENCES DROP_TABLE_GROUP.Material(mate_id);

ALTER TABLE DROP_TABLE_GROUP.Madera
ADD CONSTRAINT FK_Madera_Material FOREIGN KEY (mate_id) REFERENCES DROP_TABLE_GROUP.Material(mate_id);

ALTER TABLE DROP_TABLE_GROUP.Relleno
ADD CONSTRAINT FK_Relleno_Material FOREIGN KEY (mate_id) REFERENCES DROP_TABLE_GROUP.Material(mate_id);

ALTER TABLE DROP_TABLE_GROUP.Sillon
ADD CONSTRAINT FK_Sillon_Medida FOREIGN KEY (sill_medida_id) REFERENCES DROP_TABLE_GROUP.Medida(medi_id),
    CONSTRAINT FK_Sillon_Modelo FOREIGN KEY (sill_modelo_id) REFERENCES DROP_TABLE_GROUP.Modelo(mode_id),
    CONSTRAINT FK_Sillon_Tela FOREIGN KEY (sill_tela_id) REFERENCES DROP_TABLE_GROUP.Tela(mate_id),
    CONSTRAINT FK_Sillon_Madera FOREIGN KEY (sill_madera_id) REFERENCES DROP_TABLE_GROUP.Madera(mate_id),
    CONSTRAINT FK_Sillon_Relleno FOREIGN KEY (sill_relleno_id) REFERENCES DROP_TABLE_GROUP.Relleno(mate_id);

ALTER TABLE DROP_TABLE_GROUP.Detalle_Pedido
ADD CONSTRAINT FK_DetallePedido_Sillon FOREIGN KEY (deta_pedi_sillon_id) REFERENCES DROP_TABLE_GROUP.Sillon(sill_id),
    CONSTRAINT FK_DetallePedido_Pedido FOREIGN KEY (deta_pedi_pedido_id) REFERENCES DROP_TABLE_GROUP.Pedido(pedi_id);

ALTER TABLE DROP_TABLE_GROUP.Detalle_Factura
ADD CONSTRAINT FK_DetalleFactura_Factura FOREIGN KEY (deta_fact_factura_id) REFERENCES DROP_TABLE_GROUP.Factura(fact_id),
    CONSTRAINT FK_DetalleFactura_Pedido FOREIGN KEY (deta_fact_pedido_id) REFERENCES DROP_TABLE_GROUP.Pedido(pedi_id),
    CONSTRAINT FK_DetalleFactura_Sillon FOREIGN KEY (deta_fact_sillon_id) REFERENCES DROP_TABLE_GROUP.Sillon(sill_id);

ALTER TABLE DROP_TABLE_GROUP.Pedido_Cancelacion
ADD CONSTRAINT FK_Cancelacion_Pedido FOREIGN KEY (pedi_canc_pedido_id) REFERENCES DROP_TABLE_GROUP.Pedido(pedi_id);

ALTER TABLE DROP_TABLE_GROUP.Proveedor
ADD CONSTRAINT FK_Proveedor_Localidad FOREIGN KEY (prove_localidad_id) REFERENCES DROP_TABLE_GROUP.Localidad(loca_id);

ALTER TABLE DROP_TABLE_GROUP.Compra
ADD CONSTRAINT FK_Compra_Sucursal FOREIGN KEY (comp_sucursal_id) REFERENCES DROP_TABLE_GROUP.Sucursal(sucu_id),
    CONSTRAINT FK_Compra_Proveedor FOREIGN KEY (comp_proveedor_id) REFERENCES DROP_TABLE_GROUP.Proveedor(prove_id);

ALTER TABLE DROP_TABLE_GROUP.Detalle_Compra
ADD CONSTRAINT FK_DetalleCompra_Material FOREIGN KEY (deta_comp_material_id) REFERENCES DROP_TABLE_GROUP.Material(mate_id),
    CONSTRAINT FK_DetalleCompra_Compra FOREIGN KEY (deta_comp_compra_id) REFERENCES DROP_TABLE_GROUP.Compra(comp_id);

-- ------------------------------------- --
-- PROCEDURES PARA LA MIGRACION DE DATOS --
-- ------------------------------------- --

IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_provincias') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_provincias
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_provincias
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Provincia (provi_nombre)
    SELECT Sucursal_Provincia 
    FROM gd_esquema.Maestra 
    WHERE Sucursal_Provincia IS NOT NULL
    UNION
    SELECT Cliente_Provincia 
    FROM gd_esquema.Maestra 
    WHERE Cliente_Provincia IS NOT NULL
    UNION
    SELECT Proveedor_Provincia
    FROM gd_esquema.Maestra 
WHERE Proveedor_Provincia IS NOT NULL;
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_localidades') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_localidades
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_localidades
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Localidad (loca_provincia_id, loca_nombre)
    SELECT DISTINCT  P.provi_id, M.Sucursal_Localidad
    FROM gd_esquema.Maestra M 
    JOIN DROP_TABLE_GROUP.Provincia P 
    ON M.Sucursal_Provincia = P.provi_nombre
    UNION
    SELECT DISTINCT  P.provi_id, M.Cliente_Localidad
    FROM gd_esquema.Maestra M 
    JOIN DROP_TABLE_GROUP.Provincia P 
    ON M.Cliente_Provincia = P.provi_nombre
    UNION
    SELECT DISTINCT  P.provi_id, M.Proveedor_Localidad
    FROM gd_esquema.Maestra M 
    JOIN DROP_TABLE_GROUP.Provincia P 
    ON M.Proveedor_Provincia = P.provi_nombre
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_clientes') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_clientes
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_clientes
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Cliente (clie_dni, clie_nombre, clie_apellido, clie_direccion,
                                      clie_telefono, clie_mail, clie_fecha_nacimiento, clie_localidad_id)

    SELECT DISTINCT Cliente_Dni AS clie_dni, 
                    Cliente_Nombre AS clie_nombre, 
                    Cliente_Apellido AS clie_apellido, 
                    Cliente_Direccion AS clie_direccion, 
                    Cliente_Telefono AS clie_tel,
                    Cliente_Mail AS clie_mail, 
                    Cliente_FechaNacimiento AS clie_fechaNac, 
                    L.loca_id AS clie_localidad_id
    FROM gd_esquema.Maestra M 
    JOIN DROP_TABLE_GROUP.Provincia P 
    ON Cliente_Provincia = P.provi_nombre
    JOIN DROP_TABLE_GROUP.Localidad L 
    ON Cliente_Localidad = L.loca_nombre
    AND L.loca_provincia_id = P.provi_id
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_envios') IS NOT NULL 
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_envios
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_envios
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Envio (envi_id, envi_fecha_programada, envi_fecha_entrega, envi_importe_traslado,
                                        envi_importe_subida, envi_direccion)
    SELECT DISTINCT Envio_Numero AS envi_id, 
                    Envio_Fecha_Programada AS envi_fecha_programada, 
                    Envio_Fecha AS envi_fecha_entrega,
                    Envio_ImporteTraslado AS envi_importe_traslado,
                    Envio_importeSubida AS envi_importe_subida,
                    Cliente_Direccion AS envi_direccion
    FROM gd_esquema.Maestra
    WHERE Envio_Numero IS NOT NULL
END;
GO



IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_sucursales') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_sucursales
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_sucursales
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Sucursal(sucu_id, sucu_localidad_id, sucu_telefono, sucu_direccion, sucu_mail)

    SELECT DISTINCT Sucursal_NroSucursal AS sucu_id,
                    L.loca_id AS sucu_localidad_id,
                    Sucursal_telefono AS sucu_telefono,
                    Sucursal_Direccion AS sucu_direccion,
                    Sucursal_mail AS sucu_mail
    FROM gd_esquema.Maestra
    JOIN DROP_TABLE_GROUP.Localidad L ON Sucursal_Localidad = L.loca_nombre
    JOIN DROP_TABLE_GROUP.Provincia P ON Sucursal_Provincia = P.provi_nombre AND L.loca_provincia_id = P.provi_id
    WHERE Sucursal_NroSucursal IS NOT NULL;
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_estados_pedido') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_estados_pedido
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_estados_pedido
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Estado_Pedido(esta_pedi_estado)

    SELECT DISTINCT ISNULL(Pedido_Estado,'PENDIENTE')
    FROM gd_esquema.Maestra
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_pedidos') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_pedidos
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_pedidos
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Pedido(pedi_id, pedi_sucursal_id, pedi_cliente_id, pedi_fecha, pedi_estado_id, 
                                        pedi_total )

    SELECT DISTINCT Pedido_Numero AS pedi_id,
                    S.sucu_id AS pedi_sucursal_id,
                    C.clie_id AS pedi_cliente_id,
                    Pedido_Fecha AS pedi_fecha,
                    EP.esta_pedi_id AS pedi_estado_id,
                    Pedido_Total AS pedi_total
    FROM gd_esquema.Maestra
    JOIN DROP_TABLE_GROUP.Cliente C ON Cliente_Dni = clie_dni
    JOIN DROP_TABLE_GROUP.Sucursal S ON Sucursal_NroSucursal = S.sucu_id
    JOIN DROP_TABLE_GROUP.Estado_Pedido EP ON Pedido_Estado = EP.esta_pedi_estado
    WHERE Pedido_Numero IS NOT NULL
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_facturas') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_facturas
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_facturas
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Factura(fact_id, fact_fecha_hora, fact_total, fact_envio_id,
                                         fact_cliente_id, fact_sucursal_id)
    SELECT DISTINCT Factura_Numero,
                    Factura_Fecha,
                    Factura_Total,
                    E.envi_id,
                    C.clie_id,
                    S.sucu_id
    FROM gd_esquema.Maestra
    JOIN DROP_TABLE_GROUP.Envio E ON Envio_Numero = E.envi_id
    JOIN DROP_TABLE_GROUP.Cliente C ON Cliente_Dni = C.clie_dni
    JOIN DROP_TABLE_GROUP.Sucursal S ON Sucursal_NroSucursal = S.sucu_id
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_tipo_materiales') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_tipo_materiales
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_tipo_materiales
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Tipo_Material(tipo_mate_nombre)
    SELECT DISTINCT Material_Tipo AS mate_tipo
    FROM gd_esquema.Maestra
    WHERE Material_Tipo IS NOT NULL
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_materiales') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_materiales
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_materiales
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Material(mate_tipo_material_id, mate_nombre, mate_descripcion)
    SELECT DISTINCT TM.tipo_mate_id AS mate_tipo_mate,
                    Material_Nombre AS mate_nombre,
                    Material_Descripcion AS mate_descripcion
    FROM gd_esquema.Maestra M
    JOIN DROP_TABLE_GROUP.Tipo_Material TM ON Material_Tipo = TM.tipo_mate_nombre
    WHERE Material_Tipo IS NOT NULL;
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_telas') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_telas
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_telas
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Tela(mate_id, tela_color, tela_textura, tela_precio)
    SELECT DISTINCT M.mate_id,
                    Tela_Color AS tela_color,
                    Tela_Textura AS tela_textura,
                    Material_Precio AS tela_precio
    FROM gd_esquema.Maestra
    JOIN DROP_TABLE_GROUP.Material M ON Material_Nombre = M.mate_nombre
    JOIN DROP_TABLE_GROUP.Tipo_Material TM ON M.mate_tipo_material_id = TM.tipo_mate_id
    WHERE Tela_Color IS NOT NULL AND Tela_Textura IS NOT NULL;
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_maderas') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_maderas
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_maderas
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Madera(mate_id, made_color, made_dureza, made_precio)
    SELECT DISTINCT M.mate_id,
                    Madera_Color AS made_color,
                    Madera_Dureza AS made_dureza,
                    Material_Precio AS made_precio
    FROM gd_esquema.Maestra
    JOIN DROP_TABLE_GROUP.Material M ON Material_Nombre = M.mate_nombre
    JOIN DROP_TABLE_GROUP.Tipo_Material TM ON M.mate_tipo_material_id = TM.tipo_mate_id
    WHERE Madera_Color IS NOT NULL AND Madera_Dureza IS NOT NULL;
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_rellenos') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_rellenos
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_rellenos
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Relleno(mate_id, rell_densidad, rell_precio)
    SELECT DISTINCT M.mate_id,
                    Relleno_Densidad AS rell_densidad,
                    Material_Precio AS rell_precio
    FROM gd_esquema.Maestra
    JOIN DROP_TABLE_GROUP.Material M ON Material_Nombre = M.mate_nombre
    JOIN DROP_TABLE_GROUP.Tipo_Material TM ON M.mate_tipo_material_id = TM.tipo_mate_id
    WHERE Relleno_Densidad IS NOT NULL;
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_medidas') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_medidas
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_medidas
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Medida(medi_alto, medi_ancho, medi_profundidad, medi_precio_extra)
    SELECT DISTINCT Sillon_Medida_Alto AS medi_alto,
                    Sillon_Medida_Ancho AS medi_ancho,
                    Sillon_Medida_Profundidad AS medi_profundidad,
                    Sillon_Medida_Precio AS medi_precio_extra
    FROM gd_esquema.Maestra
    WHERE Sillon_Medida_Alto IS NOT NULL; --suponiendo que si tiene una medida tiene todas
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_modelos') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_modelos
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_modelos
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Modelo(mode_id, mode_nombre, mode_descripcion, mode_precio_base)
    SELECT DISTINCT Sillon_Modelo_Codigo AS mode_id,
                    Sillon_Modelo AS mode_nombre,
                    Sillon_Modelo_Descripcion AS mode_descripcion,
                    Sillon_Modelo_Precio AS mode_precio_base
    FROM gd_esquema.Maestra
    WHERE Sillon_Modelo_Codigo IS NOT NULL;
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_sillon') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_sillon
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_sillon
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Sillon(sill_id, sill_medida_id, sill_modelo_id, sill_tela_id, sill_madera_id, 
                                        sill_relleno_id, sill_precio_final)
    SELECT DISTINCT
        M.Sillon_Codigo AS sill_id,
        ME.medi_id AS sill_medida_id,
        M.Sillon_Modelo_Codigo AS sill_modelo_id,
        T.mate_id AS sill_tela_id,
        MA.mate_id AS sill_madera_id,
        R.mate_id AS sill_relleno_id,
        ISNULL(ME.medi_precio_extra, 0) +
        ISNULL(MODE.mode_precio_base, 0) +
        ISNULL(T.tela_precio, 0) +
        ISNULL(MA.made_precio, 0) +
        ISNULL(R.rell_precio, 0) AS sill_precio_final

    FROM gd_esquema.Maestra M

    JOIN DROP_TABLE_GROUP.Medida ME 
        ON ME.medi_alto = M.Sillon_Medida_Alto
        AND ME.medi_ancho = M.Sillon_Medida_Ancho
        AND ME.medi_profundidad = M.Sillon_Medida_Profundidad

    JOIN DROP_TABLE_GROUP.Modelo MODE 
        ON MODE.mode_id = M.Sillon_Modelo_Codigo

    LEFT JOIN gd_esquema.Maestra M_Tela 
        ON M_Tela.Sillon_Codigo = M.Sillon_Codigo AND M_Tela.Material_Tipo = 'Tela'
    LEFT JOIN DROP_TABLE_GROUP.Tela T 
        ON T.tela_color = M_Tela.Tela_Color
        AND T.tela_textura = M_Tela.Tela_Textura
        AND T.tela_precio = M_Tela.Material_Precio

    LEFT JOIN gd_esquema.Maestra M_Madera 
        ON M_Madera.Sillon_Codigo = M.Sillon_Codigo AND M_Madera.Material_Tipo = 'Madera'
    LEFT JOIN DROP_TABLE_GROUP.Madera MA 
        ON MA.made_color = M_Madera.Madera_Color
        AND MA.made_dureza = M_Madera.Madera_Dureza
        AND MA.made_precio = M_Madera.Material_Precio

    LEFT JOIN gd_esquema.Maestra M_Relleno 
        ON M_Relleno.Sillon_Codigo = M.Sillon_Codigo AND M_Relleno.Material_Tipo = 'Relleno'
    LEFT JOIN DROP_TABLE_GROUP.Relleno R 
        ON R.rell_densidad = M_Relleno.Relleno_Densidad
        AND R.rell_precio = M_Relleno.Material_Precio

    WHERE M.Sillon_Modelo_Codigo IS NOT NULL
END;
GO    


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_detalles_pedidos') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_detalles_pedidos
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_detalles_pedidos
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Detalle_Pedido(deta_pedi_sillon_id, deta_pedi_pedido_id,
                                                deta_pedi_cantidad, deta_pedi_precio_unitario,
                                                deta_pedi_subtotal)
    SELECT DISTINCT S.sill_id AS deta_pedi_sillon_id,
                    P.pedi_id AS deta_pedi_pedido_id,
                    Detalle_Pedido_Cantidad AS deta_pedi_cantidad,
                    Detalle_Pedido_Precio AS deta_pedi_precio_unitario,
                    Detalle_Pedido_SubTotal AS deta_pedi_subtotal
    FROM gd_esquema.Maestra M
    JOIN DROP_TABLE_GROUP.Sillon S ON S.sill_id = M.Sillon_Codigo
    JOIN DROP_TABLE_GROUP.Pedido P ON P.pedi_id = M.Pedido_Numero
    WHERE Detalle_Pedido_Precio IS NOT NULL
END;
GO

-- INSERT DETALLE_FACTURA
IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_detalles_facturas') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_detalles_facturas
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_detalles_facturas
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Detalle_Factura (deta_fact_factura_id, deta_fact_pedido_id,
                                                  deta_fact_sillon_id, deta_fact_cantidad,
                                                  deta_fact_precio_unitario, deta_fact_subtotal)
    SELECT DISTINCT MF.Factura_Numero,
                    MP.Pedido_Numero,
                    S.sill_id,
                    MF.Detalle_Factura_Cantidad,
                    MF.Detalle_Factura_Precio,
                    MF.Detalle_Factura_SubTotal
    FROM (SELECT DISTINCT Pedido_Numero, Sillon_Codigo, Detalle_Pedido_SubTotal
          FROM gd_esquema.Maestra
          WHERE Sillon_Codigo IS NOT NULL ) MP
    JOIN DROP_TABLE_GROUP.Sillon S ON S.sill_id = MP.Sillon_Codigo
    JOIN gd_esquema.Maestra MF
        ON MF.Pedido_Numero = MP.Pedido_Numero
       AND MF.Detalle_Factura_SubTotal = MP.Detalle_Pedido_SubTotal
       AND MF.Factura_Numero IS NOT NULL
       AND MF.Detalle_Factura_Cantidad IS NOT NULL;
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_pedidos_cancelacion') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_pedidos_cancelacion
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_pedidos_cancelacion
AS
BEGIN
INSERT INTO DROP_TABLE_GROUP.Pedido_Cancelacion(pedi_canc_pedido_id, pedi_canc_fecha, pedi_canc_motivo)

SELECT    P.pedi_id,
        Pedido_Cancelacion_Fecha,
        Pedido_Cancelacion_Motivo
FROM gd_esquema.Maestra
JOIN DROP_TABLE_GROUP.Pedido P ON P.pedi_id = Pedido_Numero
WHERE Pedido_Cancelacion_Fecha IS NOT NULL
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_proveedores') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_proveedores
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_proveedores
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Proveedor(prove_localidad_id, prove_razon_social, prove_cuit, prove_direccion,
                                           prove_telefono, prove_mail)
    SELECT DISTINCT L.loca_id,
                    Proveedor_RazonSocial,
                    Proveedor_Cuit,
                    Proveedor_Direccion,
                    Proveedor_Telefono,
                    Proveedor_Mail
    FROM gd_esquema.Maestra
    JOIN DROP_TABLE_GROUP.Provincia P ON Proveedor_Provincia = P.provi_nombre
    JOIN DROP_TABLE_GROUP.Localidad L ON Proveedor_Localidad = L.loca_nombre
                                      AND L.loca_provincia_id = P.provi_id
    WHERE Proveedor_RazonSocial IS NOT NULL
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_compras') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_compras
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_compras
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Compra(comp_id, comp_fecha, comp_total, comp_sucursal_id,
                                           comp_proveedor_id)
    SELECT DISTINCT Compra_Numero,
                    Compra_Fecha,
                    Compra_Total,
                    Sucursal_NroSucursal,
                    P.prove_id
    FROM gd_esquema.Maestra
    JOIN DROP_TABLE_GROUP.Proveedor P ON Proveedor_Cuit = P.prove_cuit
    WHERE Proveedor_RazonSocial IS NOT NULL
END;
GO


IF OBJECT_ID('DROP_TABLE_GROUP.sp_migrar_detalles_compras') IS NOT NULL
    DROP PROCEDURE DROP_TABLE_GROUP.sp_migrar_detalles_compras
GO
CREATE PROCEDURE DROP_TABLE_GROUP.sp_migrar_detalles_compras
AS
BEGIN
    INSERT INTO DROP_TABLE_GROUP.Detalle_Compra(deta_comp_material_id, deta_comp_compra_id,
                                                deta_comp_precio_unitario, deta_comp_cantidad,
                                                deta_comp_subTotal)
    SELECT DISTINCT M.mate_id,
                    C.comp_id,
                    Detalle_Compra_Precio,
                    Detalle_Compra_Cantidad,
                    Detalle_Compra_SubTotal
    FROM gd_esquema.Maestra
    JOIN DROP_TABLE_GROUP.Compra C ON Compra_Numero = C.comp_id
    JOIN DROP_TABLE_GROUP.Material M ON Material_Nombre = M.mate_nombre
    WHERE Detalle_Compra_Precio IS NOT NULL
END;
GO


-- ---------------------------------- --
-- EJECUCION DE LA MIGRACION DE DATOS --    
-- ---------------------------------- --

BEGIN TRY
PRINT 'Iniciando migracion: sp_migrar_provincias';
EXEC DROP_TABLE_GROUP.sp_migrar_provincias;
PRINT 'Ok: Provincia';

PRINT 'Iniciando migracion: sp_migrar_localidades';
EXEC DROP_TABLE_GROUP.sp_migrar_localidades;
PRINT 'Ok: Localidad';

PRINT 'Iniciando migracion: sp_migrar_clientes';
EXEC DROP_TABLE_GROUP.sp_migrar_clientes;
PRINT 'Ok: Cliente';

PRINT 'Iniciando migracion: sp_migrar_envios';
EXEC DROP_TABLE_GROUP.sp_migrar_envios;
PRINT 'Ok: Envio';

PRINT 'Iniciando migracion: sp_migrar_sucursales';
EXEC DROP_TABLE_GROUP.sp_migrar_sucursales;
PRINT 'Ok: Sucursal';

PRINT 'Iniciando migracion: sp_migrar_estados_pedido';
EXEC DROP_TABLE_GROUP.sp_migrar_estados_pedido;
PRINT 'Ok: Estado Pedido';

PRINT 'Iniciando migracion: sp_migrar_pedidos';
EXEC DROP_TABLE_GROUP.sp_migrar_pedidos;
PRINT 'Ok: Pedido';

PRINT 'Iniciando migracion: sp_migrar_facturas';
EXEC DROP_TABLE_GROUP.sp_migrar_facturas;
PRINT 'Ok: Factura';

PRINT 'Iniciando migracion: sp_migrar_tipo_materiales';
EXEC DROP_TABLE_GROUP.sp_migrar_tipo_materiales;
PRINT 'Ok: Tipo Material';

PRINT 'Iniciando migracion: sp_migrar_materiales';
EXEC DROP_TABLE_GROUP.sp_migrar_materiales;
PRINT 'Ok: Material';

PRINT 'Iniciando migracion: sp_migrar_telas';
EXEC DROP_TABLE_GROUP.sp_migrar_telas;
PRINT 'Ok: Tela';

PRINT 'Iniciando migracion: sp_migrar_maderas';
EXEC DROP_TABLE_GROUP.sp_migrar_maderas;
PRINT 'Ok: Madera';

PRINT 'Iniciando migracion: sp_migrar_rellenos';
EXEC DROP_TABLE_GROUP.sp_migrar_rellenos;
PRINT 'Ok: Relleno';

PRINT 'Iniciando migracion: sp_migrar_medidas';
EXEC DROP_TABLE_GROUP.sp_migrar_medidas;
PRINT 'Ok: Medida';

PRINT 'Iniciando migracion: sp_migrar_modelos';
EXEC DROP_TABLE_GROUP.sp_migrar_modelos;
PRINT 'Ok: Modelo';

PRINT 'Iniciando migracion: sp_migrar_sillon';
EXEC DROP_TABLE_GROUP.sp_migrar_sillon;
PRINT 'Ok: Sillon';

PRINT 'Iniciando migracion: sp_migrar_detalles_pedidos';
EXEC DROP_TABLE_GROUP.sp_migrar_detalles_pedidos;
PRINT 'Ok: Detalle Pedido';

PRINT 'Iniciando migracion: sp_migrar_detalles_facturas';
EXEC DROP_TABLE_GROUP.sp_migrar_detalles_facturas;
PRINT 'Ok: Detalle Factura';

PRINT 'Iniciando migracion: sp_migrar_pedidos_cancelacion';
EXEC DROP_TABLE_GROUP.sp_migrar_pedidos_cancelacion;
PRINT 'Ok: Pedido Cancelacion';

PRINT 'Iniciando migracion: sp_migrar_proveedores';
EXEC DROP_TABLE_GROUP.sp_migrar_proveedores;
PRINT 'Ok: Proveedor';

PRINT 'Iniciando migracion: sp_migrar_compras';
EXEC DROP_TABLE_GROUP.sp_migrar_compras;
PRINT 'Ok: Compra';

PRINT 'Iniciando migracion: sp_migrar_detalles_compras';
EXEC DROP_TABLE_GROUP.sp_migrar_detalles_compras;
PRINT 'Ok: Detalle Compra';

END TRY
BEGIN CATCH
    PRINT 'Error en la migración.';
    PRINT 'Procedimiento: ' + ERROR_PROCEDURE();
    PRINT 'Mensaje: ' + ERROR_MESSAGE();
    THROW; 
END CATCH;


