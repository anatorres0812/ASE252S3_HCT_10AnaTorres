CREATE DATABASE GestionAcademica;
GO

USE GestionAcademica;
GO

-- ============================================================
-- MASTER / LOOKUP TABLES
-- ============================================================

-- ── grado (Grade) ─────────────────────────────────────────────
-- STRING  : name, level, status, description
-- NUMBER  : id (BIGINT), sort_order (INT)
-- BOOLEAN : is_active (BIT)
-- DATE    : created_at, updated_at, deleted_at, restored_at (DATETIME2)
-- DECIMAL : (not applicable for this lookup table)
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'grado' AND xtype = 'U')
BEGIN
    CREATE TABLE grado (
        -- NUMBER
        id          BIGINT        IDENTITY(1,1) PRIMARY KEY,
        sort_order  INT           NULL,
        -- STRING
        name        NVARCHAR(100) NOT NULL,
        level       NVARCHAR(15)  NOT NULL,    -- INICIAL | PRIMARIA | SECUNDARIA
        description NVARCHAR(255) NULL,
        status      NVARCHAR(10)  NOT NULL DEFAULT N'ACTIVO',
        -- BOOLEAN
        is_active   BIT           NOT NULL DEFAULT 1,
        -- DATE (audit)
        created_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at  DATETIME2     NULL,
        restored_at DATETIME2     NULL
    );
    PRINT 'Table grado created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'grado') AND name=N'is_active')   ALTER TABLE grado ADD is_active  BIT       NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'grado') AND name=N'created_at') ALTER TABLE grado ADD created_at DATETIME2 NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'grado') AND name=N'updated_at') ALTER TABLE grado ADD updated_at DATETIME2 NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'grado') AND name=N'deleted_at') ALTER TABLE grado ADD deleted_at DATETIME2 NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'grado') AND name=N'restored_at')ALTER TABLE grado ADD restored_at DATETIME2 NULL;
    PRINT 'Table grado already exists — columns ensured.';
END
GO

-- ── seccion (Section) ─────────────────────────────────────────
-- STRING  : name, shift, status
-- NUMBER  : id (BIGINT), grade_id (BIGINT FK), capacity (INT)
-- BOOLEAN : is_active (BIT)
-- DATE    : created_at, updated_at, deleted_at, restored_at (DATETIME2)
-- DECIMAL : occupancy_rate DECIMAL(5,2) — percentage of seats filled
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'seccion' AND xtype = 'U')
BEGIN
    CREATE TABLE seccion (
        -- NUMBER
        id             BIGINT         IDENTITY(1,1) PRIMARY KEY,
        grade_id       BIGINT         NOT NULL REFERENCES grado(id),
        capacity       INT            NULL,
        -- STRING
        name           NVARCHAR(50)   NOT NULL,
        shift          NVARCHAR(10)   NULL,     -- MANANA | TARDE | NOCHE
        status         NVARCHAR(10)   NOT NULL DEFAULT N'ACTIVO',
        -- BOOLEAN
        is_active      BIT            NOT NULL DEFAULT 1,
        -- DECIMAL
        occupancy_rate DECIMAL(5,2)   NULL,     -- e.g. 87.50 = 87.5 % occupied
        -- DATE (audit)
        created_at     DATETIME2      NOT NULL DEFAULT GETDATE(),
        updated_at     DATETIME2      NOT NULL DEFAULT GETDATE(),
        deleted_at     DATETIME2      NULL,
        restored_at    DATETIME2      NULL
    );
    PRINT 'Table seccion created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'seccion') AND name=N'is_active')      ALTER TABLE seccion ADD is_active      BIT          NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'seccion') AND name=N'occupancy_rate') ALTER TABLE seccion ADD occupancy_rate DECIMAL(5,2) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'seccion') AND name=N'created_at')     ALTER TABLE seccion ADD created_at     DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'seccion') AND name=N'updated_at')     ALTER TABLE seccion ADD updated_at     DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'seccion') AND name=N'deleted_at')     ALTER TABLE seccion ADD deleted_at     DATETIME2    NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'seccion') AND name=N'restored_at')    ALTER TABLE seccion ADD restored_at    DATETIME2    NULL;
    PRINT 'Table seccion already exists — columns ensured.';
