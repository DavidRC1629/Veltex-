/*
  VELTEX | SQL Server | Esquema del Data Mart de ventas
  Columnas, tipos, llaves e índice extraídos de Veltex_DW_ETL_Prueba.
  Incluye las cinco dimensiones, Fact_Ventas, staging y dos tablas de rutas.
  Excluye objetos de diagramas y la tabla auxiliar del ensayo de una venta.

  Abra este archivo en SSMS y ejecute todo el script si desea crear una
  copia del esquema en Veltex_DW_Esquema. No borra ni cambia las bases
  Veltex_DW, Veltex_DW_ETL_Prueba ni el origen Oracle (MARKET_VELTEX).
  Requiere permiso para crear una base de datos si la copia aún no existe.

  Solo el calendario se genera aquí (2 191 fechas, 2021 a 2026).
  Las ventas no vienen incluidas: las carga el proyecto SSIS desde Oracle.
  El paquete actual sigue apuntando a Veltex_DW_ETL_Prueba y tiene una
  validación de destino. No queda conectado automáticamente a esta copia.
*/

USE [master];
GO
IF DB_ID(N'Veltex_DW_Esquema') IS NULL
    EXEC (N'CREATE DATABASE [Veltex_DW_Esquema] COLLATE Modern_Spanish_CI_AS;');
GO

USE [Veltex_DW_Esquema];
GO
IF DB_NAME() <> N'Veltex_DW_Esquema'
    THROW 51001, N'Ejecución permitida solo en Veltex_DW_Esquema.', 1;
