/*
===============================================================================
PROYECTO: VALEXPRESS
BASE DE DATOS: ValExpressDB
MOTOR: Microsoft SQL Server 2022
OBJETIVO:
  1. Diseñar la estructura física: tablas maestras y transaccionales.
  2. Definir PK, FK, UNIQUE, CHECK, DEFAULT e índices.
  3. Documentar el diccionario de datos mediante consultas al catálogo.
  4. Insertar al menos 10 registros en una tabla maestra.
  5. Demostrar INSERT, UPDATE, listado y eliminación lógica.
  6. Consultar información relacionada mediante JOIN y una vista.

IMPORTANTE:
  - Este script NO elimina la base de datos ni sus tablas.
  - Está preparado para una base nueva o para continuar una instalación
    compatible con la estructura de ValExpress.
  - Ejecútalo completo en SQL Server Management Studio (SSMS).
===============================================================================
*/

USE master;
GO

IF DB_ID(N'ValExpressDB') IS NULL
BEGIN
    CREATE DATABASE ValExpressDB;
END;
GO

USE ValExpressDB;
GO

/*=============================================================================
  1. TABLAS MAESTRAS
  Son tablas que almacenan información de referencia reutilizable.
=============================================================================*/

-- 1.1 CLIENTE
IF OBJECT_ID(N'dbo.cliente', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.cliente
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_cliente PRIMARY KEY,
        tipo_documento VARCHAR(10) NOT NULL,
        numero_documento VARCHAR(11) NOT NULL,
        nombres VARCHAR(100) NOT NULL,
        apellidos VARCHAR(100) NOT NULL,
        telefono VARCHAR(9) NULL,
        correo VARCHAR(150) NULL,
        direccion VARCHAR(250) NULL,
        fecha_registro DATETIME2(0) NOT NULL
            CONSTRAINT DF_cliente_fecha DEFAULT SYSDATETIME(),
        estado BIT NOT NULL
            CONSTRAINT DF_cliente_estado DEFAULT 1,
        CONSTRAINT UQ_cliente_documento UNIQUE (numero_documento),
        CONSTRAINT CK_cliente_documento
            CHECK (tipo_documento IN ('DNI','CE','RUC','PASAPORTE'))
    );
END;
GO

-- 1.2 USUARIO (personal que registra y administra envíos)
IF OBJECT_ID(N'dbo.usuario', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.usuario
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_usuario PRIMARY KEY,
        nombres VARCHAR(100) NOT NULL,
        apellidos VARCHAR(100) NOT NULL,
        correo VARCHAR(150) NOT NULL,
        username VARCHAR(50) NOT NULL,
        password VARCHAR(255) NOT NULL, -- almacenar hash, nunca texto plano
        rol VARCHAR(30) NOT NULL,
        fecha_registro DATETIME2(0) NOT NULL
            CONSTRAINT DF_usuario_fecha DEFAULT SYSDATETIME(),
        estado BIT NOT NULL
            CONSTRAINT DF_usuario_estado DEFAULT 1,
        CONSTRAINT UQ_usuario_correo UNIQUE (correo),
        CONSTRAINT UQ_usuario_username UNIQUE (username),
        CONSTRAINT CK_usuario_rol
            CHECK (rol IN ('ADMINISTRADOR','OPERADOR','REPARTIDOR'))
    );
END;
GO

-- 1.3 TIPO DE SERVICIO
IF OBJECT_ID(N'dbo.tipo_servicio', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tipo_servicio
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_tipo_servicio PRIMARY KEY,
        nombre VARCHAR(100) NOT NULL,
        descripcion VARCHAR(250) NULL,
        precio_base DECIMAL(10,2) NOT NULL
            CONSTRAINT DF_tipo_servicio_precio DEFAULT 0,
        estado BIT NOT NULL
            CONSTRAINT DF_tipo_servicio_estado DEFAULT 1,
        CONSTRAINT UQ_tipo_servicio_nombre UNIQUE (nombre),
        CONSTRAINT CK_tipo_servicio_precio CHECK (precio_base >= 0)
    );
