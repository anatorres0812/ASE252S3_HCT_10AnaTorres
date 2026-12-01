-- ============================================================
-- FIX: Resetear la secuencia IDENTITY de la tabla estudiante
-- al número más alto existente, para que el siguiente ID sea
-- el consecutivo correcto.
--
-- Ejecutar UNA VEZ contra BD_Gestion_Academica cuando el
-- IDENTITY esté desfasado (ej: salta a 10001 en vez de 11).
-- ============================================================

USE BD_Gestion_Academica;
GO

-- Consultar el MAX id actual antes de resetear
SELECT
    MAX(id)          AS max_id_actual,
    COUNT(*)         AS total_registros,
    MAX(id) + 1      AS proximo_id_esperado
FROM estudiante;
GO

-- Reseed al MAX actual — el próximo insert usará MAX+1
DBCC CHECKIDENT ('estudiante', RESEED) WITH NO_INFOMSGS;
GO

-- Verificar que quedó correcto
DBCC CHECKIDENT ('estudiante', NORESEED) WITH NO_INFOMSGS;
GO

PRINT 'IDENTITY de la tabla estudiante reseteado al MAX(id) actual.';
GO