END
GO

-- ── periodo (Academic Period) ─────────────────────────────────
-- STRING  : name, status
-- NUMBER  : id (BIGINT), academic_year (INT)
-- BOOLEAN : active (BIT), is_active (BIT)
-- DATE    : start_date (DATE), end_date (DATE), created_at … (DATETIME2)
-- DECIMAL : progress_pct DECIMAL(5,2) — % of period elapsed
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'periodo' AND xtype = 'U')
BEGIN
    CREATE TABLE periodo (
        -- NUMBER
        id            BIGINT       IDENTITY(1,1) PRIMARY KEY,
        academic_year INT          NOT NULL,
        -- STRING
        name          NVARCHAR(100) NOT NULL,
        status        NVARCHAR(10)  NOT NULL DEFAULT N'ACTIVO',
        -- BOOLEAN
        active        BIT           NOT NULL DEFAULT 0,
        is_active     BIT           NOT NULL DEFAULT 1,
        -- DATE
        start_date    DATE          NULL,
        end_date      DATE          NULL,
        -- DECIMAL
        progress_pct  DECIMAL(5,2)  NULL,     -- e.g. 45.00 = 45 % of period elapsed
        -- DATE (audit)
        created_at    DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at    DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at    DATETIME2     NULL,
        restored_at   DATETIME2     NULL
    );
    PRINT 'Table periodo created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'periodo') AND name=N'is_active')    ALTER TABLE periodo ADD is_active    BIT          NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'periodo') AND name=N'progress_pct') ALTER TABLE periodo ADD progress_pct DECIMAL(5,2) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'periodo') AND name=N'created_at')   ALTER TABLE periodo ADD created_at   DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'periodo') AND name=N'updated_at')   ALTER TABLE periodo ADD updated_at   DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'periodo') AND name=N'deleted_at')   ALTER TABLE periodo ADD deleted_at   DATETIME2    NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'periodo') AND name=N'restored_at')  ALTER TABLE periodo ADD restored_at  DATETIME2    NULL;
    PRINT 'Table periodo already exists — columns ensured.';
END
GO

-- ── profesor (Teacher) ────────────────────────────────────────
-- STRING  : document_type, document_number, first_name, last_name,
--           specialty, level, phone, email, status
-- NUMBER  : id (BIGINT), years_experience (INT)
-- BOOLEAN : is_active (BIT)
-- DATE    : hire_date (DATE), created_at … (DATETIME2)
-- DECIMAL : salary DECIMAL(10,2)
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'profesor' AND xtype = 'U')
BEGIN
    CREATE TABLE profesor (
        -- NUMBER
        id               BIGINT         IDENTITY(1,1) PRIMARY KEY,
        years_experience INT            NULL,
        -- STRING
        document_type    NVARCHAR(10)   NOT NULL,
        document_number  NVARCHAR(20)   NOT NULL UNIQUE,
        first_name       NVARCHAR(100)  NOT NULL,
        last_name        NVARCHAR(100)  NOT NULL,
        specialty        NVARCHAR(150)  NULL,
        level            NVARCHAR(15)   NULL,   -- INICIAL | PRIMARIA | SECUNDARIA
        phone            NVARCHAR(15)   NULL,
        email            NVARCHAR(150)  NULL,
        status           NVARCHAR(10)   NOT NULL DEFAULT N'ACTIVO',
        -- BOOLEAN
        is_active        BIT            NOT NULL DEFAULT 1,
        -- DATE
        hire_date        DATE           NULL,
        -- DECIMAL
        salary           DECIMAL(10,2)  NULL,   -- monthly gross salary
        -- DATE (audit)
        created_at       DATETIME2      NOT NULL DEFAULT GETDATE(),
        updated_at       DATETIME2      NOT NULL DEFAULT GETDATE(),
        deleted_at       DATETIME2      NULL,
        restored_at      DATETIME2      NULL
    );
    PRINT 'Table profesor created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'profesor') AND name=N'years_experience') ALTER TABLE profesor ADD years_experience INT           NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'profesor') AND name=N'is_active')        ALTER TABLE profesor ADD is_active        BIT           NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'profesor') AND name=N'salary')           ALTER TABLE profesor ADD salary           DECIMAL(10,2) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'profesor') AND name=N'hire_date')
    BEGIN
        ALTER TABLE profesor ADD hire_date DATE NULL;
    END
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'profesor') AND name=N'created_at')  ALTER TABLE profesor ADD created_at  DATETIME2 NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'profesor') AND name=N'updated_at')  ALTER TABLE profesor ADD updated_at  DATETIME2 NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'profesor') AND name=N'deleted_at')  ALTER TABLE profesor ADD deleted_at  DATETIME2 NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'profesor') AND name=N'restored_at') ALTER TABLE profesor ADD restored_at DATETIME2 NULL;
    PRINT 'Table profesor already exists — columns ensured.';
