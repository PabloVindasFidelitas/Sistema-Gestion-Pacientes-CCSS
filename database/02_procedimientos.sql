-- =============================================================
-- 02_procedimientos.sql
-- Sistema de Gestión de Pacientes - CCSS
-- Procedimientos almacenados PL/pgSQL (mínimo 24)
-- =============================================================

-- =============================================
-- CENTROS DE SALUD
-- =============================================
CREATE OR REPLACE PROCEDURE sp_insertar_centro(
    p_nombre      VARCHAR,
    p_tipo_centro VARCHAR,
    p_provincia   VARCHAR,
    p_canton      VARCHAR,
    p_direccion   TEXT,
    p_telefono    VARCHAR,
    p_estado      VARCHAR DEFAULT 'activo'
)
LANGUAGE plpgsql AS $$
BEGIN
    IF p_nombre IS NULL OR TRIM(p_nombre) = '' THEN
        RAISE EXCEPTION 'El nombre del centro de salud es obligatorio.';
    END IF;
    INSERT INTO centros_salud(nombre, tipo_centro, provincia, canton, direccion, telefono, estado)
    VALUES (TRIM(p_nombre), p_tipo_centro, p_provincia, p_canton, p_direccion, p_telefono, p_estado);
END;
$$;

CREATE OR REPLACE PROCEDURE sp_actualizar_centro(
    p_id          INT,
    p_nombre      VARCHAR,
    p_tipo_centro VARCHAR,
    p_provincia   VARCHAR,
    p_canton      VARCHAR,
    p_direccion   TEXT,
    p_telefono    VARCHAR,
    p_estado      VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM centros_salud WHERE id_centro = p_id) THEN
        RAISE EXCEPTION 'Centro de salud con id % no encontrado.', p_id;
    END IF;
    UPDATE centros_salud
    SET nombre = TRIM(p_nombre), tipo_centro = p_tipo_centro,
        provincia = p_provincia, canton = p_canton,
        direccion = p_direccion, telefono = p_telefono, estado = p_estado
    WHERE id_centro = p_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_eliminar_centro(p_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM medicos WHERE id_centro = p_id) THEN
        RAISE EXCEPTION 'No se puede eliminar el centro porque tiene médicos asignados.';
    END IF;
    IF EXISTS (SELECT 1 FROM consultas WHERE id_centro = p_id) THEN
        RAISE EXCEPTION 'No se puede eliminar el centro porque tiene consultas registradas.';
    END IF;
    DELETE FROM centros_salud WHERE id_centro = p_id;
END;
$$;

-- =============================================
-- MÉDICOS
-- =============================================
CREATE OR REPLACE PROCEDURE sp_insertar_medico(
    p_codigo_prof  VARCHAR,
    p_nombre       VARCHAR,
    p_apellidos    VARCHAR,
    p_especialidad VARCHAR,
    p_telefono     VARCHAR,
    p_correo       VARCHAR,
    p_id_centro    INT,
    p_estado       VARCHAR DEFAULT 'activo'
)
LANGUAGE plpgsql AS $$
BEGIN
    IF TRIM(p_nombre) = '' OR TRIM(p_apellidos) = '' THEN
        RAISE EXCEPTION 'El nombre y apellidos del médico son obligatorios.';
    END IF;
    IF EXISTS (SELECT 1 FROM medicos WHERE codigo_prof = p_codigo_prof) THEN
        RAISE EXCEPTION 'Ya existe un médico con el código profesional %.', p_codigo_prof;
    END IF;
    INSERT INTO medicos(codigo_prof, nombre, apellidos, especialidad, telefono, correo, id_centro, estado)
    VALUES (p_codigo_prof, TRIM(p_nombre), TRIM(p_apellidos), p_especialidad, p_telefono, p_correo, p_id_centro, p_estado);
END;
$$;

CREATE OR REPLACE PROCEDURE sp_actualizar_medico(
    p_id           INT,
    p_codigo_prof  VARCHAR,
    p_nombre       VARCHAR,
    p_apellidos    VARCHAR,
    p_especialidad VARCHAR,
    p_telefono     VARCHAR,
    p_correo       VARCHAR,
    p_id_centro    INT,
    p_estado       VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM medicos WHERE id_medico = p_id) THEN
        RAISE EXCEPTION 'Médico con id % no encontrado.', p_id;
    END IF;
    UPDATE medicos
    SET codigo_prof = p_codigo_prof, nombre = TRIM(p_nombre), apellidos = TRIM(p_apellidos),
        especialidad = p_especialidad, telefono = p_telefono, correo = p_correo,
        id_centro = p_id_centro, estado = p_estado
    WHERE id_medico = p_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_eliminar_medico(p_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM consultas WHERE id_medico = p_id) THEN
        RAISE EXCEPTION 'No se puede eliminar el médico porque tiene consultas registradas.';
    END IF;
    DELETE FROM medicos WHERE id_medico = p_id;
