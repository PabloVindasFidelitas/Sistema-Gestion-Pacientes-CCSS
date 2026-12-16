-- =============================================================
-- 03_funciones.sql
-- Sistema de Gestión de Pacientes - CCSS
-- Funciones almacenadas PL/pgSQL
-- =============================================================

-- =============================================
-- Calcular edad de un paciente
-- =============================================
CREATE OR REPLACE FUNCTION fn_calcular_edad(p_fecha_nac DATE)
RETURNS INT LANGUAGE plpgsql AS $$
BEGIN
    RETURN DATE_PART('year', AGE(CURRENT_DATE, p_fecha_nac))::INT;
END;
$$;

-- =============================================
-- Contar consultas por paciente
-- =============================================
CREATE OR REPLACE FUNCTION fn_contar_consultas_paciente(p_id_paciente INT)
RETURNS BIGINT LANGUAGE plpgsql AS $$
DECLARE
    v_total BIGINT;
BEGIN
    SELECT COUNT(*) INTO v_total FROM consultas WHERE id_paciente = p_id_paciente;
    RETURN v_total;
END;
$$;

-- =============================================
-- Contar consultas atendidas por médico
-- =============================================
CREATE OR REPLACE FUNCTION fn_contar_consultas_medico(p_id_medico INT)
RETURNS BIGINT LANGUAGE plpgsql AS $$
DECLARE
    v_total BIGINT;
BEGIN
    SELECT COUNT(*) INTO v_total FROM consultas WHERE id_medico = p_id_medico;
    RETURN v_total;
END;
$$;