END
GO

-- ── usuario (System User) ─────────────────────────────────────
-- STRING  : username, password, first_name, last_name, email, role
-- NUMBER  : id (BIGINT), failed_attempts (INT)
-- BOOLEAN : active (BIT), is_active (BIT)
-- DATE    : last_login (DATETIME2), created_at … (DATETIME2)
-- DECIMAL : (not applicable for user accounts)
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'usuario' AND xtype = 'U')
BEGIN
    CREATE TABLE usuario (
        -- NUMBER
        id              BIGINT        IDENTITY(1,1) PRIMARY KEY,
        failed_attempts INT           NOT NULL DEFAULT 0,
        -- STRING
        username        NVARCHAR(50)  NOT NULL UNIQUE,
        password        NVARCHAR(255) NOT NULL,
        first_name      NVARCHAR(100) NOT NULL,
        last_name       NVARCHAR(100) NOT NULL,
        email           NVARCHAR(150) NULL,
        role            NVARCHAR(20)  NULL,    -- ADMINISTRADOR | PROFESOR | ESTUDIANTE
        -- BOOLEAN
        active          BIT           NOT NULL DEFAULT 1,
        is_active       BIT           NOT NULL DEFAULT 1,
        -- DATE
        last_login      DATETIME2     NULL,
        -- DATE (audit)
        created_at      DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at      DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at      DATETIME2     NULL,
        restored_at     DATETIME2     NULL
    );
    PRINT 'Table usuario created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'usuario') AND name=N'failed_attempts') ALTER TABLE usuario ADD failed_attempts INT       NOT NULL DEFAULT 0;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'usuario') AND name=N'is_active')       ALTER TABLE usuario ADD is_active       BIT       NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'usuario') AND name=N'last_login')      ALTER TABLE usuario ADD last_login      DATETIME2 NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'usuario') AND name=N'created_at')      ALTER TABLE usuario ADD created_at      DATETIME2 NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'usuario') AND name=N'updated_at')      ALTER TABLE usuario ADD updated_at      DATETIME2 NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'usuario') AND name=N'deleted_at')      ALTER TABLE usuario ADD deleted_at      DATETIME2 NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'usuario') AND name=N'restored_at')     ALTER TABLE usuario ADD restored_at     DATETIME2 NULL;
    PRINT 'Table usuario already exists — columns ensured.';
END
GO

