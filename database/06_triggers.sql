-- =============================================================
-- 06_triggers.sql
-- Sistema de Gestión de Pacientes - CCSS
-- Disparadores (triggers) PL/pgSQL
-- =============================================================

-- =============================================================
-- Función genérica de auditoría
-- Registra INSERT, UPDATE y DELETE en la tabla auditoria
-- =============================================================
CREATE OR REPLACE FUNCTION fn_trigger_auditoria()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO auditoria(tabla_afectada, operacion, datos_anteriores, datos_nuevos)
        VALUES (TG_TABLE_NAME, 'INSERT', NULL, to_jsonb(NEW));
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO auditoria(tabla_afectada, operacion, datos_anteriores, datos_nuevos)
        VALUES (TG_TABLE_NAME, 'UPDATE', to_jsonb(OLD), to_jsonb(NEW));
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO auditoria(tabla_afectada, operacion, datos_anteriores, datos_nuevos)
        VALUES (TG_TABLE_NAME, 'DELETE', to_jsonb(OLD), NULL);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;

-- =============================================================
-- Función para actualizar updated_at automáticamente
-- =============================================================
CREATE OR REPLACE FUNCTION fn_trigger_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$;

-- =============================================================
-- Función para validar que existencias no queden negativas
-- =============================================================
CREATE OR REPLACE FUNCTION fn_trigger_existencias_positivas()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.existencias < 0 THEN
        RAISE EXCEPTION 'Las existencias del medicamento no pueden ser negativas. Valor recibido: %', NEW.existencias;
    END IF;
    RETURN NEW;
END;
$$;

-- =============================================================
-- Función para validar reglas de negocio en consultas médicas
-- Un médico inactivo no puede tener consultas en estado programada/en_curso
-- =============================================================
CREATE OR REPLACE FUNCTION fn_trigger_validar_consulta()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
DECLARE
    v_estado_medico VARCHAR(10);
BEGIN
    SELECT estado INTO v_estado_medico FROM medicos WHERE id_medico = NEW.id_medico;
    IF v_estado_medico = 'inactivo' AND NEW.estado IN ('programada', 'en_curso') THEN
        RAISE EXCEPTION 'El médico seleccionado está inactivo y no puede atender consultas.';
    END IF;
    RETURN NEW;
END;
$$;

-- =============================================================
-- APLICACIÓN DE TRIGGERS
-- =============================================================

-- ---- Triggers de updated_at ----
DROP TRIGGER IF EXISTS trg_updated_at_pacientes ON pacientes;
CREATE TRIGGER trg_updated_at_pacientes
    BEFORE UPDATE ON pacientes
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_updated_at();

DROP TRIGGER IF EXISTS trg_updated_at_medicos ON medicos;
CREATE TRIGGER trg_updated_at_medicos
    BEFORE UPDATE ON medicos
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_updated_at();

DROP TRIGGER IF EXISTS trg_updated_at_centros ON centros_salud;
CREATE TRIGGER trg_updated_at_centros
    BEFORE UPDATE ON centros_salud
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_updated_at();

DROP TRIGGER IF EXISTS trg_updated_at_consultas ON consultas;
CREATE TRIGGER trg_updated_at_consultas
    BEFORE UPDATE ON consultas
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_updated_at();

DROP TRIGGER IF EXISTS trg_updated_at_medicamentos ON medicamentos;
CREATE TRIGGER trg_updated_at_medicamentos
    BEFORE UPDATE ON medicamentos
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_updated_at();

DROP TRIGGER IF EXISTS trg_updated_at_prescripciones ON prescripciones;
CREATE TRIGGER trg_updated_at_prescripciones
    BEFORE UPDATE ON prescripciones
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_updated_at();

DROP TRIGGER IF EXISTS trg_updated_at_laboratorios ON laboratorios;
CREATE TRIGGER trg_updated_at_laboratorios
    BEFORE UPDATE ON laboratorios
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_updated_at();

DROP TRIGGER IF EXISTS trg_updated_at_procedimientos ON procedimientos;
CREATE TRIGGER trg_updated_at_procedimientos
    BEFORE UPDATE ON procedimientos
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_updated_at();

-- ---- Trigger de existencias positivas en medicamentos ----
DROP TRIGGER IF EXISTS trg_existencias_positivas ON medicamentos;
CREATE TRIGGER trg_existencias_positivas
    BEFORE INSERT OR UPDATE ON medicamentos
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_existencias_positivas();

-- ---- Trigger de validación de consulta médica ----
DROP TRIGGER IF EXISTS trg_validar_consulta ON consultas;
CREATE TRIGGER trg_validar_consulta
    BEFORE INSERT OR UPDATE ON consultas
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_validar_consulta();

-- ---- Triggers de auditoría ----
DROP TRIGGER IF EXISTS trg_auditoria_pacientes ON pacientes;
CREATE TRIGGER trg_auditoria_pacientes
    AFTER INSERT OR UPDATE OR DELETE ON pacientes
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_auditoria();

DROP TRIGGER IF EXISTS trg_auditoria_medicos ON medicos;
CREATE TRIGGER trg_auditoria_medicos
    AFTER INSERT OR UPDATE OR DELETE ON medicos
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_auditoria();

DROP TRIGGER IF EXISTS trg_auditoria_consultas ON consultas;
CREATE TRIGGER trg_auditoria_consultas
    AFTER INSERT OR UPDATE OR DELETE ON consultas
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_auditoria();

DROP TRIGGER IF EXISTS trg_auditoria_medicamentos ON medicamentos;
CREATE TRIGGER trg_auditoria_medicamentos
    AFTER INSERT OR UPDATE OR DELETE ON medicamentos
    FOR EACH ROW EXECUTE FUNCTION fn_trigger_auditoria();