END;
$$;

-- =============================================
-- PACIENTES
-- =============================================
CREATE OR REPLACE PROCEDURE sp_insertar_paciente(
    p_cedula      VARCHAR,
    p_nombre      VARCHAR,
    p_apellidos   VARCHAR,
    p_fecha_nac   DATE,
    p_sexo        CHAR,
    p_telefono    VARCHAR,
    p_correo      VARCHAR,
    p_direccion   TEXT,
    p_tipo_sangre VARCHAR,
    p_estado      VARCHAR DEFAULT 'activo',
    p_info_medica JSONB   DEFAULT '{}'
)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM pacientes WHERE cedula = p_cedula) THEN
        RAISE EXCEPTION 'Ya existe un paciente con la cédula %.', p_cedula;
    END IF;
    INSERT INTO pacientes(cedula, nombre, apellidos, fecha_nac, sexo, telefono, correo,
                          direccion, tipo_sangre, estado, info_medica)
    VALUES (p_cedula, TRIM(p_nombre), TRIM(p_apellidos), p_fecha_nac, p_sexo,
            p_telefono, p_correo, p_direccion, p_tipo_sangre, p_estado, p_info_medica);
END;
$$;

CREATE OR REPLACE PROCEDURE sp_actualizar_paciente(
    p_id          INT,
    p_cedula      VARCHAR,
    p_nombre      VARCHAR,
    p_apellidos   VARCHAR,
    p_fecha_nac   DATE,
    p_sexo        CHAR,
    p_telefono    VARCHAR,
    p_correo      VARCHAR,
    p_direccion   TEXT,
    p_tipo_sangre VARCHAR,
    p_estado      VARCHAR,
    p_info_medica JSONB
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pacientes WHERE id_paciente = p_id) THEN
        RAISE EXCEPTION 'Paciente con id % no encontrado.', p_id;
    END IF;
    UPDATE pacientes
    SET cedula = p_cedula, nombre = TRIM(p_nombre), apellidos = TRIM(p_apellidos),
        fecha_nac = p_fecha_nac, sexo = p_sexo, telefono = p_telefono,
        correo = p_correo, direccion = p_direccion, tipo_sangre = p_tipo_sangre,
        estado = p_estado, info_medica = p_info_medica
    WHERE id_paciente = p_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_eliminar_paciente(p_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM consultas WHERE id_paciente = p_id) THEN
        RAISE EXCEPTION 'No se puede eliminar el paciente porque tiene consultas registradas.';
    END IF;
    DELETE FROM pacientes WHERE id_paciente = p_id;
END;
$$;

-- =============================================
-- CONSULTAS MÉDICAS
-- =============================================
CREATE OR REPLACE PROCEDURE sp_insertar_consulta(
    p_id_paciente    INT,
    p_id_medico      INT,
    p_id_centro      INT,
    p_fecha_hora     TIMESTAMPTZ,
    p_motivo         TEXT,
    p_diagnostico    TEXT,
    p_observaciones  TEXT,
    p_estado         VARCHAR DEFAULT 'programada',
    p_signos_vitales JSONB   DEFAULT '{}'
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pacientes WHERE id_paciente = p_id_paciente AND estado = 'activo') THEN
        RAISE EXCEPTION 'El paciente indicado no existe o está inactivo.';
    END IF;
    INSERT INTO consultas(id_paciente, id_medico, id_centro, fecha_hora, motivo,
                          diagnostico, observaciones, estado, signos_vitales)
    VALUES (p_id_paciente, p_id_medico, p_id_centro, p_fecha_hora, p_motivo,
            p_diagnostico, p_observaciones, p_estado, p_signos_vitales);
END;
$$;