-- ── curso (Course) ────────────────────────────────────────────
-- STRING  : code, name, description, level, status
-- NUMBER  : id (BIGINT), teacher_id (BIGINT FK), weekly_hours (INT)
-- BOOLEAN : is_active (BIT)
-- DATE    : created_at … (DATETIME2)
-- DECIMAL : credit_value DECIMAL(4,2) — academic credit weight
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'curso' AND xtype = 'U')
BEGIN
    CREATE TABLE curso (
        -- NUMBER
        id           BIGINT        IDENTITY(1,1) PRIMARY KEY,
        teacher_id   BIGINT        NULL REFERENCES profesor(id),
        weekly_hours INT           NULL,
        -- STRING
        code         NVARCHAR(20)  NULL UNIQUE,
        name         NVARCHAR(150) NOT NULL,
        description  NVARCHAR(255) NULL,
        level        NVARCHAR(15)  NOT NULL,   -- INICIAL | PRIMARIA | SECUNDARIA
        status       NVARCHAR(10)  NOT NULL DEFAULT N'ACTIVO',
        -- BOOLEAN
        is_active    BIT           NOT NULL DEFAULT 1,
        -- DECIMAL
        credit_value DECIMAL(4,2)  NULL,       -- e.g. 3.00 academic credits
        -- DATE (audit)
        created_at   DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at   DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at   DATETIME2     NULL,
        restored_at  DATETIME2     NULL
    );
    PRINT 'Table curso created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'curso') AND name=N'teacher_id')
        ALTER TABLE curso ADD teacher_id BIGINT NULL REFERENCES profesor(id);
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'curso') AND name=N'is_active')     ALTER TABLE curso ADD is_active    BIT          NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'curso') AND name=N'credit_value')  ALTER TABLE curso ADD credit_value DECIMAL(4,2) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'curso') AND name=N'created_at')    ALTER TABLE curso ADD created_at   DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'curso') AND name=N'updated_at')    ALTER TABLE curso ADD updated_at   DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'curso') AND name=N'deleted_at')    ALTER TABLE curso ADD deleted_at   DATETIME2    NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'curso') AND name=N'restored_at')   ALTER TABLE curso ADD restored_at  DATETIME2    NULL;
    PRINT 'Table curso already exists — columns ensured.';
END
GO

-- ── curso_grado (Course–Grade many-to-many) ───────────────────
-- NUMBER  : course_id (BIGINT FK), grade_id (BIGINT FK)
-- DATE    : created_at (DATETIME2)
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'curso_grado' AND xtype = 'U')
BEGIN
    CREATE TABLE curso_grado (
        -- NUMBER (FK)
        course_id  BIGINT    NOT NULL REFERENCES curso(id),
        grade_id   BIGINT    NOT NULL REFERENCES grado(id),
        -- DATE (audit)
        created_at DATETIME2 NOT NULL DEFAULT GETDATE(),
        PRIMARY KEY (course_id, grade_id)
    );
    PRINT 'Table curso_grado created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'curso_grado') AND name=N'created_at')
        ALTER TABLE curso_grado ADD created_at DATETIME2 NOT NULL DEFAULT GETDATE();
    PRINT 'Table curso_grado already exists — audit column ensured.';
END
GO

-- ============================================================
-- TABLES WITH FOREIGN-KEY DEPENDENCIES
-- ============================================================

