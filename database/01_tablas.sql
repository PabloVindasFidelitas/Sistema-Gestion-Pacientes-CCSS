-- =============================================================
-- 01_tablas.sql
-- Sistema de Gestión de Pacientes - CCSS
-- Creación de tablas, restricciones e índices
-- =============================================================

-- Tabla de auditoría (se crea primero para ser referenciada por triggers)
CREATE TABLE IF NOT EXISTS auditoria (
    id_auditoria    SERIAL PRIMARY KEY,
    tabla_afectada  VARCHAR(60) NOT NULL,
    operacion       VARCHAR(10) NOT NULL CHECK (operacion IN ('INSERT', 'UPDATE', 'DELETE')),
    fecha_hora      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    usuario_bd      VARCHAR(60) NOT NULL DEFAULT current_user,
    datos_anteriores JSONB,
    datos_nuevos     JSONB
);

-- ---------------------------------------------------------------
-- Centros de salud
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS centros_salud (
    id_centro   SERIAL PRIMARY KEY,
    nombre      VARCHAR(120) NOT NULL,
    tipo_centro VARCHAR(50)  NOT NULL CHECK (tipo_centro IN ('Hospital', 'EBAIS', 'Clínica', 'Centro Especializado')),
    provincia   VARCHAR(40)  NOT NULL,
    canton      VARCHAR(60)  NOT NULL,
    direccion   TEXT,
    telefono    VARCHAR(20),
    estado      VARCHAR(10)  NOT NULL DEFAULT 'activo' CHECK (estado IN ('activo', 'inactivo')),
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------
-- Médicos
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS medicos (
    id_medico       SERIAL PRIMARY KEY,
    codigo_prof     VARCHAR(20)  NOT NULL UNIQUE,
    nombre          VARCHAR(60)  NOT NULL,
    apellidos       VARCHAR(80)  NOT NULL,
    especialidad    VARCHAR(80)  NOT NULL,
    telefono        VARCHAR(20),
    correo          VARCHAR(100),
    id_centro       INT REFERENCES centros_salud(id_centro) ON DELETE RESTRICT,
    estado          VARCHAR(10)  NOT NULL DEFAULT 'activo' CHECK (estado IN ('activo', 'inactivo')),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------
-- Pacientes
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS pacientes (
    id_paciente     SERIAL PRIMARY KEY,
    cedula          VARCHAR(20)  NOT NULL UNIQUE,
    nombre          VARCHAR(60)  NOT NULL,
    apellidos       VARCHAR(80)  NOT NULL,
    fecha_nac       DATE         NOT NULL,
    sexo            CHAR(1)      NOT NULL CHECK (sexo IN ('M', 'F', 'O')),
    telefono        VARCHAR(20),
    correo          VARCHAR(100),
    direccion       TEXT,
    tipo_sangre     VARCHAR(5)   CHECK (tipo_sangre IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    estado          VARCHAR(10)  NOT NULL DEFAULT 'activo' CHECK (estado IN ('activo', 'inactivo')),
    info_medica     JSONB        NOT NULL DEFAULT '{}',
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------
-- Consultas médicas
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS consultas (
    id_consulta     SERIAL PRIMARY KEY,
    id_paciente     INT          NOT NULL REFERENCES pacientes(id_paciente) ON DELETE RESTRICT,
    id_medico       INT          NOT NULL REFERENCES medicos(id_medico) ON DELETE RESTRICT,
    id_centro       INT          NOT NULL REFERENCES centros_salud(id_centro) ON DELETE RESTRICT,
    fecha_hora      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    motivo          TEXT         NOT NULL,
    diagnostico     TEXT,
    observaciones   TEXT,
    estado          VARCHAR(20)  NOT NULL DEFAULT 'programada'
                    CHECK (estado IN ('programada','en_curso','completada','cancelada')),
    signos_vitales  JSONB        NOT NULL DEFAULT '{}',
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------
-- Medicamentos
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS medicamentos (
    id_medicamento  SERIAL PRIMARY KEY,
    codigo          VARCHAR(20)  NOT NULL UNIQUE,
    nombre          VARCHAR(100) NOT NULL,
    descripcion     TEXT,
    presentacion    VARCHAR(60),
    concentracion   VARCHAR(60),
    existencias     INT          NOT NULL DEFAULT 0 CHECK (existencias >= 0),
    fecha_vencimiento DATE,
    estado          VARCHAR(10)  NOT NULL DEFAULT 'activo' CHECK (estado IN ('activo', 'inactivo')),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------
-- Prescripciones (recetas médicas)
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS prescripciones (
    id_prescripcion SERIAL PRIMARY KEY,
    id_consulta     INT          NOT NULL REFERENCES consultas(id_consulta) ON DELETE RESTRICT,
    id_medicamento  INT          NOT NULL REFERENCES medicamentos(id_medicamento) ON DELETE RESTRICT,
    dosis           VARCHAR(60)  NOT NULL,
    frecuencia      VARCHAR(60)  NOT NULL,
    duracion        VARCHAR(60),
    indicaciones    TEXT,
    fecha_emision   DATE         NOT NULL DEFAULT CURRENT_DATE,
    estado          VARCHAR(10)  NOT NULL DEFAULT 'activa' CHECK (estado IN ('activa', 'completada', 'cancelada')),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------
-- Laboratorios (exámenes de laboratorio)
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS laboratorios (
    id_laboratorio  SERIAL PRIMARY KEY,
    id_consulta     INT          NOT NULL REFERENCES consultas(id_consulta) ON DELETE RESTRICT,
    tipo_examen     VARCHAR(100) NOT NULL,
    fecha_solicitud DATE         NOT NULL DEFAULT CURRENT_DATE,
    fecha_resultado DATE,
    resultados      JSONB        NOT NULL DEFAULT '{}',
    observaciones   TEXT,
    estado          VARCHAR(20)  NOT NULL DEFAULT 'solicitado'
                    CHECK (estado IN ('solicitado','en_proceso','completado','cancelado')),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------
-- Procedimientos médicos
-- ---------------------------------------------------------------
CREATE TABLE IF NOT EXISTS procedimientos (
    id_procedimiento SERIAL PRIMARY KEY,
    id_consulta      INT          NOT NULL REFERENCES consultas(id_consulta) ON DELETE RESTRICT,
    nombre_proc      VARCHAR(120) NOT NULL,
    descripcion      TEXT,
    fecha_realizacion DATE        NOT NULL DEFAULT CURRENT_DATE,
    resultado        TEXT,
    observaciones    TEXT,
    estado           VARCHAR(20)  NOT NULL DEFAULT 'programado'
                     CHECK (estado IN ('programado','realizado','cancelado')),
    created_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- =============================================================
-- ÍNDICES
-- =============================================================

-- Índices en llaves foráneas frecuentes
CREATE INDEX IF NOT EXISTS idx_medicos_centro ON medicos(id_centro);
CREATE INDEX IF NOT EXISTS idx_consultas_paciente ON consultas(id_paciente);
CREATE INDEX IF NOT EXISTS idx_consultas_medico ON consultas(id_medico);
CREATE INDEX IF NOT EXISTS idx_consultas_centro ON consultas(id_centro);
CREATE INDEX IF NOT EXISTS idx_prescripciones_consulta ON prescripciones(id_consulta);
CREATE INDEX IF NOT EXISTS idx_prescripciones_medicamento ON prescripciones(id_medicamento);
CREATE INDEX IF NOT EXISTS idx_laboratorios_consulta ON laboratorios(id_consulta);
CREATE INDEX IF NOT EXISTS idx_procedimientos_consulta ON procedimientos(id_consulta);

-- Índice en cedula de pacientes (búsqueda frecuente)
CREATE INDEX IF NOT EXISTS idx_pacientes_cedula ON pacientes(cedula);

-- Índices GIN sobre columnas JSONB (soporte NoSQL / documentos)
CREATE INDEX IF NOT EXISTS idx_gin_info_medica ON pacientes USING GIN (info_medica);
CREATE INDEX IF NOT EXISTS idx_gin_signos_vitales ON consultas USING GIN (signos_vitales);
CREATE INDEX IF NOT EXISTS idx_gin_resultados_lab ON laboratorios USING GIN (resultados);
