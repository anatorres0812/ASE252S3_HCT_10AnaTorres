-- ============================================================
-- RESET + SEED  —  BD_Gestion_Academica
-- Compatible con sqlcmd en Ubuntu (sin sp_MSforeachtable)
-- Ejecutar DESPUES de db.sql
-- ============================================================

USE BD_Gestion_Academica;
GO

-- ============================================================
-- BLOQUE UNICO: deshabilitar FKs + limpiar + reseed + rehabilitar
-- Todo en un solo bloque GO para que el NOCHECK persista
-- ============================================================

-- Deshabilitar FKs
ALTER TABLE audit_log   NOCHECK CONSTRAINT ALL;
ALTER TABLE nota        NOCHECK CONSTRAINT ALL;
ALTER TABLE contacto    NOCHECK CONSTRAINT ALL;
ALTER TABLE matricula   NOCHECK CONSTRAINT ALL;
ALTER TABLE aula        NOCHECK CONSTRAINT ALL;
ALTER TABLE curso_grado NOCHECK CONSTRAINT ALL;
ALTER TABLE competencia NOCHECK CONSTRAINT ALL;
ALTER TABLE curso       NOCHECK CONSTRAINT ALL;
ALTER TABLE estudiante  NOCHECK CONSTRAINT ALL;
ALTER TABLE seccion     NOCHECK CONSTRAINT ALL;
ALTER TABLE grado       NOCHECK CONSTRAINT ALL;
ALTER TABLE periodo     NOCHECK CONSTRAINT ALL;
ALTER TABLE profesor    NOCHECK CONSTRAINT ALL;
ALTER TABLE usuario     NOCHECK CONSTRAINT ALL;

-- Limpiar tablas
DELETE FROM audit_log;
DELETE FROM nota;
DELETE FROM contacto;
DELETE FROM matricula;
DELETE FROM aula;
DELETE FROM curso_grado;
DELETE FROM competencia;
DELETE FROM curso;
DELETE FROM estudiante;
DELETE FROM seccion;
DELETE FROM grado;
DELETE FROM periodo;
DELETE FROM profesor;
DELETE FROM usuario;
IF OBJECT_ID('dbo.administrator','U') IS NOT NULL
    DELETE FROM dbo.administrator;

