
-- ============================================================
-- PROYECTO: VALEXPRESS
-- BASE DE DATOS: ValExpressDB
-- MOTOR: SQL SERVER 2022
-- 7 TABLAS MAESTRAS + 5 TRANSACCIONALES
-- ============================================================

USE master;
GO

IF DB_ID('ValExpressDB') IS NULL
    CREATE DATABASE ValExpressDB;
GO

USE ValExpressDB;
GO

-- ============================================================
-- 1. TABLAS MAESTRAS
-- ============================================================

-- 1.1 CLIENTE
IF OBJECT_ID('dbo.cliente', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.cliente (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        tipo_documento VARCHAR(10) NOT NULL,
        numero_documento VARCHAR(11) NOT NULL UNIQUE,
        nombres VARCHAR(100) NOT NULL,
        apellidos VARCHAR(100) NOT NULL,
        telefono VARCHAR(9),
        correo VARCHAR(150),
        direccion VARCHAR(250),
        fecha_registro DATETIME2 DEFAULT SYSDATETIME(),
        estado BIT DEFAULT 1
    );
END;
GO

-- 1.2 USUARIO
IF OBJECT_ID('dbo.usuario', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.usuario (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        nombres VARCHAR(100) NOT NULL,
        apellidos VARCHAR(100) NOT NULL,
        correo VARCHAR(150) NOT NULL UNIQUE,
        username VARCHAR(50) NOT NULL UNIQUE,
        password VARCHAR(255) NOT NULL,
        rol VARCHAR(30) NOT NULL,
        fecha_registro DATETIME2 DEFAULT SYSDATETIME(),
        estado BIT DEFAULT 1
    );
END;
GO

-- 1.3 TIPO DE SERVICIO
IF OBJECT_ID('dbo.tipo_servicio', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tipo_servicio (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        nombre VARCHAR(100) NOT NULL UNIQUE,
        descripcion VARCHAR(250),
        precio_base DECIMAL(10,2) NOT NULL DEFAULT 0,
        estado BIT DEFAULT 1
    );
END;
GO

-- 1.4 DEPARTAMENTO
IF OBJECT_ID('dbo.departamento', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.departamento (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        nombre VARCHAR(100) NOT NULL UNIQUE,
        estado BIT DEFAULT 1
    );
END;
GO

-- 1.5 PROVINCIA
IF OBJECT_ID('dbo.provincia', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.provincia (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        departamento_id BIGINT NOT NULL,
        nombre VARCHAR(100) NOT NULL,
        estado BIT DEFAULT 1,

        CONSTRAINT FK_provincia_departamento
        FOREIGN KEY (departamento_id)
        REFERENCES dbo.departamento(id)
    );
END;
GO

-- 1.6 DISTRITO
IF OBJECT_ID('dbo.distrito', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.distrito (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        provincia_id BIGINT NOT NULL,
        nombre VARCHAR(100) NOT NULL,
        estado BIT DEFAULT 1,

        CONSTRAINT FK_distrito_provincia
        FOREIGN KEY (provincia_id)
        REFERENCES dbo.provincia(id)
    );
END;
GO

-- 1.7 ESTADO DE ENVIO
IF OBJECT_ID('dbo.estado_envio', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.estado_envio (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        nombre VARCHAR(30) NOT NULL UNIQUE,
        descripcion VARCHAR(150)
    );
END;
GO

-- ============================================================
-- 2. TABLAS TRANSACCIONALES
-- ============================================================

-- 2.1 ENVIO
-- Conserva los campos utilizados por la entidad Java actual.

IF OBJECT_ID('dbo.envio', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.envio (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        codigo_seguimiento VARCHAR(50) NOT NULL UNIQUE,

        remitente VARCHAR(150) NOT NULL,
        destinatario VARCHAR(150) NOT NULL,
        documento_destinatario VARCHAR(11) NOT NULL,
        telefono_contacto VARCHAR(9) NOT NULL,

        peso_kg DECIMAL(10,2) NOT NULL,
        tipo_servicio VARCHAR(100) NOT NULL,

        departamento VARCHAR(100) NOT NULL,
        provincia VARCHAR(100) NOT NULL,
        distrito VARCHAR(100) NOT NULL,
        direccion_entrega VARCHAR(250) NOT NULL,

        estado_envio VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE',
        fecha_registro DATETIME2 DEFAULT SYSDATETIME(),
        estado_registro VARCHAR(30) DEFAULT 'ACTIVO',

        cliente_id BIGINT NULL,
        usuario_id BIGINT NULL,
        tipo_servicio_id BIGINT NULL,
        distrito_id BIGINT NULL,
        estado_envio_id BIGINT NULL,

        CONSTRAINT CK_envio_peso
        CHECK (peso_kg > 0 AND peso_kg <= 100),

        CONSTRAINT CK_envio_estado
        CHECK (estado_envio IN (
            'PENDIENTE',
            'EN_TRANSITO',
            'ENTREGADO',
            'CANCELADO'
        )),

        CONSTRAINT CK_envio_registro
        CHECK (estado_registro IN ('ACTIVO','INACTIVO')),

        CONSTRAINT FK_envio_cliente
        FOREIGN KEY (cliente_id) REFERENCES dbo.cliente(id),

        CONSTRAINT FK_envio_usuario
        FOREIGN KEY (usuario_id) REFERENCES dbo.usuario(id),

        CONSTRAINT FK_envio_tipo_servicio
        FOREIGN KEY (tipo_servicio_id)
        REFERENCES dbo.tipo_servicio(id),

        CONSTRAINT FK_envio_distrito
        FOREIGN KEY (distrito_id) REFERENCES dbo.distrito(id),

        CONSTRAINT FK_envio_estado
        FOREIGN KEY (estado_envio_id)
        REFERENCES dbo.estado_envio(id)
    );
END;
GO

-- Agregar relaciones si envio ya existía
IF COL_LENGTH('dbo.envio', 'cliente_id') IS NULL
    ALTER TABLE dbo.envio ADD cliente_id BIGINT NULL;
GO

IF COL_LENGTH('dbo.envio', 'usuario_id') IS NULL
    ALTER TABLE dbo.envio ADD usuario_id BIGINT NULL;
GO

IF COL_LENGTH('dbo.envio', 'tipo_servicio_id') IS NULL
    ALTER TABLE dbo.envio ADD tipo_servicio_id BIGINT NULL;
GO

IF COL_LENGTH('dbo.envio', 'distrito_id') IS NULL
    ALTER TABLE dbo.envio ADD distrito_id BIGINT NULL;
GO

IF COL_LENGTH('dbo.envio', 'estado_envio_id') IS NULL
    ALTER TABLE dbo.envio ADD estado_envio_id BIGINT NULL;
GO

-- 2.2 DETALLE DE ENVIO
IF OBJECT_ID('dbo.detalle_envio', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.detalle_envio (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        envio_id BIGINT NOT NULL,
        descripcion VARCHAR(250) NOT NULL,
        cantidad INT NOT NULL DEFAULT 1,
        peso DECIMAL(10,2),
        observaciones VARCHAR(500),

        CONSTRAINT FK_detalle_envio
        FOREIGN KEY (envio_id) REFERENCES dbo.envio(id),

        CONSTRAINT CK_detalle_cantidad CHECK (cantidad > 0)
    );
END;
GO

-- 2.3 SEGUIMIENTO DE ENVIO
IF OBJECT_ID('dbo.seguimiento_envio', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.seguimiento_envio (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        envio_id BIGINT NOT NULL,
        estado_envio_id BIGINT NOT NULL,
        ubicacion VARCHAR(200),
        descripcion VARCHAR(300),
        fecha_movimiento DATETIME2 DEFAULT SYSDATETIME(),

        CONSTRAINT FK_seguimiento_envio
        FOREIGN KEY (envio_id) REFERENCES dbo.envio(id),

        CONSTRAINT FK_seguimiento_estado
        FOREIGN KEY (estado_envio_id)
        REFERENCES dbo.estado_envio(id)
    );
END;
GO

-- 2.4 PAGO
IF OBJECT_ID('dbo.pago', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.pago (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        envio_id BIGINT NOT NULL,
        monto DECIMAL(10,2) NOT NULL,
        metodo_pago VARCHAR(50) NOT NULL,
        estado_pago VARCHAR(30) NOT NULL DEFAULT 'PENDIENTE',
        fecha_pago DATETIME2 DEFAULT SYSDATETIME(),
        referencia VARCHAR(100),

        CONSTRAINT FK_pago_envio
        FOREIGN KEY (envio_id) REFERENCES dbo.envio(id),

        CONSTRAINT CK_pago_monto CHECK (monto >= 0),

        CONSTRAINT CK_pago_estado
        CHECK (estado_pago IN (
            'PENDIENTE',
            'PAGADO',
            'ANULADO'
        ))
    );
END;
GO

-- 2.5 COMPROBANTE
IF OBJECT_ID('dbo.comprobante', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.comprobante (
        id BIGINT IDENTITY(1,1) PRIMARY KEY,
        envio_id BIGINT NOT NULL,
        numero_comprobante VARCHAR(50) NOT NULL UNIQUE,
        tipo_comprobante VARCHAR(30) NOT NULL,
        fecha_emision DATETIME2 DEFAULT SYSDATETIME(),
        subtotal DECIMAL(10,2) NOT NULL,
        igv DECIMAL(10,2) NOT NULL DEFAULT 0,
        total DECIMAL(10,2) NOT NULL,

        CONSTRAINT FK_comprobante_envio
        FOREIGN KEY (envio_id) REFERENCES dbo.envio(id),

        CONSTRAINT CK_comprobante_total
        CHECK (subtotal >= 0 AND igv >= 0 AND total >= 0)
    );
END;
GO

-- ============================================================
-- 3. INSERTAR DATOS MAESTROS
-- ============================================================

IF NOT EXISTS (SELECT 1 FROM dbo.tipo_servicio)
BEGIN
    INSERT INTO dbo.tipo_servicio
        (nombre, descripcion, precio_base)
    VALUES
        ('EXPRESS', 'Entrega prioritaria', 25.00),
        ('ESTANDAR', 'Entrega regular', 15.00),
        ('ECONOMICO', 'Entrega económica', 10.00);
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.estado_envio)
BEGIN
    INSERT INTO dbo.estado_envio (nombre, descripcion)
    VALUES
        ('PENDIENTE', 'Envío registrado'),
        ('EN_TRANSITO', 'Envío en camino'),
        ('ENTREGADO', 'Envío entregado'),
        ('CANCELADO', 'Envío cancelado');
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.departamento)
BEGIN
    INSERT INTO dbo.departamento (nombre)
    VALUES
        ('Lima'),
        ('Arequipa'),
        ('Cusco'),
        ('Piura'),
        ('La Libertad'),
        ('Lambayeque'),
        ('Junin'),
        ('Ica');
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.provincia)
BEGIN
    INSERT INTO dbo.provincia (departamento_id, nombre)
    SELECT d.id, v.nombre
    FROM (VALUES
        ('Lima','Lima'),
        ('Arequipa','Arequipa'),
        ('Cusco','Cusco'),
        ('Piura','Piura'),
        ('La Libertad','Trujillo'),
        ('Lambayeque','Chiclayo'),
        ('Junin','Huancayo'),
        ('Ica','Ica')
    ) v(departamento, nombre)
    INNER JOIN dbo.departamento d
        ON d.nombre = v.departamento;
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.distrito)
BEGIN
    INSERT INTO dbo.distrito (provincia_id, nombre)
    SELECT p.id, v.distrito
    FROM (VALUES
        ('Lima','Miraflores'),
        ('Lima','Surco'),
        ('Lima','San Isidro'),
        ('Arequipa','Cayma'),
        ('Cusco','Wanchaq'),
        ('Piura','Castilla'),
        ('Trujillo','Trujillo'),
        ('Chiclayo','Chiclayo'),
        ('Huancayo','Huancayo'),
        ('Ica','Ica')
    ) v(provincia, distrito)
    INNER JOIN dbo.provincia p
        ON p.nombre = v.provincia;
END;
GO

-- ============================================================
-- 4. INDICES
-- ============================================================

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_envio_estado'
    AND object_id = OBJECT_ID('dbo.envio')
)
    CREATE INDEX IX_envio_estado
    ON dbo.envio(estado_envio);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_envio_fecha'
    AND object_id = OBJECT_ID('dbo.envio')
)
    CREATE INDEX IX_envio_fecha
    ON dbo.envio(fecha_registro);
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_seguimiento_envio'
    AND object_id = OBJECT_ID('dbo.seguimiento_envio')
)
    CREATE INDEX IX_seguimiento_envio
    ON dbo.seguimiento_envio(envio_id);
GO

-- ============================================================
-- 5. CONSULTAS PARA EVIDENCIAS DEL PROYECTO
-- ============================================================

-- 5.1 VER TODAS LAS TABLAS
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

-- 5.2 VER TABLAS MAESTRAS
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
AND TABLE_NAME IN (
    'cliente',
    'usuario',
    'tipo_servicio',
    'departamento',
    'provincia',
    'distrito',
    'estado_envio'
)
ORDER BY TABLE_NAME;
GO

-- 5.3 VER TABLAS TRANSACCIONALES
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
AND TABLE_NAME IN (
    'envio',
    'detalle_envio',
    'seguimiento_envio',
    'pago',
    'comprobante'
)
ORDER BY TABLE_NAME;
GO

-- 5.4 VER COLUMNAS Y TIPOS DE DATOS
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO

-- 5.5 VER CLAVES PRIMARIAS
SELECT
    TABLE_NAME,
    COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE CONSTRAINT_NAME IN (
    SELECT CONSTRAINT_NAME
    FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
    WHERE CONSTRAINT_TYPE = 'PRIMARY KEY'
)
ORDER BY TABLE_NAME;
GO

-- 5.6 VER CLAVES FORANEAS Y RELACIONES
SELECT
    fk.name AS nombre_relacion,
    OBJECT_NAME(fk.parent_object_id) AS tabla_origen,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id)
        AS columna_origen,
    OBJECT_NAME(fk.referenced_object_id) AS tabla_destino,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id)
        AS columna_destino
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
ORDER BY tabla_origen;
GO

-- 5.7 VER INDICES
SELECT
    OBJECT_NAME(object_id) AS tabla,
    name AS indice,
    type_desc AS tipo
FROM sys.indexes
WHERE object_id IN (
    SELECT object_id
    FROM sys.tables
)
AND name IS NOT NULL
ORDER BY tabla;
GO

-- 5.8 VER RESTRICCIONES
SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
ORDER BY TABLE_NAME;
GO

-- 5.9 CONSULTAR SERVICIOS
SELECT * FROM dbo.tipo_servicio;
GO

-- 5.10 CONSULTAR ESTADOS
SELECT * FROM dbo.estado_envio;
GO

-- 5.11 CONSULTAR UBICACIONES
SELECT
    d.nombre AS departamento,
    p.nombre AS provincia,
    di.nombre AS distrito
FROM dbo.distrito di
INNER JOIN dbo.provincia p ON di.provincia_id = p.id
INNER JOIN dbo.departamento d ON p.departamento_id = d.id
ORDER BY d.nombre, p.nombre, di.nombre;
GO

-- 5.12 CONSULTAR ENVIOS
SELECT * FROM dbo.envio;
GO

-- 5.13 CONSULTAR DETALLES
SELECT * FROM dbo.detalle_envio;
GO

-- 5.14 CONSULTAR SEGUIMIENTOS
SELECT * FROM dbo.seguimiento_envio;
GO

-- 5.15 CONSULTAR PAGOS
SELECT * FROM dbo.pago;
GO

-- 5.16 CONSULTAR COMPROBANTES
SELECT * FROM dbo.comprobante;
GO

-- 5.17 RESUMEN DE TABLAS CREADAS
SELECT
    (SELECT COUNT(*) FROM sys.tables) AS total_tablas,
    (SELECT COUNT(*) FROM dbo.tipo_servicio) AS tipos_servicio,
    (SELECT COUNT(*) FROM dbo.estado_envio) AS estados_envio,
    (SELECT COUNT(*) FROM dbo.departamento) AS departamentos,
    (SELECT COUNT(*) FROM dbo.provincia) AS provincias,
    (SELECT COUNT(*) FROM dbo.distrito) AS distritos;

GO

PRINT 'VALEXPRESS: ESTRUCTURA DE BASE DE DATOS CREADA';
GO