END;
GO

-- 1.4 DEPARTAMENTO
IF OBJECT_ID(N'dbo.departamento', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.departamento
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_departamento PRIMARY KEY,
        nombre VARCHAR(100) NOT NULL,
        estado BIT NOT NULL
            CONSTRAINT DF_departamento_estado DEFAULT 1,
        CONSTRAINT UQ_departamento_nombre UNIQUE (nombre)
    );
END;
GO

-- 1.5 PROVINCIA
IF OBJECT_ID(N'dbo.provincia', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.provincia
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_provincia PRIMARY KEY,
        departamento_id BIGINT NOT NULL,
        nombre VARCHAR(100) NOT NULL,
        estado BIT NOT NULL
            CONSTRAINT DF_provincia_estado DEFAULT 1,
        CONSTRAINT FK_provincia_departamento
            FOREIGN KEY (departamento_id) REFERENCES dbo.departamento(id),
        CONSTRAINT UQ_provincia_departamento_nombre
            UNIQUE (departamento_id, nombre)
    );
END;
GO

-- 1.6 DISTRITO
IF OBJECT_ID(N'dbo.distrito', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.distrito
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_distrito PRIMARY KEY,
        provincia_id BIGINT NOT NULL,
        nombre VARCHAR(100) NOT NULL,
        estado BIT NOT NULL
            CONSTRAINT DF_distrito_estado DEFAULT 1,
        CONSTRAINT FK_distrito_provincia
            FOREIGN KEY (provincia_id) REFERENCES dbo.provincia(id),
        CONSTRAINT UQ_distrito_provincia_nombre
            UNIQUE (provincia_id, nombre)
    );
END;
GO

-- 1.7 ESTADO DE ENVÍO
IF OBJECT_ID(N'dbo.estado_envio', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.estado_envio
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_estado_envio PRIMARY KEY,
        nombre VARCHAR(30) NOT NULL,
        descripcion VARCHAR(150) NULL,
        CONSTRAINT UQ_estado_envio_nombre UNIQUE (nombre)
    );
END;
GO

/*=============================================================================
  2. TABLAS TRANSACCIONALES
  Registran operaciones y movimientos del proceso de envío.
=============================================================================*/

-- 2.1 ENVÍO
IF OBJECT_ID(N'dbo.envio', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.envio
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_envio PRIMARY KEY,
        codigo_seguimiento VARCHAR(50) NOT NULL,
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
        estado_envio VARCHAR(30) NOT NULL
            CONSTRAINT DF_envio_estado_texto DEFAULT 'PENDIENTE',
        fecha_registro DATETIME2(0) NOT NULL
            CONSTRAINT DF_envio_fecha DEFAULT SYSDATETIME(),
        estado_registro VARCHAR(30) NOT NULL
            CONSTRAINT DF_envio_registro DEFAULT 'ACTIVO',
        cliente_id BIGINT NULL,
        usuario_id BIGINT NULL,
        tipo_servicio_id BIGINT NULL,
        distrito_id BIGINT NULL,
        estado_envio_id BIGINT NULL,
        CONSTRAINT UQ_envio_codigo UNIQUE (codigo_seguimiento),
        CONSTRAINT CK_envio_peso CHECK (peso_kg > 0 AND peso_kg <= 100),
        CONSTRAINT CK_envio_estado CHECK
            (estado_envio IN ('PENDIENTE','EN_TRANSITO','ENTREGADO','CANCELADO')),
        CONSTRAINT CK_envio_registro CHECK
            (estado_registro IN ('ACTIVO','INACTIVO')),
        CONSTRAINT FK_envio_cliente
            FOREIGN KEY (cliente_id) REFERENCES dbo.cliente(id),
        CONSTRAINT FK_envio_usuario
            FOREIGN KEY (usuario_id) REFERENCES dbo.usuario(id),
        CONSTRAINT FK_envio_tipo_servicio
            FOREIGN KEY (tipo_servicio_id) REFERENCES dbo.tipo_servicio(id),
        CONSTRAINT FK_envio_distrito
            FOREIGN KEY (distrito_id) REFERENCES dbo.distrito(id),
        CONSTRAINT FK_envio_estado
            FOREIGN KEY (estado_envio_id) REFERENCES dbo.estado_envio(id)
    );