CREATE OR REPLACE PROCEDURE sp_actualizar_consulta(
    p_id             INT,
    p_id_paciente    INT,
    p_id_medico      INT,
    p_id_centro      INT,
    p_fecha_hora     TIMESTAMPTZ,
    p_motivo         TEXT,
    p_diagnostico    TEXT,
    p_observaciones  TEXT,
    p_estado         VARCHAR,
    p_signos_vitales JSONB
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM consultas WHERE id_consulta = p_id) THEN
        RAISE EXCEPTION 'Consulta con id % no encontrada.', p_id;
    END IF;
    UPDATE consultas
    SET id_paciente = p_id_paciente, id_medico = p_id_medico, id_centro = p_id_centro,
        fecha_hora = p_fecha_hora, motivo = p_motivo, diagnostico = p_diagnostico,
        observaciones = p_observaciones, estado = p_estado, signos_vitales = p_signos_vitales
    WHERE id_consulta = p_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_eliminar_consulta(p_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM prescripciones WHERE id_consulta = p_id) THEN
        RAISE EXCEPTION 'No se puede eliminar la consulta porque tiene prescripciones.';
    END IF;
    IF EXISTS (SELECT 1 FROM laboratorios WHERE id_consulta = p_id) THEN
        RAISE EXCEPTION 'No se puede eliminar la consulta porque tiene exámenes de laboratorio.';
    END IF;
    IF EXISTS (SELECT 1 FROM procedimientos WHERE id_consulta = p_id) THEN
        RAISE EXCEPTION 'No se puede eliminar la consulta porque tiene procedimientos.';
    END IF;
    DELETE FROM consultas WHERE id_consulta = p_id;
END;
$$;

-- =============================================
-- MEDICAMENTOS
-- =============================================
CREATE OR REPLACE PROCEDURE sp_insertar_medicamento(
    p_codigo          VARCHAR,
    p_nombre          VARCHAR,
    p_descripcion     TEXT,
    p_presentacion    VARCHAR,
    p_concentracion   VARCHAR,
    p_existencias     INT,
    p_fecha_venc      DATE,
    p_estado          VARCHAR DEFAULT 'activo'
)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM medicamentos WHERE codigo = p_codigo) THEN
        RAISE EXCEPTION 'Ya existe un medicamento con el código %.', p_codigo;
    END IF;
    INSERT INTO medicamentos(codigo, nombre, descripcion, presentacion, concentracion,
                             existencias, fecha_vencimiento, estado)
    VALUES (p_codigo, TRIM(p_nombre), p_descripcion, p_presentacion, p_concentracion,
            p_existencias, p_fecha_venc, p_estado);
END;
$$;

CREATE OR REPLACE PROCEDURE sp_actualizar_medicamento(
    p_id            INT,
    p_codigo        VARCHAR,
    p_nombre        VARCHAR,
    p_descripcion   TEXT,
    p_presentacion  VARCHAR,
    p_concentracion VARCHAR,
    p_existencias   INT,
    p_fecha_venc    DATE,
    p_estado        VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM medicamentos WHERE id_medicamento = p_id) THEN
        RAISE EXCEPTION 'Medicamento con id % no encontrado.', p_id;
    END IF;
    UPDATE medicamentos
    SET codigo = p_codigo, nombre = TRIM(p_nombre), descripcion = p_descripcion,
        presentacion = p_presentacion, concentracion = p_concentracion,
        existencias = p_existencias, fecha_vencimiento = p_fecha_venc, estado = p_estado
    WHERE id_medicamento = p_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_eliminar_medicamento(p_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM prescripciones WHERE id_medicamento = p_id) THEN
        RAISE EXCEPTION 'No se puede eliminar el medicamento porque está en prescripciones.';
    END IF;
    DELETE FROM medicamentos WHERE id_medicamento = p_id;
END;
$$;

-- =============================================
-- PRESCRIPCIONES
-- =============================================
CREATE OR REPLACE PROCEDURE sp_insertar_prescripcion(
    p_id_consulta    INT,
    p_id_medicamento INT,
    p_dosis          VARCHAR,
    p_frecuencia     VARCHAR,
    p_duracion       VARCHAR,
    p_indicaciones   TEXT,
    p_fecha_emision  DATE,
    p_estado         VARCHAR DEFAULT 'activa'
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM consultas WHERE id_consulta = p_id_consulta) THEN
        RAISE EXCEPTION 'La consulta indicada no existe.';
    END IF;
    INSERT INTO prescripciones(id_consulta, id_medicamento, dosis, frecuencia, duracion,
                               indicaciones, fecha_emision, estado)
    VALUES (p_id_consulta, p_id_medicamento, p_dosis, p_frecuencia, p_duracion,
            p_indicaciones, p_fecha_emision, p_estado);
END;
$$;