IF EXISTS (SELECT 1 FROM sys.tables WHERE is_ms_shipped = 0)
    THROW 51002, N'La base de destino ya tiene tablas. No se hizo ningún cambio.', 1;

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE [dbo].[Dim_Cliente] (
        [id_cliente] [int] NOT NULL,
        [tipo_documento] [varchar](20) COLLATE Modern_Spanish_CI_AS NULL,
        [num_documento] [varchar](15) COLLATE Modern_Spanish_CI_AS NULL,
        [nombre_razon_social] [varchar](120) COLLATE Modern_Spanish_CI_AS NULL,
        [tipo_cliente] [varchar](30) COLLATE Modern_Spanish_CI_AS NULL,
        [ciudad] [varchar](50) COLLATE Modern_Spanish_CI_AS NULL,
        CONSTRAINT [PK__Dim_Clie__677F38F5F588E54E] PRIMARY KEY CLUSTERED ([id_cliente] ASC)
    );

    CREATE TABLE [dbo].[Dim_Comprobante] (
        [id_comprobante] [int] IDENTITY(1,1) NOT NULL,
        [tipo_comprobante] [varchar](15) COLLATE Modern_Spanish_CI_AS NULL,
        [serie_numero] [varchar](20) COLLATE Modern_Spanish_CI_AS NULL,
        CONSTRAINT [PK__Dim_Comp__55E5E240028B525C] PRIMARY KEY CLUSTERED ([id_comprobante] ASC)
    );

    CREATE TABLE [dbo].[Dim_Producto] (
        [id_producto] [int] NOT NULL,
        [codigo_sku] [varchar](20) COLLATE Modern_Spanish_CI_AS NULL,
        [nombre_producto] [varchar](100) COLLATE Modern_Spanish_CI_AS NULL,
        [nombre_categoria] [varchar](50) COLLATE Modern_Spanish_CI_AS NULL,
        [linea_produccion] [varchar](50) COLLATE Modern_Spanish_CI_AS NULL,
        [tipo_tejido_diseno] [varchar](60) COLLATE Modern_Spanish_CI_AS NULL,
        [medida_talla] [varchar](30) COLLATE Modern_Spanish_CI_AS NULL,
        [costo_unitario] [decimal](10,2) NULL,
        [precio_venta] [decimal](10,2) NULL,
        CONSTRAINT [PK__Dim_Prod__FF341C0D4B325CC1] PRIMARY KEY CLUSTERED ([id_producto] ASC)
    );

    CREATE TABLE [dbo].[Dim_Tiempo] (
        [id_tiempo] [int] NOT NULL,
        [fecha] [date] NULL,
        [anio] [int] NULL,
        [trimestre] [int] NULL,
        [mes] [int] NULL,
        [nombre_mes] [varchar](20) COLLATE Modern_Spanish_CI_AS NULL,
        [dia] [int] NULL,
        [nombre_dia] [varchar](20) COLLATE Modern_Spanish_CI_AS NULL,
        CONSTRAINT [PK__Dim_Tiem__7C0907EA1B5DF729] PRIMARY KEY CLUSTERED ([id_tiempo] ASC)
    );

    CREATE TABLE [dbo].[Dim_Trabajador] (
        [id_trabajador] [int] NOT NULL,
        [dni] [varchar](8) COLLATE Modern_Spanish_CI_AS NULL,
        [nombres_completos] [varchar](100) COLLATE Modern_Spanish_CI_AS NULL,
        [cargo] [varchar](60) COLLATE Modern_Spanish_CI_AS NULL,
        [area] [varchar](60) COLLATE Modern_Spanish_CI_AS NULL,
        [fecha_ingreso] [date] NULL,
        CONSTRAINT [PK__Dim_Trab__767D20B2C6380FFB] PRIMARY KEY CLUSTERED ([id_trabajador] ASC)
    );

    CREATE TABLE [dbo].[ETL_Ruta_Ventas_Existentes] (
        [id_venta] [bigint] NOT NULL,
        CONSTRAINT [PK__ETL_Ruta__459533BF8A7DBAE8] PRIMARY KEY CLUSTERED ([id_venta] ASC)
    );

    CREATE TABLE [dbo].[ETL_Ruta_Ventas_Nuevas] (
        [id_venta] [bigint] NOT NULL,
        CONSTRAINT [PK__ETL_Ruta__459533BFEC2CAF70] PRIMARY KEY CLUSTERED ([id_venta] ASC)
    );

    CREATE TABLE [dbo].[Fact_Ventas] (
        [id_venta] [int] NOT NULL,
        [id_producto] [int] NULL,
        [id_cliente] [int] NULL,
        [id_vendedor] [int] NULL,
        [id_operario_produccion] [int] NULL,
        [id_tiempo] [int] NULL,
        [id_comprobante] [int] NULL,
        [cantidad] [int] NULL,
        [precio_unitario] [decimal](10,2) NULL,
        [costo_unitario] [decimal](10,2) NULL,
        [subtotal] [decimal](10,2) NULL,
        [igv] [decimal](10,2) NULL,
        [total_linea] [decimal](10,2) NULL,
        CONSTRAINT [PK__Fact_Ven__459533BFC816D25B] PRIMARY KEY CLUSTERED ([id_venta] ASC)
    );

    CREATE TABLE [dbo].[Stg_Fact_Ventas] (
        [id_venta] [int] NOT NULL,
        [id_producto] [int] NULL,
        [id_cliente] [int] NULL,
        [id_vendedor] [int] NULL,
        [id_operario_produccion] [int] NULL,
        [fecha_venta] [date] NULL,
        [tipo_comprobante] [varchar](15) COLLATE Modern_Spanish_CI_AS NULL,
        [serie_numero] [varchar](20) COLLATE Modern_Spanish_CI_AS NULL,
        [cantidad] [int] NULL,
        [precio_unitario] [decimal](10,2) NULL,
        [costo_unitario] [decimal](10,2) NULL,
        [subtotal] [decimal](10,2) NULL,
        [igv] [decimal](10,2) NULL,
        [total_linea] [decimal](10,2) NULL
    );

    CREATE UNIQUE NONCLUSTERED INDEX [UX_Dim_Comprobante_Documento] ON [dbo].[Dim_Comprobante] ([tipo_comprobante] ASC, [serie_numero] ASC);

    -- La dimensión Trabajador se relaciona únicamente por id_vendedor.
    -- id_operario_produccion se conserva como atributo, sin una segunda FK.
    ALTER TABLE [dbo].[Fact_Ventas] WITH CHECK ADD CONSTRAINT [FK__Fact_Vent__id_pr__2E1BDC42]
        FOREIGN KEY ([id_producto]) REFERENCES [dbo].[Dim_Producto] ([id_producto]);
    ALTER TABLE [dbo].[Fact_Ventas] WITH CHECK ADD CONSTRAINT [FK__Fact_Vent__id_cl__2F10007B]
        FOREIGN KEY ([id_cliente]) REFERENCES [dbo].[Dim_Cliente] ([id_cliente]);
    ALTER TABLE [dbo].[Fact_Ventas] WITH CHECK ADD CONSTRAINT [FK__Fact_Vent__id_ve__300424B4]
        FOREIGN KEY ([id_vendedor]) REFERENCES [dbo].[Dim_Trabajador] ([id_trabajador]);
    ALTER TABLE [dbo].[Fact_Ventas] WITH CHECK ADD CONSTRAINT [FK__Fact_Vent__id_ti__31EC6D26]
        FOREIGN KEY ([id_tiempo]) REFERENCES [dbo].[Dim_Tiempo] ([id_tiempo]);
    ALTER TABLE [dbo].[Fact_Ventas] WITH CHECK ADD CONSTRAINT [FK__Fact_Vent__id_co__32E0915F]
        FOREIGN KEY ([id_comprobante]) REFERENCES [dbo].[Dim_Comprobante] ([id_comprobante]);

    -- Semilla de Dim_Tiempo. El idioma se fija para conservar los nombres
    -- tal como están en Veltex (January, Monday, etc.), no según el usuario.
    DECLARE @IdiomaAnterior sysname = @@LANGUAGE;
    SET LANGUAGE us_english;
    ;WITH Calendario AS (
        SELECT CONVERT(date, '20210101', 112) AS fecha
        UNION ALL
        SELECT DATEADD(day, 1, fecha)
        FROM Calendario
        WHERE fecha < CONVERT(date, '20261231', 112)
    )
    INSERT INTO dbo.Dim_Tiempo
        (id_tiempo, fecha, anio, trimestre, mes, nombre_mes, dia, nombre_dia)
    SELECT CONVERT(int, CONVERT(char(8), fecha, 112)),
           fecha, YEAR(fecha), DATEPART(quarter, fecha),
           MONTH(fecha), DATENAME(month, fecha), DAY(fecha), DATENAME(weekday, fecha)
    FROM Calendario
    OPTION (MAXRECURSION 0);
    SET LANGUAGE @IdiomaAnterior;

    IF (SELECT COUNT(*) FROM dbo.Dim_Tiempo) <> 2191
        THROW 51003, N'El calendario no tiene las 2 191 fechas esperadas.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

-- Resultado al crear la copia: 2 191 fechas, 0 ventas.
SELECT COUNT(*) AS fechas_calendario, MIN(fecha) AS desde, MAX(fecha) AS hasta
FROM dbo.Dim_Tiempo;

SELECT COUNT(*) AS filas, COUNT(DISTINCT id_venta) AS ventas_distintas,
       COALESCE(SUM(subtotal),0) AS ventas_sin_igv
FROM dbo.Fact_Ventas;

/*
  Validación de la base ya cargada (ejecutar únicamente este SELECT):
  SELECT COUNT(*) AS filas, COUNT(DISTINCT id_venta) AS ventas_distintas,
         SUM(subtotal) AS ventas_sin_igv
  FROM Veltex_DW_ETL_Prueba.dbo.Fact_Ventas;

  Referencia observada al documentar: 75 000 filas, 75 000 ventas distintas
  y S/ 56 925 504,74 de subtotal.
*/