END;
GO

-- 2.2 DETALLE DE ENVÍO
IF OBJECT_ID(N'dbo.detalle_envio', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.detalle_envio
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_detalle_envio PRIMARY KEY,
        envio_id BIGINT NOT NULL,
        descripcion VARCHAR(250) NOT NULL,
        cantidad INT NOT NULL
            CONSTRAINT DF_detalle_cantidad DEFAULT 1,
        peso DECIMAL(10,2) NULL,
        observaciones VARCHAR(500) NULL,
        CONSTRAINT FK_detalle_envio
            FOREIGN KEY (envio_id) REFERENCES dbo.envio(id),
        CONSTRAINT CK_detalle_cantidad CHECK (cantidad > 0),
        CONSTRAINT CK_detalle_peso CHECK (peso IS NULL OR peso > 0)
    );
END;
GO

-- 2.3 SEGUIMIENTO DE ENVÍO
IF OBJECT_ID(N'dbo.seguimiento_envio', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.seguimiento_envio
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_seguimiento_envio PRIMARY KEY,
        envio_id BIGINT NOT NULL,
        estado_envio_id BIGINT NOT NULL,
        ubicacion VARCHAR(200) NULL,
        descripcion VARCHAR(300) NULL,
        fecha_movimiento DATETIME2(0) NOT NULL
            CONSTRAINT DF_seguimiento_fecha DEFAULT SYSDATETIME(),
        CONSTRAINT FK_seguimiento_envio
            FOREIGN KEY (envio_id) REFERENCES dbo.envio(id),
        CONSTRAINT FK_seguimiento_estado
            FOREIGN KEY (estado_envio_id) REFERENCES dbo.estado_envio(id)
    );
END;
GO

-- 2.4 PAGO
IF OBJECT_ID(N'dbo.pago', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.pago
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_pago PRIMARY KEY,
        envio_id BIGINT NOT NULL,
        monto DECIMAL(10,2) NOT NULL,
        metodo_pago VARCHAR(50) NOT NULL,
        estado_pago VARCHAR(30) NOT NULL
            CONSTRAINT DF_pago_estado DEFAULT 'PENDIENTE',
        fecha_pago DATETIME2(0) NOT NULL
            CONSTRAINT DF_pago_fecha DEFAULT SYSDATETIME(),
        referencia VARCHAR(100) NULL,
        CONSTRAINT FK_pago_envio
            FOREIGN KEY (envio_id) REFERENCES dbo.envio(id),
        CONSTRAINT CK_pago_monto CHECK (monto >= 0),
        CONSTRAINT CK_pago_estado CHECK
            (estado_pago IN ('PENDIENTE','PAGADO','ANULADO'))
    );
END;
GO