-- ── estudiante (Student) ──────────────────────────────────────
-- STRING  : code, document_type, document_number, first_name, last_name,
--           gender, guardian_name, guardian_phone, guardian_relation,
--           education_level, status
-- NUMBER  : id (BIGINT), grade_id (BIGINT FK), section_id (BIGINT FK)
-- BOOLEAN : is_active (BIT)
-- DATE    : birth_date (DATE), created_at … (DATETIME2)
-- DECIMAL : gpa DECIMAL(4,2) — cumulative grade point average
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'estudiante' AND xtype = 'U')
BEGIN
    CREATE TABLE estudiante (
        -- NUMBER
        id                BIGINT        IDENTITY(1,1) PRIMARY KEY,
        grade_id          BIGINT        NULL REFERENCES grado(id),
        section_id        BIGINT        NULL REFERENCES seccion(id),
        -- STRING
        code              NVARCHAR(20)  NULL UNIQUE,
        document_type     NVARCHAR(10)  NOT NULL,
        document_number   NVARCHAR(20)  NOT NULL UNIQUE,
        first_name        NVARCHAR(100) NOT NULL,
        last_name         NVARCHAR(100) NOT NULL,
        gender            NVARCHAR(1)   NULL,   -- M | F
        guardian_name     NVARCHAR(150) NULL,
        guardian_phone    NVARCHAR(15)  NULL,
        guardian_relation NVARCHAR(50)  NULL,
        education_level   NVARCHAR(15)  NULL,   -- INICIAL | PRIMARIA | SECUNDARIA
        status            NVARCHAR(10)  NOT NULL DEFAULT N'ACTIVO',
        -- BOOLEAN
        is_active         BIT           NOT NULL DEFAULT 1,
        -- DATE
        birth_date        DATE          NULL,
        -- DECIMAL
        gpa               DECIMAL(4,2)  NULL,   -- cumulative grade point average
        -- DATE (audit)
        created_at        DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at        DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at        DATETIME2     NULL,
        restored_at       DATETIME2     NULL
    );
    PRINT 'Table estudiante created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'estudiante') AND name=N'is_active')  ALTER TABLE estudiante ADD is_active  BIT          NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'estudiante') AND name=N'gpa')        ALTER TABLE estudiante ADD gpa        DECIMAL(4,2) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'estudiante') AND name=N'created_at') ALTER TABLE estudiante ADD created_at  DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'estudiante') AND name=N'updated_at') ALTER TABLE estudiante ADD updated_at  DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'estudiante') AND name=N'deleted_at') ALTER TABLE estudiante ADD deleted_at  DATETIME2    NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'estudiante') AND name=N'restored_at')ALTER TABLE estudiante ADD restored_at DATETIME2    NULL;
    PRINT 'Table estudiante already exists — columns ensured.';
END
GO

-- ── aula (Classroom) ──────────────────────────────────────────
-- STRING  : code, name, education_level, status
-- NUMBER  : id (BIGINT), grade_id, section_id, teacher_id (BIGINT FK),
--           academic_year (INT), capacity (INT)
-- BOOLEAN : is_active (BIT)
-- DATE    : created_at … (DATETIME2)
-- DECIMAL : attendance_rate DECIMAL(5,2) — avg attendance % for the classroom
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'aula' AND xtype = 'U')
BEGIN
    CREATE TABLE aula (
        -- NUMBER
        id              BIGINT        IDENTITY(1,1) PRIMARY KEY,
        grade_id        BIGINT        NOT NULL REFERENCES grado(id),
        section_id      BIGINT        NOT NULL REFERENCES seccion(id),
        teacher_id      BIGINT        NULL     REFERENCES profesor(id),
        academic_year   INT           NOT NULL,
        capacity        INT           NOT NULL DEFAULT 30,
        -- STRING
        code            NVARCHAR(30)  NOT NULL UNIQUE,
        name            NVARCHAR(100) NOT NULL,
        education_level NVARCHAR(15)  NOT NULL,  -- INICIAL | PRIMARIA | SECUNDARIA
        status          NVARCHAR(10)  NOT NULL DEFAULT N'ACTIVO',
        -- BOOLEAN
        is_active       BIT           NOT NULL DEFAULT 1,
        -- DECIMAL
        attendance_rate DECIMAL(5,2)  NULL,      -- e.g. 92.50 = 92.5 % avg attendance
        -- DATE (audit)
        created_at      DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at      DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at      DATETIME2     NULL,
        restored_at     DATETIME2     NULL,
        CONSTRAINT UQ_aula_grade_section_year UNIQUE (grade_id, section_id, academic_year)
    );
    PRINT 'Table aula created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'aula') AND name=N'is_active')       ALTER TABLE aula ADD is_active       BIT          NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'aula') AND name=N'attendance_rate') ALTER TABLE aula ADD attendance_rate DECIMAL(5,2) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'aula') AND name=N'created_at')      ALTER TABLE aula ADD created_at      DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'aula') AND name=N'updated_at')      ALTER TABLE aula ADD updated_at      DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'aula') AND name=N'deleted_at')      ALTER TABLE aula ADD deleted_at      DATETIME2    NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'aula') AND name=N'restored_at')     ALTER TABLE aula ADD restored_at     DATETIME2    NULL;
    PRINT 'Table aula already exists — columns ensured.';