-- =============================================
-- Historial médico de un paciente (retorna tabla)
-- =============================================
CREATE OR REPLACE FUNCTION fn_historial_paciente(p_id_paciente INT)
RETURNS TABLE (
    id_consulta     INT,
    fecha_hora      TIMESTAMPTZ,
    medico          TEXT,
    especialidad    VARCHAR,
    centro          VARCHAR,
    motivo          TEXT,
    diagnostico     TEXT,
    estado          VARCHAR
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT
        c.id_consulta,
        c.fecha_hora,
        (m.nombre || ' ' || m.apellidos)::TEXT AS medico,
        m.especialidad,
        cs.nombre AS centro,
        c.motivo,
        c.diagnostico,
        c.estado
    FROM consultas c
    JOIN medicos m ON c.id_medico = m.id_medico
    JOIN centros_salud cs ON c.id_centro = cs.id_centro
    WHERE c.id_paciente = p_id_paciente
    ORDER BY c.fecha_hora DESC;
END;
$$;

-- =============================================
-- Medicamentos con existencias bajas (< umbral)
-- =============================================
CREATE OR REPLACE FUNCTION fn_medicamentos_stock_bajo(p_umbral INT DEFAULT 10)
RETURNS TABLE (
    id_medicamento  INT,
    codigo          VARCHAR,
    nombre          VARCHAR,
    existencias     INT,
    fecha_vencimiento DATE
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT m.id_medicamento, m.codigo, m.nombre, m.existencias, m.fecha_vencimiento
    FROM medicamentos m
    WHERE m.existencias < p_umbral AND m.estado = 'activo'
    ORDER BY m.existencias ASC;
END;
$$;

-- =============================================
-- Buscar pacientes por alergia (operación JSONB)
-- =============================================
CREATE OR REPLACE FUNCTION fn_pacientes_por_alergia(p_alergia TEXT)
RETURNS TABLE (
    id_paciente INT,
    cedula      VARCHAR,
    nombre      TEXT,
    alergias    JSONB
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT
        p.id_paciente,
        p.cedula,
        (p.nombre || ' ' || p.apellidos)::TEXT AS nombre,
        p.info_medica -> 'alergias' AS alergias
    FROM pacientes p
    WHERE p.info_medica -> 'alergias' @> to_jsonb(p_alergia::TEXT)
      AND p.estado = 'activo';
END;
$$;

-- =============================================
-- Listar todos los pacientes (con edad calculada)
-- =============================================
CREATE OR REPLACE FUNCTION fn_listar_pacientes()
RETURNS TABLE (
    id_paciente INT,
    cedula      VARCHAR,
    nombre      TEXT,
    edad        INT,
    sexo        CHAR,
    telefono    VARCHAR,
    tipo_sangre VARCHAR,
    estado      VARCHAR
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT
        p.id_paciente,
        p.cedula,
        (p.nombre || ' ' || p.apellidos)::TEXT AS nombre,
        fn_calcular_edad(p.fecha_nac) AS edad,
        p.sexo,
        p.telefono,
        p.tipo_sangre,
        p.estado
    FROM pacientes p
    ORDER BY p.apellidos, p.nombre;
END;
$$;

-- =============================================
-- Listar todos los médicos
-- =============================================
CREATE OR REPLACE FUNCTION fn_listar_medicos()
RETURNS TABLE (
    id_medico    INT,
    codigo_prof  VARCHAR,
    nombre       TEXT,
    especialidad VARCHAR,
    centro       VARCHAR,
    telefono     VARCHAR,
    estado       VARCHAR
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT
        m.id_medico,
        m.codigo_prof,
        (m.nombre || ' ' || m.apellidos)::TEXT AS nombre,
        m.especialidad,
        cs.nombre AS centro,
        m.telefono,
        m.estado
    FROM medicos m
    LEFT JOIN centros_salud cs ON m.id_centro = cs.id_centro
    ORDER BY m.apellidos, m.nombre;
END;
$$;

-- =============================================
-- Reporte resumen de consultas por médico
-- =============================================
CREATE OR REPLACE FUNCTION fn_resumen_consultas_por_medico()
RETURNS TABLE (
    id_medico       INT,
    nombre_medico   TEXT,
    especialidad    VARCHAR,
    total_consultas BIGINT,
    completadas     BIGINT,
    canceladas      BIGINT
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT
        m.id_medico,
        (m.nombre || ' ' || m.apellidos)::TEXT AS nombre_medico,
        m.especialidad,
        COUNT(c.id_consulta) AS total_consultas,
        COUNT(c.id_consulta) FILTER (WHERE c.estado = 'completada') AS completadas,
        COUNT(c.id_consulta) FILTER (WHERE c.estado = 'cancelada') AS canceladas
    FROM medicos m
    LEFT JOIN consultas c ON m.id_medico = c.id_medico
    GROUP BY m.id_medico, m.nombre, m.apellidos, m.especialidad
    ORDER BY total_consultas DESC;
END;
$$;

-- =============================================
-- Consultas con resultados de laboratorio JSONB
-- =============================================
CREATE OR REPLACE FUNCTION fn_resultados_laboratorio(p_id_consulta INT DEFAULT NULL)
RETURNS TABLE (
    id_laboratorio  INT,
    tipo_examen     VARCHAR,
    fecha_solicitud DATE,
    fecha_resultado DATE,
    resultados      JSONB,
    estado          VARCHAR
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT l.id_laboratorio, l.tipo_examen, l.fecha_solicitud,
           l.fecha_resultado, l.resultados, l.estado
    FROM laboratorios l
    WHERE (p_id_consulta IS NULL OR l.id_consulta = p_id_consulta)
    ORDER BY l.fecha_solicitud DESC;
END;
$$;

-- =============================================
-- Indicadores de la página de inicio
-- =============================================
CREATE OR REPLACE FUNCTION fn_indicadores_inicio()
RETURNS TABLE (
    total_pacientes   BIGINT,
    total_medicos     BIGINT,
    total_centros     BIGINT,
    total_consultas   BIGINT,
    total_medicamentos BIGINT
) LANGUAGE plpgsql AS $$
BEGIN
    RETURN QUERY
    SELECT
        (SELECT COUNT(*) FROM pacientes WHERE estado = 'activo'),
        (SELECT COUNT(*) FROM medicos WHERE estado = 'activo'),
        (SELECT COUNT(*) FROM centros_salud WHERE estado = 'activo'),
        (SELECT COUNT(*) FROM consultas),
        (SELECT COUNT(*) FROM medicamentos WHERE estado = 'activo');
END;
$$;