-- 2.5 COMPROBANTE
IF OBJECT_ID(N'dbo.comprobante', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.comprobante
    (
        id BIGINT IDENTITY(1,1) NOT NULL
            CONSTRAINT PK_comprobante PRIMARY KEY,
        envio_id BIGINT NOT NULL,
        numero_comprobante VARCHAR(50) NOT NULL,
        tipo_comprobante VARCHAR(30) NOT NULL,
        fecha_emision DATETIME2(0) NOT NULL
            CONSTRAINT DF_comprobante_fecha DEFAULT SYSDATETIME(),
        subtotal DECIMAL(10,2) NOT NULL,
        igv DECIMAL(10,2) NOT NULL
            CONSTRAINT DF_comprobante_igv DEFAULT 0,
        total DECIMAL(10,2) NOT NULL,
        CONSTRAINT UQ_comprobante_numero UNIQUE (numero_comprobante),
        CONSTRAINT FK_comprobante_envio
            FOREIGN KEY (envio_id) REFERENCES dbo.envio(id),
        CONSTRAINT CK_comprobante_importes
            CHECK (subtotal >= 0 AND igv >= 0 AND total >= 0),
        CONSTRAINT CK_comprobante_tipo
            CHECK (tipo_comprobante IN ('BOLETA','FACTURA'))
    );
END;
GO

/*=============================================================================
  3. INSERCIÓN DE DATOS MAESTROS
  Se insertan datos de referencia sin duplicar los registros existentes.
=============================================================================*/

-- 3.1 Diez registros como mínimo en la tabla maestra CLIENTE.
INSERT INTO dbo.cliente
    (tipo_documento, numero_documento, nombres, apellidos, telefono, correo, direccion)
SELECT v.tipo_documento, v.numero_documento, v.nombres, v.apellidos,
       v.telefono, v.correo, v.direccion
FROM (VALUES
    ('DNI','70000001','Carlos','Torres','987654321','carlos.torres@example.com','Lima'),
    ('DNI','70000002','Ana','Martinez','987654322','ana.martinez@example.com','Miraflores'),
    ('DNI','70000003','Luis','Ramirez','987654323','luis.ramirez@example.com','Surco'),
    ('DNI','70000004','Maria','Lopez','987654324','maria.lopez@example.com','San Isidro'),
    ('DNI','70000005','Pedro','Gonzales','987654325','pedro.gonzales@example.com','Arequipa'),
    ('DNI','70000006','Lucia','Fernandez','987654326','lucia.fernandez@example.com','Cusco'),
    ('DNI','70000007','Jose','Castillo','987654327','jose.castillo@example.com','Piura'),
    ('DNI','70000008','Rosa','Flores','987654328','rosa.flores@example.com','Trujillo'),
    ('DNI','70000009','Miguel','Vargas','987654329','miguel.vargas@example.com','Chiclayo'),
    ('DNI','70000010','Sofia','Herrera','987654330','sofia.herrera@example.com','Ica')
) AS v(tipo_documento, numero_documento, nombres, apellidos, telefono, correo, direccion)
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.cliente c
    WHERE c.numero_documento = v.numero_documento
);
GO

-- 3.2 Tipos de servicio.
INSERT INTO dbo.tipo_servicio (nombre, descripcion, precio_base)
SELECT v.nombre, v.descripcion, v.precio
FROM (VALUES
    ('EXPRESS','Entrega prioritaria',25.00),
    ('ESTANDAR','Entrega regular',15.00),
    ('ECONOMICO','Entrega económica',10.00)
) v(nombre, descripcion, precio)
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.tipo_servicio t WHERE t.nombre = v.nombre
);
GO

-- 3.3 Estados de envío.
INSERT INTO dbo.estado_envio (nombre, descripcion)
SELECT v.nombre, v.descripcion
FROM (VALUES
    ('PENDIENTE','Envío registrado'),
    ('EN_TRANSITO','Envío en camino'),
    ('ENTREGADO','Envío entregado'),
    ('CANCELADO','Envío cancelado')
) v(nombre, descripcion)
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.estado_envio e WHERE e.nombre = v.nombre
);
GO

-- 3.4 Departamentos de ejemplo.
INSERT INTO dbo.departamento (nombre)
SELECT v.nombre
FROM (VALUES
    ('Lima'),('Arequipa'),('Cusco'),('Piura'),
    ('La Libertad'),('Lambayeque'),('Junin'),('Ica')
) v(nombre)
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.departamento d WHERE d.nombre = v.nombre
);
GO