END
GO

-- ── competencia (Competency) ──────────────────────────────────
-- STRING  : code, name, description, level, status
-- NUMBER  : id (BIGINT), course_id (BIGINT FK)
-- BOOLEAN : is_active (BIT)
-- DATE    : created_at … (DATETIME2)
-- DECIMAL : weight DECIMAL(5,2) — contribution % to the final course grade
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'competencia' AND xtype = 'U')
BEGIN
    CREATE TABLE competencia (
        -- NUMBER
        id          BIGINT        IDENTITY(1,1) PRIMARY KEY,
        course_id   BIGINT        NOT NULL REFERENCES curso(id),
        -- STRING
        code        NVARCHAR(20)  NULL UNIQUE,
        name        NVARCHAR(200) NOT NULL,
        description NVARCHAR(500) NULL,
        level       NVARCHAR(15)  NOT NULL,   -- INICIAL | PRIMARIA | SECUNDARIA
        status      NVARCHAR(10)  NOT NULL DEFAULT N'ACTIVO',
        -- BOOLEAN
        is_active   BIT           NOT NULL DEFAULT 1,
        -- DECIMAL
        weight      DECIMAL(5,2)  NULL,       -- e.g. 25.00 = contributes 25 % to final grade
        -- DATE (audit)
        created_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at  DATETIME2     NULL,
        restored_at DATETIME2     NULL
    );
    PRINT 'Table competencia created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'competencia') AND name=N'is_active')  ALTER TABLE competencia ADD is_active  BIT          NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'competencia') AND name=N'weight')     ALTER TABLE competencia ADD weight     DECIMAL(5,2) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'competencia') AND name=N'created_at') ALTER TABLE competencia ADD created_at  DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'competencia') AND name=N'updated_at') ALTER TABLE competencia ADD updated_at  DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'competencia') AND name=N'deleted_at') ALTER TABLE competencia ADD deleted_at  DATETIME2    NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'competencia') AND name=N'restored_at')ALTER TABLE competencia ADD restored_at DATETIME2    NULL;
    PRINT 'Table competencia already exists — columns ensured.';
END
GO

-- ── matricula (Enrollment) ────────────────────────────────────
-- STRING  : education_level, guardian_dni, guardian_first_name,
--           guardian_last_name, guardian_relationship, guardian_phone, status
-- NUMBER  : id (BIGINT), student_id, grade_id, section_id, period_id (BIGINT FK),
--           academic_year (INT)
-- BOOLEAN : is_active (BIT)
-- DATE    : enrollment_date (DATE), created_at … (DATETIME2)
-- DECIMAL : tuition_fee DECIMAL(10,2) — enrollment fee paid
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'matricula' AND xtype = 'U')
BEGIN
    CREATE TABLE matricula (
        -- NUMBER
        id                    BIGINT        IDENTITY(1,1) PRIMARY KEY,
        student_id            BIGINT        NOT NULL REFERENCES estudiante(id),
        grade_id              BIGINT        NOT NULL REFERENCES grado(id),
        section_id            BIGINT        NOT NULL REFERENCES seccion(id),
        period_id             BIGINT        NOT NULL REFERENCES periodo(id),
        academic_year         INT           NOT NULL,
        -- STRING
        education_level       NVARCHAR(15)  NOT NULL,  -- INICIAL | PRIMARIA | SECUNDARIA
        guardian_dni          NVARCHAR(20)  NULL,
        guardian_first_name   NVARCHAR(100) NULL,
        guardian_last_name    NVARCHAR(100) NULL,
        guardian_relationship NVARCHAR(50)  NULL,
        guardian_phone        NVARCHAR(15)  NULL,
        status                NVARCHAR(15)  NOT NULL DEFAULT N'MATRICULADO',
        -- BOOLEAN
        is_active             BIT           NOT NULL DEFAULT 1,
        -- DATE
        enrollment_date       DATE          NULL,
        -- DECIMAL
        tuition_fee           DECIMAL(10,2) NULL,      -- e.g. 150.00 soles
        -- DATE (audit)
        created_at            DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at            DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at            DATETIME2     NULL,
        restored_at           DATETIME2     NULL
    );
    PRINT 'Table matricula created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'matricula') AND name=N'is_active')   ALTER TABLE matricula ADD is_active   BIT           NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'matricula') AND name=N'tuition_fee') ALTER TABLE matricula ADD tuition_fee DECIMAL(10,2) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'matricula') AND name=N'created_at')  ALTER TABLE matricula ADD created_at  DATETIME2     NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'matricula') AND name=N'updated_at')  ALTER TABLE matricula ADD updated_at  DATETIME2     NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'matricula') AND name=N'deleted_at')  ALTER TABLE matricula ADD deleted_at  DATETIME2     NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'matricula') AND name=N'restored_at') ALTER TABLE matricula ADD restored_at DATETIME2     NULL;
    PRINT 'Table matricula already exists — columns ensured.';
