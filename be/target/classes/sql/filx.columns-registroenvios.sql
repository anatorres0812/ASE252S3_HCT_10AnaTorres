-- ============================================================
-- FIX: Agregar columnas deleted_at y restored_at a la tabla
-- estudiante si no existen.
--
-- Ejecutar UNA VEZ contra BD_Gestion_Academica cuando la
-- tabla fue creada antes de que el script db.sql incluyera
-- estas columnas de auditoría.
--
-- Síntoma: PATCH /api/estudiantes/{id}/restaurar devuelve 500.
-- ============================================================

USE ValiExpress;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID(N'id') AND name = N'deleted_at'
)
BEGIN
    ALTER TABLE envios ADD deleted_at DATETIME2 NULL;
    PRINT 'Columna deleted_at agregada a la tabla estudiante.';
END
ELSE
    PRINT 'Columna deleted_at ya existe en la tabla estudiante.';
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID(N'remitente') AND name = N'restored_at'
)
BEGIN
    ALTER TABLE envios ADD restored_at DATETIME2 NULL;
    PRINT 'Columna restored_at agregada a la tabla estudiante.';
END
ELSE
    PRINT 'Columna restored_at ya existe en la tabla estudiante.';
GO

PRINT 'Fix completado.';
GO