-- 3.5 Provincias de ejemplo.
INSERT INTO dbo.provincia (departamento_id, nombre)
SELECT d.id, v.provincia
FROM (VALUES
    ('Lima','Lima'),
    ('Arequipa','Arequipa'),
    ('Cusco','Cusco'),
    ('Piura','Piura'),
    ('La Libertad','Trujillo'),
    ('Lambayeque','Chiclayo'),
    ('Junin','Huancayo'),
    ('Ica','Ica')
) v(departamento, provincia)
INNER JOIN dbo.departamento d ON d.nombre = v.departamento
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.provincia p
    WHERE p.departamento_id = d.id AND p.nombre = v.provincia
);
GO

-- 3.6 Distritos de ejemplo.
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
INNER JOIN dbo.provincia p ON p.nombre = v.provincia
WHERE NOT EXISTS
(
    SELECT 1 FROM dbo.distrito di
    WHERE di.provincia_id = p.id AND di.nombre = v.distrito
);
GO

/*=============================================================================
  4. ÍNDICES
  Ayudan a mejorar búsquedas frecuentes.
=============================================================================*/
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_envio_estado' AND object_id = OBJECT_ID('dbo.envio'))
    CREATE INDEX IX_envio_estado ON dbo.envio(estado_envio);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_envio_fecha' AND object_id = OBJECT_ID('dbo.envio'))
    CREATE INDEX IX_envio_fecha ON dbo.envio(fecha_registro);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_seguimiento_envio' AND object_id = OBJECT_ID('dbo.seguimiento_envio'))
    CREATE INDEX IX_seguimiento_envio ON dbo.seguimiento_envio(envio_id);
GO

/*=============================================================================
  5. OPERACIONES DE GESTIÓN DE DATOS (CRUD)
  Se demuestra INSERT, UPDATE, SELECT y eliminación lógica.
=============================================================================*/

-- 5.1 INSERT: agregar un cliente de demostración adicional.
-- El número de documento de ejemplo evita duplicar al ejecutar nuevamente.
IF NOT EXISTS (SELECT 1 FROM dbo.cliente WHERE numero_documento = '70000011')
BEGIN
    INSERT INTO dbo.cliente
        (tipo_documento, numero_documento, nombres, apellidos, telefono, correo, direccion)
    VALUES
        ('DNI','70000011','Daniel','Sanchez','987654331',
         'daniel.sanchez@example.com','Callao');
END;
GO

-- 5.2 UPDATE: modificar datos de un cliente.
UPDATE dbo.cliente
SET telefono = '999888777',
    direccion = 'Av. Principal 123 - Lima'
WHERE numero_documento = '70000001';
GO

-- 5.3 SELECT: listar clientes activos.
SELECT id, tipo_documento, numero_documento, nombres, apellidos,
       telefono, correo, direccion, fecha_registro, estado
FROM dbo.cliente
WHERE estado = 1
ORDER BY id;
GO

-- 5.4 ELIMINACIÓN LÓGICA: desactivar un cliente sin borrar su fila.
-- Se usa el registro de demostración 70000011.
UPDATE dbo.cliente
SET estado = 0
WHERE numero_documento = '70000011';
GO

-- 5.5 Verificar clientes activos e inactivos.
SELECT id, numero_documento, nombres, apellidos,
       CASE WHEN estado = 1 THEN 'ACTIVO' ELSE 'INACTIVO' END AS estado_cliente
FROM dbo.cliente
ORDER BY id;
GO

/*=============================================================================
  6. DATOS TRANSACCIONALES DE DEMOSTRACIÓN
  Se registran envíos de ejemplo para que los JOIN devuelvan resultados.
=============================================================================*/