END
GO

-- ── nota (Score) ──────────────────────────────────────────────
-- STRING  : score (literal: AD/A/B/C), notes, status
-- NUMBER  : id (BIGINT), enrollment_id, competency_id, course_id,
--           period_id, teacher_id (BIGINT FK)
-- BOOLEAN : is_active (BIT)
-- DATE    : registration_date (DATE), created_at … (DATETIME2)
-- DECIMAL : score_numeric DECIMAL(5,2) — numeric equivalent of the score (0–20)
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'nota' AND xtype = 'U')
BEGIN
    CREATE TABLE nota (
        -- NUMBER
        id                BIGINT        IDENTITY(1,1) PRIMARY KEY,
        enrollment_id     BIGINT        NOT NULL REFERENCES matricula(id),
        competency_id     BIGINT        NOT NULL REFERENCES competencia(id),
        course_id         BIGINT        NOT NULL REFERENCES curso(id),
        period_id         BIGINT        NOT NULL REFERENCES periodo(id),
        teacher_id        BIGINT        NULL     REFERENCES profesor(id),
        -- STRING
        score             NVARCHAR(5)   NOT NULL,  -- literal grade: AD | A | B | C or numeric string
        notes             NVARCHAR(500) NULL,
        status            NVARCHAR(10)  NOT NULL DEFAULT N'ACTIVO',
        -- BOOLEAN
        is_active         BIT           NOT NULL DEFAULT 1,
        -- DATE
        registration_date DATE          NULL,
        -- DECIMAL
        score_numeric     DECIMAL(5,2)  NULL,       -- numeric equivalent: AD=20, A=17, B=13, C=10
        -- DATE (audit)
        created_at        DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at        DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at        DATETIME2     NULL,
        restored_at       DATETIME2     NULL
    );
    PRINT 'Table nota created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'nota') AND name=N'is_active')      ALTER TABLE nota ADD is_active      BIT          NOT NULL DEFAULT 1;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'nota') AND name=N'score_numeric')  ALTER TABLE nota ADD score_numeric  DECIMAL(5,2) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'nota') AND name=N'created_at')     ALTER TABLE nota ADD created_at     DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'nota') AND name=N'updated_at')     ALTER TABLE nota ADD updated_at     DATETIME2    NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'nota') AND name=N'deleted_at')     ALTER TABLE nota ADD deleted_at     DATETIME2    NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'nota') AND name=N'restored_at')    ALTER TABLE nota ADD restored_at    DATETIME2    NULL;
    PRINT 'Table nota already exists — columns ensured.';
END
GO



