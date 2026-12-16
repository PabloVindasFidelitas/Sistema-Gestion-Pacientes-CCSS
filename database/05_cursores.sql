-- =============================================================
-- 05_cursores.sql
-- Sistema de Gestión de Pacientes - CCSS
-- Cursores explícitos PL/pgSQL
-- Nota académica: Los cursores se utilizan con fines didácticos.
-- Varias de estas operaciones podrían resolverse de forma más
-- eficiente con consultas SQL directas o funciones RETURNS TABLE.
-- =============================================================

-- =============================================
-- Función 1: Resumen de consultas por médico usando cursor
-- Recorre todos los médicos y acumula totales mediante cursor
-- =============================================
CREATE OR REPLACE FUNCTION fn_cursor_resumen_medicos()
RETURNS TABLE (
    id_medico       INT,
    nombre_medico   TEXT,
    especialidad    VARCHAR,
    total_consultas BIGINT
) LANGUAGE plpgsql AS $$
DECLARE
    -- Declaración del cursor explícito
    cur_medicos CURSOR FOR
        SELECT m.id_medico, m.nombre || ' ' || m.apellidos AS nombre_completo, m.especialidad
        FROM medicos m
        WHERE m.estado = 'activo'
        ORDER BY m.apellidos;

    v_id_medico     INT;
    v_nombre        TEXT;
    v_especialidad  VARCHAR;
    v_total         BIGINT;
BEGIN
    -- Apertura del cursor
    OPEN cur_medicos;

    LOOP
        -- FETCH: recuperar la siguiente fila del cursor
        FETCH cur_medicos INTO v_id_medico, v_nombre, v_especialidad;
        EXIT WHEN NOT FOUND;

        -- Consulta del total de consultas para este médico
        SELECT COUNT(*) INTO v_total
        FROM consultas c
        WHERE c.id_medico = v_id_medico;

        -- Retornar la fila acumulada
        id_medico       := v_id_medico;
        nombre_medico   := v_nombre;
        especialidad    := v_especialidad;
        total_consultas := v_total;
        RETURN NEXT;
    END LOOP;

    -- Cierre del cursor
    CLOSE cur_medicos;
END;
$$;

-- =============================================
-- Función 2: Recorrido del historial de un paciente con cursor
-- =============================================
CREATE OR REPLACE FUNCTION fn_cursor_historial_paciente(p_id_paciente INT)
RETURNS TABLE (
    nro             INT,
    fecha_hora      TIMESTAMPTZ,
    medico          TEXT,
    motivo          TEXT,
    diagnostico     TEXT,
    estado_consulta VARCHAR
) LANGUAGE plpgsql AS $$
DECLARE
    cur_historial CURSOR (pac_id INT) FOR
        SELECT c.fecha_hora,
               m.nombre || ' ' || m.apellidos AS nombre_medico,
               c.motivo,
               c.diagnostico,
               c.estado
        FROM consultas c
        JOIN medicos m ON c.id_medico = m.id_medico
        WHERE c.id_paciente = pac_id
        ORDER BY c.fecha_hora DESC;

    v_fecha     TIMESTAMPTZ;
    v_medico    TEXT;
    v_motivo    TEXT;
    v_diag      TEXT;
    v_estado    VARCHAR;
    v_contador  INT := 0;
BEGIN
    OPEN cur_historial(p_id_paciente);

    LOOP
        FETCH cur_historial INTO v_fecha, v_medico, v_motivo, v_diag, v_estado;
        EXIT WHEN NOT FOUND;

        v_contador := v_contador + 1;
        nro             := v_contador;
        fecha_hora      := v_fecha;
        medico          := v_medico;
        motivo          := v_motivo;
        diagnostico     := v_diag;
        estado_consulta := v_estado;
        RETURN NEXT;
    END LOOP;

    CLOSE cur_historial;
END;
$$;

-- =============================================
-- Función 3: Reporte de medicamentos con existencias bajas
-- =============================================
CREATE OR REPLACE FUNCTION fn_cursor_medicamentos_bajo_stock(p_umbral INT DEFAULT 10)
RETURNS TABLE (
    id_medicamento    INT,
    codigo            VARCHAR,
    nombre            VARCHAR,
    existencias       INT,
    fecha_vencimiento DATE,
    alerta            TEXT
) LANGUAGE plpgsql AS $$
DECLARE
    cur_med CURSOR (umbral INT) FOR
        SELECT med.id_medicamento, med.codigo, med.nombre, med.existencias, med.fecha_vencimiento
        FROM medicamentos med
        WHERE med.existencias < umbral AND med.estado = 'activo'
        ORDER BY med.existencias ASC;

    v_id      INT;
    v_codigo  VARCHAR;
    v_nombre  VARCHAR;
    v_exist   INT;
    v_venc    DATE;
BEGIN
    OPEN cur_med(p_umbral);

    LOOP
        FETCH cur_med INTO v_id, v_codigo, v_nombre, v_exist, v_venc;
        EXIT WHEN NOT FOUND;

        id_medicamento    := v_id;
        codigo            := v_codigo;
        nombre            := v_nombre;
        existencias       := v_exist;
        fecha_vencimiento := v_venc;

        -- Determinar nivel de alerta
        IF v_exist = 0 THEN
            alerta := 'SIN EXISTENCIAS';
        ELSIF v_exist <= 3 THEN
            alerta := 'CRÍTICO';
        ELSIF v_exist <= 7 THEN
            alerta := 'MUY BAJO';
        ELSE
            alerta := 'BAJO';
        END IF;

        RETURN NEXT;
    END LOOP;

    CLOSE cur_med;
END;
$$;
