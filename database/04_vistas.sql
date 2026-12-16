-- =============================================================
-- 04_vistas.sql
-- Sistema de Gestión de Pacientes - CCSS
-- Vistas de consulta
-- =============================================================

-- Vista del historial médico de pacientes
CREATE OR REPLACE VIEW v_historial_medico AS
SELECT
    p.id_paciente,
    p.cedula,
    (p.nombre || ' ' || p.apellidos) AS paciente,
    p.tipo_sangre,
    c.id_consulta,
    c.fecha_hora,
    (m.nombre || ' ' || m.apellidos) AS medico,
    m.especialidad,
    cs.nombre AS centro_salud,
    c.motivo,
    c.diagnostico,
    c.estado AS estado_consulta,
    c.signos_vitales
FROM pacientes p
JOIN consultas c ON p.id_paciente = c.id_paciente
JOIN medicos m ON c.id_medico = m.id_medico
JOIN centros_salud cs ON c.id_centro = cs.id_centro;

-- Vista de consultas con información completa
CREATE OR REPLACE VIEW v_consultas_completas AS
SELECT
    c.id_consulta,
    c.fecha_hora,
    p.cedula,
    (p.nombre || ' ' || p.apellidos) AS paciente,
    (m.nombre || ' ' || m.apellidos) AS medico,
    m.especialidad,
    cs.nombre AS centro_salud,
    cs.provincia,
    c.motivo,
    c.diagnostico,
    c.observaciones,
    c.estado,
    c.signos_vitales
FROM consultas c
JOIN pacientes p ON c.id_paciente = p.id_paciente
JOIN medicos m ON c.id_medico = m.id_medico
JOIN centros_salud cs ON c.id_centro = cs.id_centro;

-- Vista de prescripciones con medicamentos
CREATE OR REPLACE VIEW v_prescripciones_detalle AS
SELECT
    pr.id_prescripcion,
    pr.fecha_emision,
    (p.nombre || ' ' || p.apellidos) AS paciente,
    p.cedula,
    (m.nombre || ' ' || m.apellidos) AS medico,
    med.nombre AS medicamento,
    med.presentacion,
    med.concentracion,
    pr.dosis,
    pr.frecuencia,
    pr.duracion,
    pr.indicaciones,
    pr.estado
FROM prescripciones pr
JOIN consultas c ON pr.id_consulta = c.id_consulta
JOIN pacientes p ON c.id_paciente = p.id_paciente
JOIN medicos m ON c.id_medico = m.id_medico
JOIN medicamentos med ON pr.id_medicamento = med.id_medicamento;

-- Vista de resultados de laboratorio
CREATE OR REPLACE VIEW v_resultados_laboratorio AS
SELECT
    l.id_laboratorio,
    l.tipo_examen,
    l.fecha_solicitud,
    l.fecha_resultado,
    (p.nombre || ' ' || p.apellidos) AS paciente,
    p.cedula,
    (m.nombre || ' ' || m.apellidos) AS medico,
    cs.nombre AS centro_salud,
    l.resultados,
    l.observaciones,
    l.estado
FROM laboratorios l
JOIN consultas c ON l.id_consulta = c.id_consulta
JOIN pacientes p ON c.id_paciente = p.id_paciente
JOIN medicos m ON c.id_medico = m.id_medico
JOIN centros_salud cs ON c.id_centro = cs.id_centro;

-- Vista de medicamentos con existencias bajas (< 10 unidades)
CREATE OR REPLACE VIEW v_medicamentos_stock_bajo AS
SELECT
    id_medicamento,
    codigo,
    nombre,
    presentacion,
    concentracion,
    existencias,
    fecha_vencimiento,
    estado
FROM medicamentos
WHERE existencias < 10 AND estado = 'activo'
ORDER BY existencias ASC;

-- Vista de consultas por centro de salud
CREATE OR REPLACE VIEW v_consultas_por_centro AS
SELECT
    cs.id_centro,
    cs.nombre AS centro_salud,
    cs.tipo_centro,
    cs.provincia,
    COUNT(c.id_consulta) AS total_consultas,
    COUNT(c.id_consulta) FILTER (WHERE c.estado = 'completada') AS completadas,
    COUNT(c.id_consulta) FILTER (WHERE c.estado = 'cancelada') AS canceladas
FROM centros_salud cs
LEFT JOIN consultas c ON cs.id_centro = c.id_centro
GROUP BY cs.id_centro, cs.nombre, cs.tipo_centro, cs.provincia;