-- ── contacto (Contact / Message) ─────────────────────────────
-- STRING  : name, email, subject, message, status
-- NUMBER  : id (BIGINT), reply_count (INT)
-- BOOLEAN : is_read (BIT)
-- DATE    : sent_at (DATETIME2), created_at … (DATETIME2)
-- DECIMAL : (not applicable for messaging)
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'contacto' AND xtype = 'U')
BEGIN
    CREATE TABLE contacto (
        -- NUMBER
        id          BIGINT        IDENTITY(1,1) PRIMARY KEY,
        reply_count INT           NOT NULL DEFAULT 0,
        -- STRING
        name        NVARCHAR(150) NOT NULL,
        email       NVARCHAR(150) NOT NULL,
        subject     NVARCHAR(200) NULL,
        message     NVARCHAR(MAX) NULL,
        status      NVARCHAR(20)  NOT NULL DEFAULT N'PENDIENTE', -- PENDIENTE | LEIDO | RESPONDIDO
        -- BOOLEAN
        is_read     BIT           NOT NULL DEFAULT 0,
        -- DATE
        sent_at     DATETIME2     NULL,
        -- DATE (audit)
        created_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
        updated_at  DATETIME2     NOT NULL DEFAULT GETDATE(),
        deleted_at  DATETIME2     NULL,
        restored_at DATETIME2     NULL
    );
    PRINT 'Table contacto created.';
END
ELSE
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'contacto') AND name=N'reply_count') ALTER TABLE contacto ADD reply_count INT       NOT NULL DEFAULT 0;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'contacto') AND name=N'is_read')     ALTER TABLE contacto ADD is_read     BIT       NOT NULL DEFAULT 0;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'contacto') AND name=N'created_at')  ALTER TABLE contacto ADD created_at  DATETIME2 NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'contacto') AND name=N'updated_at')  ALTER TABLE contacto ADD updated_at  DATETIME2 NOT NULL DEFAULT GETDATE();
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'contacto') AND name=N'deleted_at')  ALTER TABLE contacto ADD deleted_at  DATETIME2 NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'contacto') AND name=N'restored_at') ALTER TABLE contacto ADD restored_at DATETIME2 NULL;
    PRINT 'Table contacto already exists — columns ensured.';
END
GO

-- ── audit_log ─────────────────────────────────────────────────
-- STRING  : entity_name, action, performed_by, old_value, new_value,
--           ip_address, observations
-- NUMBER  : id (BIGINT), entity_id (BIGINT)
-- BOOLEAN : (not applicable — every row is a fact)
-- DATE    : performed_at (DATETIME2)
-- DECIMAL : (not applicable)
-- ─────────────────────────────────────────────────────────────
IF NOT EXISTS (SELECT * FROM sysobjects WHERE name = N'audit_log' AND xtype = 'U')
BEGIN
    CREATE TABLE audit_log (
        -- NUMBER
        id           BIGINT        IDENTITY(1,1) PRIMARY KEY,
        entity_id    BIGINT        NULL,         -- PK of the affected record
        -- STRING
        entity_name  NVARCHAR(100) NOT NULL,     -- Affected entity (Matricula, Nota, etc.)
        action       NVARCHAR(20)  NOT NULL,      -- CREATE | UPDATE | DELETE | RESTORE
        performed_by NVARCHAR(100) NOT NULL DEFAULT N'system',
        old_value    NVARCHAR(MAX) NULL,          -- JSON snapshot before the change (null on CREATE)
        new_value    NVARCHAR(MAX) NULL,          -- JSON snapshot after  the change (null on DELETE)
        ip_address   NVARCHAR(50)  NULL,
        observations NVARCHAR(500) NULL,
        -- DATE
        performed_at DATETIME2     NOT NULL DEFAULT GETDATE()
    );
    PRINT 'Table audit_log created.';
END
GO

-- ============================================================
-- VERIFICATION — table and row counts
-- ============================================================
SELECT t.name AS [Table], p.rows AS [Rows]
FROM sys.tables  t
JOIN sys.partitions p ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
ORDER BY t.name;
GO