-- Se crea un envío de demostración asociado a un cliente, servicio,
-- ubicación y estado existentes. El usuario_id queda NULL porque no se
-- insertan credenciales ficticias de acceso.
IF NOT EXISTS (SELECT 1 FROM dbo.envio WHERE codigo_seguimiento = 'VEX-DEMO-0001')
BEGIN
    INSERT INTO dbo.envio
    (
        codigo_seguimiento, remitente, destinatario,
        documento_destinatario, telefono_contacto, peso_kg,
        tipo_servicio, departamento, provincia, distrito,
        direccion_entrega, estado_envio, cliente_id,
        tipo_servicio_id, distrito_id, estado_envio_id
    )
    SELECT
        'VEX-DEMO-0001',
        'Carlos Torres',
        'Andrea Perez',
        '70000100',
        '987650000',
        2.50,
        ts.nombre,
        dep.nombre,
        pro.nombre,
        dis.nombre,
        'Av. Ejemplo 456',
        'PENDIENTE',
        c.id,
        ts.id,
        dis.id,
        ee.id
    FROM dbo.cliente c
    CROSS JOIN dbo.tipo_servicio ts
    CROSS JOIN dbo.departamento dep
    INNER JOIN dbo.provincia pro ON pro.departamento_id = dep.id
    INNER JOIN dbo.distrito dis ON dis.provincia_id = pro.id
    INNER JOIN dbo.estado_envio ee ON ee.nombre = 'PENDIENTE'
    WHERE c.numero_documento = '70000001'
      AND ts.nombre = 'EXPRESS'
      AND dep.nombre = 'Lima'
      AND pro.nombre = 'Lima'
      AND dis.nombre = 'Miraflores';
END;
GO

-- Detalle del envío de demostración.
IF NOT EXISTS
(
    SELECT 1
    FROM dbo.detalle_envio de
    INNER JOIN dbo.envio e ON e.id = de.envio_id
    WHERE e.codigo_seguimiento = 'VEX-DEMO-0001'
)
BEGIN
    INSERT INTO dbo.detalle_envio (envio_id, descripcion, cantidad, peso, observaciones)
    SELECT id, 'Caja con productos de demostración', 1, 2.50, 'Manipular con cuidado'
    FROM dbo.envio
    WHERE codigo_seguimiento = 'VEX-DEMO-0001';
END;
GO

-- Seguimiento inicial.
IF NOT EXISTS
(
    SELECT 1
    FROM dbo.seguimiento_envio se
    INNER JOIN dbo.envio e ON e.id = se.envio_id
    WHERE e.codigo_seguimiento = 'VEX-DEMO-0001'
)
BEGIN
    INSERT INTO dbo.seguimiento_envio
        (envio_id, estado_envio_id, ubicacion, descripcion)
    SELECT e.id, ee.id, 'Miraflores, Lima', 'Registro inicial del envío'
    FROM dbo.envio e
    CROSS JOIN dbo.estado_envio ee
    WHERE e.codigo_seguimiento = 'VEX-DEMO-0001'
      AND ee.nombre = 'PENDIENTE';
END;
GO

-- Pago de demostración.
IF NOT EXISTS
(
    SELECT 1 FROM dbo.pago p
    INNER JOIN dbo.envio e ON e.id = p.envio_id
    WHERE e.codigo_seguimiento = 'VEX-DEMO-0001'
)
BEGIN
    INSERT INTO dbo.pago (envio_id, monto, metodo_pago, estado_pago, referencia)
    SELECT id, 25.00, 'EFECTIVO', 'PAGADO', 'PAGO-DEMO-0001'
    FROM dbo.envio
    WHERE codigo_seguimiento = 'VEX-DEMO-0001';
END;
GO

-- Comprobante de demostración.
IF NOT EXISTS (SELECT 1 FROM dbo.comprobante
               WHERE numero_comprobante = 'B001-00000001')
BEGIN
    INSERT INTO dbo.comprobante
        (envio_id, numero_comprobante, tipo_comprobante, subtotal, igv, total)
    SELECT id, 'B001-00000001', 'BOLETA', 21.19, 3.81, 25.00
    FROM dbo.envio
    WHERE codigo_seguimiento = 'VEX-DEMO-0001';
END;
GO

