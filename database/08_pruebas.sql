-- =============================================================
-- 08_pruebas.sql
-- Sistema de Gestión de Pacientes - CCSS
-- Consultas de prueba para verificar la instalación
-- =============================================================

-- Verificar tablas creadas
SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- Verificar conteo de registros
SELECT 'centros_salud'   AS tabla, COUNT(*) AS total FROM centros_salud
UNION ALL SELECT 'medicos',        COUNT(*) FROM medicos
UNION ALL SELECT 'pacientes',      COUNT(*) FROM pacientes
UNION ALL SELECT 'medicamentos',   COUNT(*) FROM medicamentos
UNION ALL SELECT 'consultas',      COUNT(*) FROM consultas
UNION ALL SELECT 'laboratorios',   COUNT(*) FROM laboratorios
UNION ALL SELECT 'prescripciones', COUNT(*) FROM prescripciones
UNION ALL SELECT 'procedimientos', COUNT(*) FROM procedimientos
UNION ALL SELECT 'auditoria',      COUNT(*) FROM auditoria;

-- Probar función de indicadores de inicio
SELECT * FROM fn_indicadores_inicio();

-- Probar función de historial de paciente
SELECT * FROM fn_historial_paciente(1);

-- Probar función de medicamentos con stock bajo
SELECT * FROM fn_medicamentos_stock_bajo(10);

-- Probar función de búsqueda por alergia JSONB
SELECT * FROM fn_pacientes_por_alergia('Penicilina');

-- Probar vistas
SELECT * FROM v_historial_medico LIMIT 5;
SELECT * FROM v_consultas_completas LIMIT 5;
SELECT * FROM v_prescripciones_detalle LIMIT 5;
SELECT * FROM v_resultados_laboratorio LIMIT 5;
SELECT * FROM v_medicamentos_stock_bajo;
SELECT * FROM v_consultas_por_centro;

-- Probar cursores
SELECT * FROM fn_cursor_resumen_medicos();
SELECT * FROM fn_cursor_historial_paciente(1);
SELECT * FROM fn_cursor_medicamentos_bajo_stock(10);

-- Probar operadores JSONB
-- Buscar pacientes con alergias a Penicilina
SELECT cedula, nombre, apellidos, info_medica->>'alergias' AS alergias
FROM pacientes
WHERE info_medica @> '{"alergias": ["Penicilina"]}';

-- Consultar atributo específico de JSONB (signos vitales)
SELECT id_consulta, signos_vitales->>'presion_arterial' AS presion,
       (signos_vitales->>'temperatura')::FLOAT AS temperatura
FROM consultas
WHERE signos_vitales->>'presion_arterial' IS NOT NULL
LIMIT 5;

-- Actualizar JSONB con jsonb_set
UPDATE pacientes
SET info_medica = jsonb_set(info_medica, '{observaciones}', '"Control actualizado por prueba SQL"', true)
WHERE cedula = '1-0100-0001';

-- Verificar la auditoría generada por el trigger
SELECT tabla_afectada, operacion, fecha_hora
FROM auditoria
ORDER BY fecha_hora DESC
LIMIT 10;

-- Probar trigger de existencias negativas (debe lanzar error)
-- DO $$
-- BEGIN
--     UPDATE medicamentos SET existencias = -1 WHERE id_medicamento = 1;
-- EXCEPTION
--     WHEN OTHERS THEN
--         RAISE NOTICE 'Trigger funcionó: %', SQLERRM;
-- END;
-- $$;