CREATE OR REPLACE PROCEDURE sp_actualizar_prescripcion(
    p_id             INT,
    p_id_consulta    INT,
    p_id_medicamento INT,
    p_dosis          VARCHAR,
    p_frecuencia     VARCHAR,
    p_duracion       VARCHAR,
    p_indicaciones   TEXT,
    p_fecha_emision  DATE,
    p_estado         VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM prescripciones WHERE id_prescripcion = p_id) THEN
        RAISE EXCEPTION 'Prescripción con id % no encontrada.', p_id;
    END IF;
    UPDATE prescripciones
    SET id_consulta = p_id_consulta, id_medicamento = p_id_medicamento,
        dosis = p_dosis, frecuencia = p_frecuencia, duracion = p_duracion,
        indicaciones = p_indicaciones, fecha_emision = p_fecha_emision, estado = p_estado
    WHERE id_prescripcion = p_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_eliminar_prescripcion(p_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    DELETE FROM prescripciones WHERE id_prescripcion = p_id;
END;
$$;

-- =============================================
-- LABORATORIOS
-- =============================================
CREATE OR REPLACE PROCEDURE sp_insertar_laboratorio(
    p_id_consulta     INT,
    p_tipo_examen     VARCHAR,
    p_fecha_solicitud DATE,
    p_fecha_resultado DATE,
    p_resultados      JSONB,
    p_observaciones   TEXT,
    p_estado          VARCHAR DEFAULT 'solicitado'
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM consultas WHERE id_consulta = p_id_consulta) THEN
        RAISE EXCEPTION 'La consulta indicada no existe.';
    END IF;
    INSERT INTO laboratorios(id_consulta, tipo_examen, fecha_solicitud, fecha_resultado,
                             resultados, observaciones, estado)
    VALUES (p_id_consulta, p_tipo_examen, p_fecha_solicitud, p_fecha_resultado,
            p_resultados, p_observaciones, p_estado);
END;
$$;

CREATE OR REPLACE PROCEDURE sp_actualizar_laboratorio(
    p_id              INT,
    p_id_consulta     INT,
    p_tipo_examen     VARCHAR,
    p_fecha_solicitud DATE,
    p_fecha_resultado DATE,
    p_resultados      JSONB,
    p_observaciones   TEXT,
    p_estado          VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM laboratorios WHERE id_laboratorio = p_id) THEN
        RAISE EXCEPTION 'Laboratorio con id % no encontrado.', p_id;
    END IF;
    UPDATE laboratorios
    SET id_consulta = p_id_consulta, tipo_examen = p_tipo_examen,
        fecha_solicitud = p_fecha_solicitud, fecha_resultado = p_fecha_resultado,
        resultados = p_resultados, observaciones = p_observaciones, estado = p_estado
    WHERE id_laboratorio = p_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_eliminar_laboratorio(p_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    DELETE FROM laboratorios WHERE id_laboratorio = p_id;
END;
$$;

-- =============================================
-- PROCEDIMIENTOS MÉDICOS
-- =============================================
CREATE OR REPLACE PROCEDURE sp_insertar_procedimiento(
    p_id_consulta     INT,
    p_nombre_proc     VARCHAR,
    p_descripcion     TEXT,
    p_fecha_realiz    DATE,
    p_resultado       TEXT,
    p_observaciones   TEXT,
    p_estado          VARCHAR DEFAULT 'programado'
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM consultas WHERE id_consulta = p_id_consulta) THEN
        RAISE EXCEPTION 'La consulta indicada no existe.';
    END IF;
    INSERT INTO procedimientos(id_consulta, nombre_proc, descripcion, fecha_realizacion,
                               resultado, observaciones, estado)
    VALUES (p_id_consulta, p_nombre_proc, p_descripcion, p_fecha_realiz,
            p_resultado, p_observaciones, p_estado);
END;
$$;

CREATE OR REPLACE PROCEDURE sp_actualizar_procedimiento(
    p_id              INT,
    p_id_consulta     INT,
    p_nombre_proc     VARCHAR,
    p_descripcion     TEXT,
    p_fecha_realiz    DATE,
    p_resultado       TEXT,
    p_observaciones   TEXT,
    p_estado          VARCHAR
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM procedimientos WHERE id_procedimiento = p_id) THEN
        RAISE EXCEPTION 'Procedimiento con id % no encontrado.', p_id;
    END IF;
    UPDATE procedimientos
    SET id_consulta = p_id_consulta, nombre_proc = p_nombre_proc, descripcion = p_descripcion,
        fecha_realizacion = p_fecha_realiz, resultado = p_resultado,
        observaciones = p_observaciones, estado = p_estado
    WHERE id_procedimiento = p_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_eliminar_procedimiento(p_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    DELETE FROM procedimientos WHERE id_procedimiento = p_id;
END;
$$;