/*=============================================================================
  7. CONSULTAS CON JOIN
  JOIN combina filas de dos o más tablas usando columnas relacionadas.
=============================================================================*/

-- 7.1 INNER JOIN: cliente, envío, servicio y estado.
SELECT
    e.codigo_seguimiento,
    c.nombres + ' ' + c.apellidos AS cliente,
    e.destinatario,
    ts.nombre AS tipo_servicio,
    ee.nombre AS estado_envio,
    e.fecha_registro
FROM dbo.envio e
INNER JOIN dbo.cliente c ON c.id = e.cliente_id
INNER JOIN dbo.tipo_servicio ts ON ts.id = e.tipo_servicio_id
INNER JOIN dbo.estado_envio ee ON ee.id = e.estado_envio_id
ORDER BY e.fecha_registro DESC;
GO

-- 7.2 JOIN de ubicación: departamento, provincia y distrito.
SELECT
    dep.nombre AS departamento,
    pro.nombre AS provincia,
    dis.nombre AS distrito
FROM dbo.distrito dis
INNER JOIN dbo.provincia pro ON pro.id = dis.provincia_id
INNER JOIN dbo.departamento dep ON dep.id = pro.departamento_id
ORDER BY dep.nombre, pro.nombre, dis.nombre;
GO

-- 7.3 JOIN: envío, detalle y seguimiento.
SELECT
    e.codigo_seguimiento,
    de.descripcion AS contenido,
    de.cantidad,
    se.ubicacion,
    se.descripcion AS movimiento,
    se.fecha_movimiento
FROM dbo.envio e
INNER JOIN dbo.detalle_envio de ON de.envio_id = e.id
INNER JOIN dbo.seguimiento_envio se ON se.envio_id = e.id
ORDER BY e.codigo_seguimiento;
GO

-- 7.4 JOIN: envío, pago y comprobante.
SELECT
    e.codigo_seguimiento,
    p.monto,
    p.metodo_pago,
    p.estado_pago,
    co.numero_comprobante,
    co.tipo_comprobante,
    co.total
FROM dbo.envio e
LEFT JOIN dbo.pago p ON p.envio_id = e.id
LEFT JOIN dbo.comprobante co ON co.envio_id = e.id
ORDER BY e.codigo_seguimiento;
GO

/*=============================================================================
  8. VISTA PARA REPORTE DE ENVÍOS
=============================================================================*/
CREATE OR ALTER VIEW dbo.vw_reporte_envios
AS
SELECT
    e.id AS envio_id,
    e.codigo_seguimiento,
    c.numero_documento,
    c.nombres + ' ' + c.apellidos AS cliente,
    e.remitente,
    e.destinatario,
    ts.nombre AS servicio,
    dep.nombre AS departamento,
    pro.nombre AS provincia,
    dis.nombre AS distrito,
    ee.nombre AS estado,
    e.peso_kg,
    e.fecha_registro,
    e.estado_registro
FROM dbo.envio e
LEFT JOIN dbo.cliente c ON c.id = e.cliente_id
LEFT JOIN dbo.tipo_servicio ts ON ts.id = e.tipo_servicio_id
LEFT JOIN dbo.distrito dis ON dis.id = e.distrito_id
LEFT JOIN dbo.provincia pro ON pro.id = dis.provincia_id
LEFT JOIN dbo.departamento dep ON dep.id = pro.departamento_id
LEFT JOIN dbo.estado_envio ee ON ee.id = e.estado_envio_id;
GO

-- Consultar la vista.
SELECT * FROM dbo.vw_reporte_envios;
GO

/*=============================================================================
  9. DICCIONARIO DE DATOS Y EVIDENCIAS DE ESTRUCTURA
=============================================================================*/

-- 9.1 Listado de tablas físicas.
SELECT TABLE_SCHEMA, TABLE_NAME, TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