-- Reseed
DBCC CHECKIDENT ('audit_log',   RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('nota',        RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('contacto',    RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('matricula',   RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('aula',        RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('competencia', RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('curso',       RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('estudiante',  RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('seccion',     RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('grado',       RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('periodo',     RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('profesor',    RESEED, 0) WITH NO_INFOMSGS;
DBCC CHECKIDENT ('usuario',     RESEED, 0) WITH NO_INFOMSGS;

-- ── GRADO — 14 registros ─────────────────────────────────────
INSERT INTO grado (name, level, sort_order, description, status) VALUES
(N'3 Años',    N'INICIAL',    1, N'Primer año del nivel inicial',   N'ACTIVO'),
(N'4 Años',    N'INICIAL',    2, N'Segundo año del nivel inicial',  N'ACTIVO'),
(N'5 Años',    N'INICIAL',    3, N'Tercer año del nivel inicial',   N'ACTIVO'),
(N'1er Grado', N'PRIMARIA',   1, N'Primer grado de primaria',       N'ACTIVO'),
(N'2do Grado', N'PRIMARIA',   2, N'Segundo grado de primaria',      N'ACTIVO'),
(N'3er Grado', N'PRIMARIA',   3, N'Tercer grado de primaria',       N'ACTIVO'),
(N'4to Grado', N'PRIMARIA',   4, N'Cuarto grado de primaria',       N'ACTIVO'),
(N'5to Grado', N'PRIMARIA',   5, N'Quinto grado de primaria',       N'ACTIVO'),
(N'6to Grado', N'PRIMARIA',   6, N'Sexto grado de primaria',        N'ACTIVO'),
(N'1er Año',   N'SECUNDARIA', 1, N'Primer año de secundaria',       N'ACTIVO'),
(N'2do Año',   N'SECUNDARIA', 2, N'Segundo año de secundaria',      N'ACTIVO'),
(N'3er Año',   N'SECUNDARIA', 3, N'Tercer año de secundaria',       N'ACTIVO'),
(N'4to Año',   N'SECUNDARIA', 4, N'Cuarto año de secundaria',       N'ACTIVO'),
(N'5to Año',   N'SECUNDARIA', 5, N'Quinto año de secundaria',       N'ACTIVO');

-- ── SECCION — 10 registros ───────────────────────────────────
INSERT INTO seccion (name, grade_id, capacity, shift, status) VALUES
(N'A',  1, 20, N'MANANA', N'ACTIVO'),
(N'A',  3, 20, N'MANANA', N'ACTIVO'),
(N'A',  4, 30, N'MANANA', N'ACTIVO'),
(N'B',  4, 30, N'TARDE',  N'ACTIVO'),
(N'A',  6, 30, N'MANANA', N'ACTIVO'),
(N'A',  8, 30, N'MANANA', N'ACTIVO'),
(N'A', 10, 35, N'MANANA', N'ACTIVO'),
(N'B', 10, 35, N'TARDE',  N'ACTIVO'),
(N'A', 11, 35, N'MANANA', N'ACTIVO'),
(N'A', 12, 35, N'MANANA', N'ACTIVO');

-- ── PERIODO — 10 registros ───────────────────────────────────
INSERT INTO periodo (name, academic_year, start_date, end_date, active, status) VALUES
(N'I Bimestre 2024',    2024, N'2024-03-01', N'2024-05-10', 0, N'ACTIVO'),
(N'II Bimestre 2024',   2024, N'2024-05-13', N'2024-07-19', 0, N'ACTIVO'),
(N'III Bimestre 2024',  2024, N'2024-08-05', N'2024-10-11', 0, N'ACTIVO'),
(N'IV Bimestre 2024',   2024, N'2024-10-14', N'2024-12-20', 0, N'ACTIVO'),
(N'I Bimestre 2025',    2025, N'2025-03-03', N'2025-05-09', 0, N'ACTIVO'),
(N'II Bimestre 2025',   2025, N'2025-05-12', N'2025-07-18', 0, N'ACTIVO'),
(N'III Bimestre 2025',  2025, N'2025-08-04', N'2025-10-10', 0, N'ACTIVO'),
(N'IV Bimestre 2025',   2025, N'2025-10-13', N'2025-12-19', 0, N'ACTIVO'),
(N'I Bimestre 2026',    2026, N'2026-03-02', N'2026-05-30', 0, N'ACTIVO'),
(N'Año Académico 2026', 2026, N'2026-03-01', N'2026-12-15', 1, N'ACTIVO');

-- ── PROFESOR — 10 registros ──────────────────────────────────
INSERT INTO profesor (document_type, document_number, first_name, last_name,
                      specialty, level, phone, email, hire_date, status,
                      created_at, updated_at) VALUES
(N'DNI',N'10000001',N'Pedro',   N'Garcia Rojas',    N'Matematica',               N'PRIMARIA',   N'987001001',N'pgarcia@colegio.edu.pe',   N'2020-03-01',N'ACTIVO',GETDATE(),GETDATE()),
(N'DNI',N'10000002',N'Maria',   N'Martinez Llanos', N'Comunicacion',             N'PRIMARIA',   N'987001002',N'mmartinez@colegio.edu.pe', N'2019-03-01',N'ACTIVO',GETDATE(),GETDATE()),
(N'DNI',N'10000003',N'Jorge',   N'Lopez Huamani',   N'Ciencias Naturales',       N'SECUNDARIA', N'987001003',N'jlopez@colegio.edu.pe',    N'2021-03-01',N'ACTIVO',GETDATE(),GETDATE()),
(N'DNI',N'10000004',N'Laura',   N'Sanchez Vega',    N'Historia y Geografia',     N'SECUNDARIA', N'987001004',N'lsanchez@colegio.edu.pe',  N'2018-03-01',N'ACTIVO',GETDATE(),GETDATE()),
(N'DNI',N'10000005',N'Carlos',  N'Mendoza Paredes', N'Educacion Fisica',         N'PRIMARIA',   N'987001005',N'cmendoza@colegio.edu.pe',  N'2022-03-01',N'ACTIVO',GETDATE(),GETDATE()),
(N'DNI',N'10000006',N'Rosa',    N'Vargas Condori',  N'Arte y Cultura',           N'INICIAL',    N'987001006',N'rvargas@colegio.edu.pe',   N'2017-03-01',N'ACTIVO',GETDATE(),GETDATE()),
(N'DNI',N'10000007',N'Antonio', N'Flores Mamani',   N'Educacion Religiosa',      N'SECUNDARIA', N'987001007',N'aflores@colegio.edu.pe',   N'2023-03-01',N'ACTIVO',GETDATE(),GETDATE()),
(N'DNI',N'10000008',N'Carmen',  N'Quispe Torres',   N'Ingles',                   N'SECUNDARIA', N'987001008',N'cquispe@colegio.edu.pe',   N'2016-03-01',N'ACTIVO',GETDATE(),GETDATE()),
(N'DNI',N'10000009',N'Miguel',  N'Ramirez Huanca',  N'Matematica',               N'SECUNDARIA', N'987001009',N'mramirez@colegio.edu.pe',  N'2020-08-01',N'ACTIVO',GETDATE(),GETDATE()),
(N'DNI',N'10000010',N'Patricia',N'Diaz Villena',    N'Computacion e Informatica',N'SECUNDARIA', N'987001010',N'pdiaz@colegio.edu.pe',     N'2021-08-01',N'ACTIVO',GETDATE(),GETDATE());

-- ── USUARIO — 10 registros ───────────────────────────────────
INSERT INTO usuario (username, password, first_name, last_name, email, role, active) VALUES
(N'admin',                   N'admin123',                 N'Administrador',N'Sistema',        N'admin@colegio.edu.pe',     N'ADMINISTRADOR',1),
(N'pgarcia@colegio.edu.pe',  N'pgarcia@colegio.edu.pe',   N'Pedro',        N'Garcia Rojas',   N'pgarcia@colegio.edu.pe',   N'PROFESOR',     1),
(N'mmartinez@colegio.edu.pe',N'mmartinez@colegio.edu.pe', N'Maria',        N'Martinez Llanos',N'mmartinez@colegio.edu.pe', N'PROFESOR',     1),
(N'jlopez@colegio.edu.pe',   N'jlopez@colegio.edu.pe',    N'Jorge',        N'Lopez Huamani',  N'jlopez@colegio.edu.pe',    N'PROFESOR',     1),
(N'lsanchez@colegio.edu.pe', N'lsanchez@colegio.edu.pe',  N'Laura',        N'Sanchez Vega',   N'lsanchez@colegio.edu.pe',  N'PROFESOR',     1),
(N'45678901',N'45678901',N'Carlos',   N'Quispe Torres',  N'',N'ESTUDIANTE',1),
(N'45678902',N'45678902',N'Ana',      N'Flores Mendoza', N'',N'ESTUDIANTE',1),
(N'45678903',N'45678903',N'Luis',     N'Ramirez Condori',N'',N'ESTUDIANTE',1),
(N'45678904',N'45678904',N'Sofia',    N'Huanca Mamani',  N'',N'ESTUDIANTE',1),
(N'45678905',N'45678905',N'Diego',    N'Paredes Villena',N'',N'ESTUDIANTE',1);

-- ── CURSO — 10 registros ─────────────────────────────────────
INSERT INTO curso (code, name, description, level, weekly_hours, teacher_id, status) VALUES
(N'INI-COM',N'Comunicacion Inicial',   N'Desarrollo del lenguaje oral y escrito en nivel inicial',N'INICIAL',   4,6,N'ACTIVO'),
(N'INI-MAT',N'Matematica Inicial',     N'Nociones matematicas basicas para inicial',              N'INICIAL',   4,6,N'ACTIVO'),
(N'PRI-COM',N'Comunicacion',           N'Lectura, escritura y expresion oral en primaria',        N'PRIMARIA',  6,2,N'ACTIVO'),
(N'PRI-MAT',N'Matematica',             N'Aritmetica, geometria y algebra en primaria',            N'PRIMARIA',  6,1,N'ACTIVO'),
(N'PRI-CYT',N'Ciencia y Tecnologia',   N'Ciencias naturales aplicadas en primaria',               N'PRIMARIA',  4,3,N'ACTIVO'),
(N'PRI-SOC',N'Personal Social',        N'Formacion civica y valores en primaria',                 N'PRIMARIA',  4,4,N'ACTIVO'),
(N'SEC-MAT',N'Matematica Secundaria',  N'Algebra, trigonometria y calculo',                       N'SECUNDARIA',6,9,N'ACTIVO'),
(N'SEC-COM',N'Comunicacion Secundaria',N'Literatura y produccion de textos',                      N'SECUNDARIA',6,2,N'ACTIVO'),
(N'SEC-CTA',N'CTA',                    N'Ciencia, Tecnologia y Ambiente',                         N'SECUNDARIA',5,3,N'ACTIVO'),
(N'SEC-ING',N'Ingles',                 N'Idioma extranjero basico e intermedio',                  N'SECUNDARIA',4,8,N'ACTIVO');

-- ── CURSO_GRADO ──────────────────────────────────────────────
INSERT INTO curso_grado (course_id, grade_id) VALUES
(1,1),(1,2),(1,3),(2,1),(2,2),(2,3),
(3,4),(3,5),(3,6),(3,7),(3,8),(3,9),
(4,4),(4,5),(4,6),(4,7),(4,8),(4,9),
(5,4),(5,5),(5,6),(5,7),(5,8),(5,9),
(6,4),(6,5),(6,6),(6,7),(6,8),(6,9),
(7,10),(7,11),(7,12),(7,13),(7,14),
(8,10),(8,11),(8,12),(8,13),(8,14),
(9,10),(9,11),(9,12),(9,13),(9,14),
(10,10),(10,11),(10,12),(10,13),(10,14);

-- ── COMPETENCIA — 10 registros ───────────────────────────────
INSERT INTO competencia (code, name, description, course_id, level, status) VALUES
(N'INI-COM-C1',N'Se comunica oralmente en su lengua materna',              N'Expresa ideas oralmente con claridad',               1, N'INICIAL',   N'ACTIVO'),
(N'INI-MAT-C1',N'Resuelve problemas de cantidad',                           N'Cuenta, agrupa y compara objetos concretos',         2, N'INICIAL',   N'ACTIVO'),
(N'PRI-COM-C1',N'Lee diversos tipos de texto en lengua materna',            N'Comprende textos escritos criticamente',             3, N'PRIMARIA',  N'ACTIVO'),
(N'PRI-MAT-C1',N'Resuelve problemas de cantidad',                           N'Opera con numeros naturales y fracciones',           4, N'PRIMARIA',  N'ACTIVO'),
(N'PRI-CYT-C1',N'Indaga mediante metodos cientificos',                      N'Plantea hipotesis sobre fenomenos naturales',        5, N'PRIMARIA',  N'ACTIVO'),
(N'PRI-SOC-C1',N'Construye su identidad',                                   N'Reconoce sus caracteristicas personales',           6, N'PRIMARIA',  N'ACTIVO'),
(N'SEC-MAT-C1',N'Resuelve problemas de regularidad, equivalencia y cambio', N'Modela y resuelve ecuaciones e inecuaciones',       7, N'SECUNDARIA',N'ACTIVO'),
(N'SEC-COM-C1',N'Escribe diversos tipos de texto',                          N'Produce textos con coherencia y cohesion',          8, N'SECUNDARIA',N'ACTIVO'),
(N'SEC-CTA-C1',N'Explica el mundo fisico basandose en ciencias',            N'Comprende fisica, quimica y biologia',              9, N'SECUNDARIA',N'ACTIVO'),
(N'SEC-ING-C1',N'Se comunica en ingles como lengua extranjera',             N'Comprende y produce textos en ingles',              10,N'SECUNDARIA',N'ACTIVO');

-- ── ESTUDIANTE — 10 registros ────────────────────────────────
INSERT INTO estudiante (code, document_type, document_number, first_name, last_name,
                        birth_date, gender, guardian_name, guardian_phone,
                        guardian_relation, education_level, grade_id, section_id, status) VALUES
(N'EST-001',N'DNI',N'45678901',N'Carlos',   N'Quispe Torres',  N'2014-05-12',N'M',N'Roberto Quispe', N'987100001',N'Padre', N'PRIMARIA',   4, 3,N'ACTIVO'),
(N'EST-002',N'DNI',N'45678902',N'Ana',      N'Flores Mendoza', N'2013-08-23',N'F',N'Rosa Mendoza',   N'987100002',N'Madre', N'PRIMARIA',   4, 4,N'ACTIVO'),
(N'EST-003',N'DNI',N'45678903',N'Luis',     N'Ramirez Condori',N'2012-11-04',N'M',N'Juan Ramirez',   N'987100003',N'Padre', N'PRIMARIA',   6, 5,N'ACTIVO'),
(N'EST-004',N'DNI',N'45678904',N'Sofia',    N'Huanca Mamani',  N'2011-03-17',N'F',N'Maria Mamani',   N'987100004',N'Madre', N'PRIMARIA',   8, 6,N'ACTIVO'),
(N'EST-005',N'DNI',N'45678905',N'Diego',    N'Paredes Villena',N'2010-07-29',N'M',N'Carlos Paredes', N'987100005',N'Padre', N'SECUNDARIA',10, 7,N'ACTIVO'),
(N'EST-006',N'DNI',N'45678906',N'Valeria',  N'Diaz Gutierrez', N'2009-09-14',N'F',N'Patricia Diaz',  N'987100006',N'Madre', N'SECUNDARIA',10, 8,N'ACTIVO'),
(N'EST-007',N'DNI',N'45678907',N'Marco',    N'Torres Salinas', N'2008-12-01',N'M',N'Luis Torres',    N'987100007',N'Padre', N'SECUNDARIA',12,10,N'ACTIVO'),
(N'EST-008',N'DNI',N'45678908',N'Camila',   N'Vega Rios',      N'2013-02-19',N'F',N'Elena Rios',     N'987100008',N'Madre', N'PRIMARIA',   4, 3,N'ACTIVO'),
(N'EST-009',N'DNI',N'45678909',N'Sebastian',N'Cruz Mamani',    N'2009-06-25',N'M',N'Jose Cruz',      N'987100009',N'Padre', N'SECUNDARIA',11, 9,N'ACTIVO'),
(N'EST-010',N'DNI',N'45678910',N'Isabella', N'Morales Llanos', N'2008-10-08',N'F',N'Gloria Llanos',  N'987100010',N'Madre', N'SECUNDARIA',12,10,N'ACTIVO');

-- ── AULA — 10 registros ──────────────────────────────────────
INSERT INTO aula (code, name, education_level, grade_id, section_id,
                  academic_year, capacity, teacher_id, status) VALUES
(N'AUL-2026-01',N'Inicial 3 Años - Sec A',N'INICIAL',    1, 1,2026,20,6,N'ACTIVO'),
(N'AUL-2026-02',N'Inicial 5 Años - Sec A',N'INICIAL',    3, 2,2026,20,6,N'ACTIVO'),
(N'AUL-2026-03',N'1er Grado Prim  - Sec A',N'PRIMARIA',   4, 3,2026,30,1,N'ACTIVO'),
(N'AUL-2026-04',N'1er Grado Prim  - Sec B',N'PRIMARIA',   4, 4,2026,30,2,N'ACTIVO'),
(N'AUL-2026-05',N'3er Grado Prim  - Sec A',N'PRIMARIA',   6, 5,2026,30,5,N'ACTIVO'),
(N'AUL-2026-06',N'5to Grado Prim  - Sec A',N'PRIMARIA',   8, 6,2026,30,1,N'ACTIVO'),
(N'AUL-2026-07',N'1er Año Sec - Sec A',N'SECUNDARIA',10, 7,2026,35,3,N'ACTIVO'),
(N'AUL-2026-08',N'1er Año Sec - Sec B',N'SECUNDARIA',10, 8,2026,35,4,N'ACTIVO'),
(N'AUL-2026-09',N'2do Año Sec - Sec A',N'SECUNDARIA',11, 9,2026,35,9,N'ACTIVO'),
(N'AUL-2026-10',N'3er Año Sec - Sec A',N'SECUNDARIA',12,10,2026,35,7,N'ACTIVO');

-- ── MATRICULA — 10 registros ─────────────────────────────────
INSERT INTO matricula (student_id, education_level, grade_id, section_id, period_id,
                       academic_year, enrollment_date, status,
                       guardian_dni, guardian_first_name, guardian_last_name,
                       guardian_relationship, guardian_phone,
                       created_at, updated_at) VALUES
( 1,N'PRIMARIA',   4, 3,10,2026,N'2026-03-01',N'MATRICULADO',N'45678901',N'Roberto', N'Quispe', N'Padre',N'987100001',GETDATE(),GETDATE()),
( 2,N'PRIMARIA',   4, 4,10,2026,N'2026-03-01',N'MATRICULADO',N'45678902',N'Rosa',    N'Mendoza',N'Madre',N'987100002',GETDATE(),GETDATE()),
( 3,N'PRIMARIA',   6, 5,10,2026,N'2026-03-01',N'MATRICULADO',N'45678903',N'Juan',    N'Ramirez',N'Padre',N'987100003',GETDATE(),GETDATE()),
( 4,N'PRIMARIA',   8, 6,10,2026,N'2026-03-01',N'MATRICULADO',N'45678904',N'Maria',   N'Mamani', N'Madre',N'987100004',GETDATE(),GETDATE()),
( 5,N'SECUNDARIA',10, 7,10,2026,N'2026-03-01',N'MATRICULADO',N'45678905',N'Carlos',  N'Paredes',N'Padre',N'987100005',GETDATE(),GETDATE()),
( 6,N'SECUNDARIA',10, 8,10,2026,N'2026-03-01',N'MATRICULADO',N'45678906',N'Patricia',N'Diaz',   N'Madre',N'987100006',GETDATE(),GETDATE()),
( 7,N'SECUNDARIA',12,10,10,2026,N'2026-03-01',N'MATRICULADO',N'45678907',N'Luis',    N'Torres', N'Padre',N'987100007',GETDATE(),GETDATE()),
( 8,N'PRIMARIA',   4, 3,10,2026,N'2026-03-01',N'MATRICULADO',N'45678908',N'Elena',   N'Rios',   N'Madre',N'987100008',GETDATE(),GETDATE()),
( 9,N'SECUNDARIA',11, 9,10,2026,N'2026-03-01',N'MATRICULADO',N'45678909',N'Jose',    N'Cruz',   N'Padre',N'987100009',GETDATE(),GETDATE()),
(10,N'SECUNDARIA',12,10,10,2026,N'2026-03-01',N'MATRICULADO',N'45678910',N'Gloria',  N'Llanos', N'Madre',N'987100010',GETDATE(),GETDATE());

-- ── NOTA — 10 registros ──────────────────────────────────────
INSERT INTO nota (enrollment_id, competency_id, course_id, period_id, teacher_id,
                  score, notes, registration_date, status,
                  created_at, updated_at) VALUES
( 1,4,4,10,1,N'A', N'Buen desempeno en operaciones basicas',   N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE()),
( 2,4,4,10,1,N'AD',N'Excelente rendimiento matematico',         N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE()),
( 3,4,4,10,1,N'B', N'Necesita refuerzo en fracciones',          N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE()),
( 4,4,4,10,1,N'A', N'Buen manejo de geometria basica',          N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE()),
( 5,7,7,10,9,N'A', N'Domina ecuaciones lineales',               N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE()),
( 6,7,7,10,9,N'AD',N'Excelente comprension algebraica',         N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE()),
( 7,7,7,10,9,N'B', N'En proceso con inecuaciones',              N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE()),
( 8,4,4,10,1,N'A', N'Buena comprension de multiplicacion',      N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE()),
( 9,7,7,10,9,N'A', N'Aplica correctamente funciones lineales',  N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE()),
(10,7,7,10,9,N'C', N'Requiere apoyo adicional en trigonometria',N'2026-04-30',N'ACTIVO',GETDATE(),GETDATE());

-- ── CONTACTO — 5 registros ───────────────────────────────────
INSERT INTO contacto (name, email, subject, message, sent_at, status) VALUES
(N'Marco Ramirez',  N'marco.ramirez@gmail.com',  N'Consulta sobre matricula 2026',
 N'Quisiera confirmar que mi hijo Carlos ha sido correctamente matriculado para el ano 2026.',
 '2026-02-20T09:30:00',N'LEIDO'),
(N'Rosa Mendoza',   N'rosa.mendoza@gmail.com',   N'Solicitud de horario',
 N'Por favor envieme el horario semanal del 1er Grado Seccion B.',
 '2026-03-05T11:00:00',N'RESPONDIDO'),
(N'Juan Ramirez',   N'juan.ramirez@gmail.com',   N'Consulta de notas',
 N'Quisiera conocer las notas actuales de Luis en el curso de Matematica.',
 '2026-07-01T08:45:00',N'PENDIENTE'),
(N'Carlos Paredes', N'carlos.paredes@gmail.com', N'Solicitud de reunion',
 N'Me gustaria agendar una reunion con el tutor de Diego para revisar su avance academico.',
 '2026-07-10T14:00:00',N'PENDIENTE'),
(N'Elena Rios',     N'elena.rios@gmail.com',     N'Informacion sobre actividades',
 N'Podrian informarme sobre las actividades extracurriculares disponibles para primaria?',
 '2026-03-01T10:15:00',N'LEIDO');

-- ── ADMINISTRATOR ─────────────────────────────────────────────
IF OBJECT_ID('dbo.administrator', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.administrator (
        id       BIGINT       IDENTITY(1,1) PRIMARY KEY,
        nombre   VARCHAR(100) NOT NULL,
        correo   VARCHAR(100) NOT NULL UNIQUE,
        password VARCHAR(255) NOT NULL,
        rol      VARCHAR(20)  NOT NULL DEFAULT 'ADMINISTRADOR'
    );
END

IF NOT EXISTS (SELECT 1 FROM dbo.administrator WHERE correo = 'admin@colegio.edu.pe')
    INSERT INTO dbo.administrator (nombre, correo, password, rol)
    VALUES ('Administrador', 'admin@colegio.edu.pe', '12345678', 'ADMINISTRADOR');

-- Rehabilitar FKs
ALTER TABLE seccion     WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE curso       WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE competencia WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE curso_grado WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE aula        WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE matricula   WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE nota        WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE audit_log   WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE contacto    WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE profesor    WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE usuario     WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE grado       WITH CHECK CHECK CONSTRAINT ALL;
ALTER TABLE periodo     WITH CHECK CHECK CONSTRAINT ALL;
-- estudiante se rehabilita sin CHECK para evitar conflictos con datos legacy
ALTER TABLE estudiante  NOCHECK CONSTRAINT ALL;

PRINT N'[OK] Reset y seed completado sin errores.';
GO

-- ── VERIFICACION FINAL ────────────────────────────────────────
SELECT t.name AS Tabla, p.rows AS Registros
FROM sys.tables t
JOIN sys.partitions p ON t.object_id = p.object_id
WHERE p.index_id IN (0,1)
  AND t.name IN (N'grado',N'seccion',N'periodo',N'usuario',N'profesor',
                 N'curso',N'curso_grado',N'competencia',N'estudiante',
                 N'aula',N'matricula',N'nota',N'contacto',N'audit_log',N'administrator')
ORDER BY t.name;
GO