-- 9.2 Columnas, tipos de datos, longitud y nulabilidad (diccionario de datos).
SELECT
    TABLE_NAME AS tabla,
    ORDINAL_POSITION AS orden,
    COLUMN_NAME AS columna,
    DATA_TYPE AS tipo_dato,
    CHARACTER_MAXIMUM_LENGTH AS longitud,
    NUMERIC_PRECISION AS precision_numerica,
    NUMERIC_SCALE AS escala,
    IS_NULLABLE AS permite_nulos
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO

-- 9.3 Claves primarias.
SELECT
    tc.TABLE_NAME AS tabla,
    kcu.COLUMN_NAME AS columna,
    tc.CONSTRAINT_NAME AS restriccion
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
INNER JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
    ON tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
   AND tc.TABLE_SCHEMA = kcu.TABLE_SCHEMA
WHERE tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
ORDER BY tc.TABLE_NAME;
GO

-- 9.4 Claves foráneas y relaciones.
SELECT
    fk.name AS nombre_relacion,
    OBJECT_NAME(fkc.parent_object_id) AS tabla_origen,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS columna_origen,
    OBJECT_NAME(fkc.referenced_object_id) AS tabla_destino,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS columna_destino
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc
    ON fk.object_id = fkc.constraint_object_id
ORDER BY tabla_origen, nombre_relacion;
GO

-- 9.5 Restricciones CHECK, UNIQUE, DEFAULT y PRIMARY KEY.
SELECT
    OBJECT_NAME(parent_object_id) AS tabla,
    name AS restriccion,
    type_desc AS tipo_restriccion
FROM sys.objects
WHERE type IN ('C','D','F','PK','UQ')
ORDER BY tabla, tipo_restriccion;
GO

-- 9.6 Índices.
SELECT
    OBJECT_NAME(object_id) AS tabla,
    name AS indice,
    type_desc AS tipo_indice
FROM sys.indexes
WHERE object_id IN (SELECT object_id FROM sys.tables)
  AND name IS NOT NULL
ORDER BY tabla, indice;
GO

/*=============================================================================
  10. CONSULTAS DE VERIFICACIÓN FINAL
=============================================================================*/

-- Cantidad de tablas.
SELECT COUNT(*) AS total_tablas
FROM sys.tables;
GO

-- Cantidad de registros en la tabla maestra cliente.
SELECT
    COUNT(*) AS total_clientes,
    SUM(CASE WHEN estado = 1 THEN 1 ELSE 0 END) AS clientes_activos,
    SUM(CASE WHEN estado = 0 THEN 1 ELSE 0 END) AS clientes_inactivos
FROM dbo.cliente;
GO

-- Conteo de registros por tabla transaccional.
SELECT 'envio' AS tabla, COUNT(*) AS total FROM dbo.envio
UNION ALL
SELECT 'detalle_envio', COUNT(*) FROM dbo.detalle_envio
UNION ALL
SELECT 'seguimiento_envio', COUNT(*) FROM dbo.seguimiento_envio
UNION ALL
SELECT 'pago', COUNT(*) FROM dbo.pago
UNION ALL
SELECT 'comprobante', COUNT(*) FROM dbo.comprobante;
GO

PRINT 'VALEXPRESS: SCRIPT DE ESTRUCTURA, DATOS, CONSULTAS Y CRUD EJECUTADO.';
GO

/*=============================================================================
  11. CONSULTAR TABLAS GENERALES
=============================================================================*/

-- TABLAS MAESTRAS
SELECT * FROM dbo.cliente;
SELECT * FROM dbo.usuario;
SELECT * FROM dbo.tipo_servicio;
SELECT * FROM dbo.departamento;
SELECT * FROM dbo.provincia;
SELECT * FROM dbo.distrito;
SELECT * FROM dbo.estado_envio;

-- TABLAS TRANSACCIONALES
SELECT * FROM dbo.envio;
SELECT * FROM dbo.detalle_envio;
SELECT * FROM dbo.seguimiento_envio;
SELECT * FROM dbo.pago;
SELECT * FROM dbo.comprobante;

GO
