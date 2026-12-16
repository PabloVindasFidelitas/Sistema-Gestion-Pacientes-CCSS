-- =============================================================
-- 07_datos_prueba.sql
-- Sistema de Gestión de Pacientes - CCSS
-- Datos ficticios de prueba con contexto costarricense
-- Los INSERT usan ON CONFLICT DO NOTHING para reutilización
-- =============================================================

-- =============================================
-- CENTROS DE SALUD (5)
-- =============================================
INSERT INTO centros_salud (nombre, tipo_centro, provincia, canton, direccion, telefono, estado) VALUES
('Hospital Dr. Rafael Ángel Calderón Guardia', 'Hospital', 'San José', 'San José', 'Av. 9, Calle 17, San José Centro', '2212-1000', 'activo'),
('Hospital San Juan de Dios', 'Hospital', 'San José', 'San José', 'Paseo Colón, San José', '2547-8000', 'activo'),
('EBAIS Villa Bonita', 'EBAIS', 'Alajuela', 'Alajuela', '200 metros norte del parque de Alajuela', '2440-5500', 'activo'),
('Clínica Marcial Fallas', 'Clínica', 'San José', 'Desamparados', 'De la Iglesia de Desamparados, 400 sur', '2259-7000', 'activo'),
('Hospital México', 'Hospital', 'San José', 'La Uruca', 'Autopista General Cañas, La Uruca', '2242-6700', 'activo')
ON CONFLICT DO NOTHING;

-- =============================================
-- MÉDICOS (10)
-- =============================================
INSERT INTO medicos (codigo_prof, nombre, apellidos, especialidad, telefono, correo, id_centro, estado) VALUES
('MED-001', 'Carlos', 'Rodríguez Mora', 'Medicina General', '8800-1001', 'carlos.rodriguez@ccss-ejemplo.cr', 1, 'activo'),
('MED-002', 'María', 'Jiménez Vargas', 'Cardiología', '8800-1002', 'maria.jimenez@ccss-ejemplo.cr', 1, 'activo'),
('MED-003', 'Luis', 'Hernández Quesada', 'Pediatría', '8800-1003', 'luis.hernandez@ccss-ejemplo.cr', 2, 'activo'),
('MED-004', 'Ana', 'Solís Brenes', 'Ginecología', '8800-1004', 'ana.solis@ccss-ejemplo.cr', 2, 'activo'),
('MED-005', 'Jorge', 'Ramírez Castro', 'Ortopedia', '8800-1005', 'jorge.ramirez@ccss-ejemplo.cr', 3, 'activo'),
('MED-006', 'Patricia', 'Mora Alvarado', 'Medicina General', '8800-1006', 'patricia.mora@ccss-ejemplo.cr', 3, 'activo'),
('MED-007', 'Roberto', 'Chaves Núñez', 'Neurología', '8800-1007', 'roberto.chaves@ccss-ejemplo.cr', 4, 'activo'),
('MED-008', 'Carmen', 'Vega Picado', 'Dermatología', '8800-1008', 'carmen.vega@ccss-ejemplo.cr', 4, 'activo'),
('MED-009', 'Andrés', 'Ulate Fallas', 'Psiquiatría', '8800-1009', 'andres.ulate@ccss-ejemplo.cr', 5, 'activo'),
('MED-010', 'Sandra', 'Bolaños Méndez', 'Medicina Interna', '8800-1010', 'sandra.bolanos@ccss-ejemplo.cr', 5, 'activo')
ON CONFLICT (codigo_prof) DO NOTHING;

-- =============================================
-- PACIENTES (20) con JSONB variado
-- =============================================
INSERT INTO pacientes (cedula, nombre, apellidos, fecha_nac, sexo, telefono, correo, direccion, tipo_sangre, estado, info_medica) VALUES
('1-0100-0001', 'Juan', 'Pérez González', '1980-05-15', 'M', '8701-0001', 'juan.perez@ejemplo.cr', 'Barrio Dent, San José', 'O+', 'activo',
 '{"alergias": ["Penicilina", "Polen"], "antecedentes": ["Hipertensión", "Diabetes tipo 2"], "grupo_familiar": "Casado", "observaciones": "Control periódico de glucosa"}'),
('1-0100-0002', 'María', 'Quesada Rojas', '1992-08-22', 'F', '8702-0002', 'maria.quesada@ejemplo.cr', 'Los Yoses, San José', 'A+', 'activo',
 '{"alergias": ["Aspirina"], "antecedentes": ["Asma"], "embarazos": 1, "observaciones": "Usa inhalador"}'),
('1-0200-0003', 'Carlos', 'Brenes Ulate', '1975-03-10', 'M', '8703-0003', 'carlos.brenes@ejemplo.cr', 'Alajuela Centro', 'B+', 'activo',
 '{"alergias": [], "antecedentes": ["Colesterol alto"], "fumador": false, "observaciones": "Dieta baja en grasas"}'),
('2-0150-0004', 'Laura', 'Méndez Vega', '1988-11-30', 'F', '8704-0004', 'laura.mendez@ejemplo.cr', 'Cartago, Tres Ríos', 'AB+', 'activo',
 '{"alergias": ["Latex", "Mariscos"], "antecedentes": [], "observaciones": "Sin antecedentes relevantes"}'),
('3-0300-0005', 'Diego', 'Vargas Solís', '1995-07-04', 'M', '8705-0005', 'diego.vargas@ejemplo.cr', 'Heredia Centro', 'O-', 'activo',
 '{"alergias": ["Penicilina"], "antecedentes": ["Epilepsia"], "medicacion_actual": ["Carbamazepina"], "observaciones": "Control neurológico mensual"}'),
('1-0400-0006', 'Sofía', 'Castro Mora', '2000-01-20', 'F', '8706-0006', 'sofia.castro@ejemplo.cr', 'Escazú, San José', 'A-', 'activo',
 '{"alergias": [], "antecedentes": [], "observaciones": "Paciente joven, controles preventivos"}'),
('4-0100-0007', 'Miguel', 'Araya Chaves', '1965-09-14', 'M', '8707-0007', 'miguel.araya@ejemplo.cr', 'Liberia, Guanacaste', 'B-', 'activo',
 '{"alergias": ["Sulfonamidas"], "antecedentes": ["Infarto de miocardio 2018"], "medicacion_actual": ["Aspirina 81mg", "Atorvastatina"], "observaciones": "Cardiopatía isquémica"}'),
('5-0200-0008', 'Valeria', 'Núñez Picado', '1983-04-05', 'F', '8708-0008', 'valeria.nunez@ejemplo.cr', 'Puntarenas Centro', 'O+', 'activo',
 '{"alergias": ["Polen", "Polvo"], "antecedentes": ["Rinitis alérgica"], "observaciones": "Tratamiento antihistamínico"}'),
('6-0100-0009', 'Rodrigo', 'Fallas Jiménez', '1970-12-28', 'M', '8709-0009', 'rodrigo.fallas@ejemplo.cr', 'Limón Centro', 'AB-', 'activo',
 '{"alergias": [], "antecedentes": ["Hipertensión", "Insuficiencia renal leve"], "observaciones": "Control nefrólogo trimestral"}'),
('7-0300-0010', 'Daniela', 'Ramírez Bolaños', '1998-06-16', 'F', '8710-0010', 'daniela.ramirez@ejemplo.cr', 'Alajuela, Palmares', 'A+', 'activo',
 '{"alergias": ["Penicilina", "Ibuprofeno"], "antecedentes": [], "observaciones": "Hipersensibilidad a AINEs"}'),
('1-0500-0011', 'Gabriel', 'Mora Rodríguez', '1960-02-14', 'M', '8711-0011', 'gabriel.mora@ejemplo.cr', 'Desamparados, San José', 'O+', 'activo',
 '{"alergias": [], "antecedentes": ["Diabetes tipo 2", "Hipertensión"], "medicacion_actual": ["Metformina", "Losartán"], "observaciones": "Control mensual endocrinología"}'),
('1-0600-0012', 'Andrea', 'Hernández López', '1990-10-07', 'F', '8712-0012', 'andrea.hernandez@ejemplo.cr', 'Santa Ana, San José', 'B+', 'activo',
 '{"alergias": ["Sulfas"], "antecedentes": ["Hipotiroidismo"], "medicacion_actual": ["Levotiroxina 50mcg"], "observaciones": "TSH cada 6 meses"}'),
('8-0200-0013', 'Fernando', 'González Ulate', '1955-07-23', 'M', '8713-0013', 'fernando.gonzalez@ejemplo.cr', 'Puntarenas, Esparza', 'O-', 'activo',
 '{"alergias": ["Aspirina", "AINE"], "antecedentes": ["Úlcera gástrica"], "observaciones": "Protector gástrico obligatorio"}'),
('1-0700-0014', 'Mariana', 'Solano Vásquez', '2005-03-11', 'F', '8714-0014', 'mariana.solano@ejemplo.cr', 'Moravia, San José', 'A+', 'activo',
 '{"alergias": [], "antecedentes": [], "observaciones": "Paciente menor de edad, acompañada por tutor"}'),
('2-0300-0015', 'Ricardo', 'Ugalde Brenes', '1945-11-30', 'M', '8715-0015', 'ricardo.ugalde@ejemplo.cr', 'Cartago Centro', 'AB+', 'activo',
 '{"alergias": ["Penicilina", "Sulfonamidas"], "antecedentes": ["EPOC", "Hipertensión"], "fumador": true, "observaciones": "Ex-fumador, control neumología"}'),
('3-0400-0016', 'Paola', 'Vindas Jiménez', '1979-08-19', 'F', '8716-0016', 'paola.vindas@ejemplo.cr', 'Heredia, San Rafael', 'O+', 'activo',
 '{"alergias": [], "antecedentes": ["Migraña crónica"], "medicacion_actual": ["Topiramato"], "observaciones": "Tratamiento preventivo migraña"}'),
('1-0800-0017', 'Ernesto', 'Cascante Mora', '1987-04-25', 'M', '8717-0017', 'ernesto.cascante@ejemplo.cr', 'Alajuelita, San José', 'B-', 'activo',
 '{"alergias": ["Latex"], "antecedentes": [], "observaciones": "Alergia latex confirmar antes de procedimientos"}'),
('4-0200-0018', 'Natalia', 'Acuña Fonseca', '1993-01-08', 'F', '8718-0018', 'natalia.acuna@ejemplo.cr', 'Nicoya, Guanacaste', 'A-', 'activo',
 '{"alergias": ["Polen"], "antecedentes": ["Asma bronquial"], "medicacion_actual": ["Salbutamol"], "observaciones": "Crisis asmáticas ocasionales"}'),
('1-0900-0019', 'Alberto', 'Quesada Chacón', '1972-09-03', 'M', '8719-0019', 'alberto.quesada@ejemplo.cr', 'Tibás, San José', 'O+', 'activo',
 '{"alergias": [], "antecedentes": ["Gota", "Hipertensión"], "medicacion_actual": ["Alopurinol", "Enalapril"], "observaciones": "Dieta baja en purinas"}'),
('5-0300-0020', 'Cristina', 'Méndez Arroyo', '2010-06-14', 'F', '8720-0020', 'cristina.mendez@ejemplo.cr', 'Puntarenas, Barranca', 'AB+', 'activo',
 '{"alergias": [], "antecedentes": [], "observaciones": "Paciente menor, controles de crecimiento"}')
ON CONFLICT (cedula) DO NOTHING;

-- =============================================
-- MEDICAMENTOS (20)
-- =============================================
INSERT INTO medicamentos (codigo, nombre, descripcion, presentacion, concentracion, existencias, fecha_vencimiento, estado) VALUES
('MED-C001', 'Amoxicilina', 'Antibiótico de amplio espectro (penicilina)', 'Cápsulas', '500 mg', 150, '2026-12-31', 'activo'),
('MED-C002', 'Ibuprofeno', 'Antiinflamatorio no esteroideo (AINE)', 'Tabletas', '400 mg', 200, '2027-06-30', 'activo'),
('MED-C003', 'Metformina', 'Antidiabético oral (biguanida)', 'Tabletas', '850 mg', 300, '2026-09-30', 'activo'),
('MED-C004', 'Losartán', 'Antihipertensivo (ARA II)', 'Tabletas', '50 mg', 250, '2027-03-31', 'activo'),
('MED-C005', 'Atorvastatina', 'Hipolipemiante (estatina)', 'Tabletas', '20 mg', 180, '2026-11-30', 'activo'),
('MED-C006', 'Carbamazepina', 'Antiepiléptico', 'Tabletas', '200 mg', 8, '2026-08-31', 'activo'),
('MED-C007', 'Levotiroxina', 'Hormona tiroidea sintética', 'Tabletas', '50 mcg', 5, '2026-07-31', 'activo'),
('MED-C008', 'Salbutamol', 'Broncodilatador beta-2 agonista', 'Inhalador', '100 mcg/dosis', 3, '2026-05-31', 'activo'),
('MED-C009', 'Topiramato', 'Antiepiléptico - preventivo migraña', 'Tabletas', '50 mg', 7, '2026-10-31', 'activo'),
('MED-C010', 'Alopurinol', 'Antigotoso (inhibidor de xantina oxidasa)', 'Tabletas', '300 mg', 100, '2027-01-31', 'activo'),
('MED-C011', 'Enalapril', 'Antihipertensivo (IECA)', 'Tabletas', '10 mg', 220, '2027-04-30', 'activo'),
('MED-C012', 'Omeprazol', 'Inhibidor de bomba de protones (IBP)', 'Cápsulas', '20 mg', 400, '2027-08-31', 'activo'),
('MED-C013', 'Aspirina', 'Ácido acetilsalicílico (antiagregante)', 'Tabletas', '81 mg', 500, '2028-01-31', 'activo'),
('MED-C014', 'Paracetamol', 'Analgésico y antipirético', 'Tabletas', '500 mg', 600, '2027-12-31', 'activo'),
('MED-C015', 'Ciprofloxacino', 'Antibiótico quinolona', 'Tabletas', '500 mg', 2, '2026-04-30', 'activo'),
('MED-C016', 'Diclofenaco', 'Antiinflamatorio no esteroideo (AINE)', 'Tabletas', '50 mg', 15, '2027-02-28', 'activo'),
('MED-C017', 'Captopril', 'Antihipertensivo (IECA de acción corta)', 'Tabletas', '25 mg', 90, '2026-06-30', 'activo'),
('MED-C018', 'Prednisona', 'Corticoesteroide antiinflamatorio', 'Tabletas', '5 mg', 60, '2027-09-30', 'activo'),
('MED-C019', 'Cetirizina', 'Antihistamínico', 'Tabletas', '10 mg', 120, '2027-07-31', 'activo'),
('MED-C020', 'Vitamina D3', 'Suplemento de vitamina D', 'Cápsulas blandas', '1000 UI', 1, '2026-03-31', 'activo')
ON CONFLICT (codigo) DO NOTHING;

-- =============================================
-- CONSULTAS MÉDICAS (30)
-- =============================================
INSERT INTO consultas (id_paciente, id_medico, id_centro, fecha_hora, motivo, diagnostico, observaciones, estado, signos_vitales) VALUES
(1, 1, 1, '2026-01-10 08:00', 'Control de hipertensión y diabetes', 'Hipertensión arterial controlada, Diabetes tipo 2 descompensada', 'Ajuste de dosis de Metformina', 'completada',
 '{"presion_arterial": "150/90", "frecuencia_cardiaca": 82, "temperatura": 36.6, "peso_kg": 85, "talla_cm": 170, "saturacion_o2": 97}'),
(2, 1, 1, '2026-01-15 09:30', 'Tos persistente y dificultad respiratoria', 'Broncoespasmo agudo sobre asma preexistente', 'Se prescribe salbutamol de rescate', 'completada',
 '{"presion_arterial": "120/80", "frecuencia_cardiaca": 95, "temperatura": 37.1, "peso_kg": 60, "talla_cm": 162, "saturacion_o2": 93}'),
(3, 2, 1, '2026-02-05 10:00', 'Dolor torácico y palpitaciones', 'Arritmia benigna, descartar cardiopatía', 'Solicitar Holter 24 horas', 'completada',
 '{"presion_arterial": "130/85", "frecuencia_cardiaca": 110, "temperatura": 36.4, "peso_kg": 90, "talla_cm": 175, "saturacion_o2": 98}'),
(4, 3, 2, '2026-02-12 11:00', 'Control pediátrico de rutina', 'Desarrollo normal para la edad', 'Vacunas al día', 'completada',
 '{"presion_arterial": "100/65", "frecuencia_cardiaca": 88, "temperatura": 36.5, "peso_kg": 55, "talla_cm": 158, "saturacion_o2": 99}'),
(5, 7, 4, '2026-02-20 14:00', 'Crisis convulsiva nocturna', 'Epilepsia focal sintomática', 'Ajuste de Carbamazepina', 'completada',
 '{"presion_arterial": "115/75", "frecuencia_cardiaca": 76, "temperatura": 36.8, "peso_kg": 70, "talla_cm": 177, "saturacion_o2": 98}'),
(6, 1, 1, '2026-03-01 08:30', 'Examen médico preventivo', 'Paciente sana, controles normales', 'Continuar hábitos saludables', 'completada',
 '{"presion_arterial": "110/70", "frecuencia_cardiaca": 68, "temperatura": 36.2, "peso_kg": 55, "talla_cm": 165, "saturacion_o2": 99}'),
(7, 2, 1, '2026-03-05 09:00', 'Seguimiento post-infarto', 'Cardiopatía isquémica estable', 'Continuar medicación', 'completada',
 '{"presion_arterial": "125/80", "frecuencia_cardiaca": 72, "temperatura": 36.3, "peso_kg": 78, "talla_cm": 168, "saturacion_o2": 97}'),
(8, 6, 3, '2026-03-10 10:30', 'Rinitis alérgica', 'Rinitis alérgica estacional', 'Antihistamínico prescrito', 'completada',
 '{"presion_arterial": "118/76", "frecuencia_cardiaca": 74, "temperatura": 36.6, "peso_kg": 65, "talla_cm": 163, "saturacion_o2": 98}'),
(9, 10, 5, '2026-03-18 11:00', 'Control de insuficiencia renal', 'Insuficiencia renal crónica estadio II', 'Referir a nefrología', 'completada',
 '{"presion_arterial": "145/95", "frecuencia_cardiaca": 80, "temperatura": 36.4, "peso_kg": 82, "talla_cm": 172, "saturacion_o2": 96}'),
(10, 1, 1, '2026-04-02 08:00', 'Reacción alérgica a medicamento', 'Hipersensibilidad a Ibuprofeno confirmada', 'Evitar AINEs, usar paracetamol', 'completada',
 '{"presion_arterial": "120/78", "frecuencia_cardiaca": 90, "temperatura": 37.5, "peso_kg": 58, "talla_cm": 160, "saturacion_o2": 97}'),
(11, 1, 1, '2026-04-10 09:00', 'Control diabetes e hipertensión', 'Diabetes tipo 2 y HTA', 'Hemoglobina glucosilada en meta', 'completada',
 '{"presion_arterial": "130/82", "frecuencia_cardiaca": 78, "temperatura": 36.5, "peso_kg": 88, "talla_cm": 169, "saturacion_o2": 97}'),
(12, 10, 5, '2026-04-15 10:00', 'Control hipotiroidismo', 'Hipotiroidismo en tratamiento', 'TSH dentro de rango normal', 'completada',
 '{"presion_arterial": "115/72", "frecuencia_cardiaca": 65, "temperatura": 36.1, "peso_kg": 62, "talla_cm": 161, "saturacion_o2": 99}'),
(13, 1, 1, '2026-04-22 11:30', 'Dolor abdominal recurrente', 'Úlcera gástrica activa', 'Erradicación H. pylori', 'completada',
 '{"presion_arterial": "125/80", "frecuencia_cardiaca": 84, "temperatura": 37.0, "peso_kg": 75, "talla_cm": 173, "saturacion_o2": 98}'),
(14, 3, 2, '2026-05-01 08:00', 'Fiebre y dolor de garganta', 'Faringoamigdalitis bacteriana', 'Antibiótico 10 días', 'completada',
 '{"presion_arterial": "105/65", "frecuencia_cardiaca": 95, "temperatura": 38.5, "peso_kg": 42, "talla_cm": 152, "saturacion_o2": 98}'),
(15, 10, 5, '2026-05-08 09:30', 'Control EPOC', 'EPOC moderado en tratamiento', 'Espirometría trimestral', 'completada',
 '{"presion_arterial": "135/88", "frecuencia_cardiaca": 86, "temperatura": 36.7, "peso_kg": 68, "talla_cm": 170, "saturacion_o2": 91}'),
(16, 8, 4, '2026-05-14 10:00', 'Lesiones cutáneas', 'Dermatitis de contacto', 'Corticoide tópico prescrito', 'completada',
 '{"presion_arterial": "120/75", "frecuencia_cardiaca": 72, "temperatura": 36.4, "peso_kg": 67, "talla_cm": 164, "saturacion_o2": 99}'),
(17, 1, 1, '2026-05-20 08:00', 'Control alergia a Latex', 'Alergia tipo I confirmada', 'Kit epinefrina prescrito', 'completada',
 '{"presion_arterial": "118/74", "frecuencia_cardiaca": 75, "temperatura": 36.3, "peso_kg": 80, "talla_cm": 178, "saturacion_o2": 99}'),
(18, 4, 2, '2026-06-01 09:00', 'Control ginecológico', 'Asma bronquial controlada', 'Continuar inhalador preventivo', 'completada',
 '{"presion_arterial": "112/70", "frecuencia_cardiaca": 70, "temperatura": 36.2, "peso_kg": 56, "talla_cm": 157, "saturacion_o2": 97}'),
(19, 1, 1, '2026-06-10 10:00', 'Control de gota', 'Gota articular crónica', 'Ajuste dosis Alopurinol', 'completada',
 '{"presion_arterial": "138/86", "frecuencia_cardiaca": 80, "temperatura": 36.6, "peso_kg": 86, "talla_cm": 174, "saturacion_o2": 97}'),
(20, 3, 2, '2026-06-18 11:00', 'Control pediátrico', 'Desarrollo normal', 'Programar próxima vacuna', 'completada',
 '{"presion_arterial": "95/60", "frecuencia_cardiaca": 92, "temperatura": 36.4, "peso_kg": 28, "talla_cm": 128, "saturacion_o2": 99}'),
(1, 2, 1, '2026-07-02 08:30', 'Dolor precordial', 'Angina inestable a descartar', 'Hospitalización para observación', 'completada',
 '{"presion_arterial": "160/100", "frecuencia_cardiaca": 98, "temperatura": 36.5, "peso_kg": 86, "talla_cm": 170, "saturacion_o2": 95}'),
(5, 7, 4, '2026-07-10 09:00', 'Control neurológico', 'Epilepsia controlada', 'Mantener Carbamazepina', 'completada',
 '{"presion_arterial": "118/76", "frecuencia_cardiaca": 72, "temperatura": 36.3, "peso_kg": 71, "talla_cm": 177, "saturacion_o2": 99}'),
(11, 1, 1, '2026-07-20 10:30', 'Revisión pie diabético', 'Neuropatía diabética periférica leve', 'Control mensual pie diabético', 'completada',
 '{"presion_arterial": "132/84", "frecuencia_cardiaca": 76, "temperatura": 36.6, "peso_kg": 89, "talla_cm": 169, "saturacion_o2": 97}'),
(2, 10, 5, '2026-08-01 08:00', 'Fiebre y dificultad respiratoria', 'Neumonía leve adquirida en comunidad', 'Antibiótico y reposo', 'completada',
 '{"presion_arterial": "110/68", "frecuencia_cardiaca": 102, "temperatura": 38.9, "peso_kg": 59, "talla_cm": 162, "saturacion_o2": 92}'),
(7, 2, 1, '2026-08-15 09:30', 'Dolor torácico súbito', 'Angina estable', 'Ajuste medicación cardioprotectora', 'completada',
 '{"presion_arterial": "130/82", "frecuencia_cardiaca": 88, "temperatura": 36.4, "peso_kg": 79, "talla_cm": 168, "saturacion_o2": 96}'),
(3, 5, 3, '2026-08-20 11:00', 'Dolor de rodilla', 'Osteoartritis de rodilla', 'Fisioterapia recomendada', 'completada',
 '{"presion_arterial": "128/82", "frecuencia_cardiaca": 74, "temperatura": 36.3, "peso_kg": 91, "talla_cm": 175, "saturacion_o2": 98}'),
(9, 10, 5, '2026-09-05 08:30', 'Control renal trimestral', 'ERC estadio II estable', 'Continuar esquema terapéutico', 'completada',
 '{"presion_arterial": "142/92", "frecuencia_cardiaca": 78, "temperatura": 36.5, "peso_kg": 83, "talla_cm": 172, "saturacion_o2": 96}'),
(16, 7, 4, '2026-09-12 10:00', 'Migraña con aura', 'Migraña con aura', 'Ajuste Topiramato preventivo', 'completada',
 '{"presion_arterial": "120/76", "frecuencia_cardiaca": 68, "temperatura": 36.2, "peso_kg": 68, "talla_cm": 164, "saturacion_o2": 99}'),
(1, 1, 1, '2026-10-01 08:00', 'Control trimestral', 'Hipertensión y diabetes en control', 'Hemoglobina glucosilada 7.1%', 'completada',
 '{"presion_arterial": "138/88", "frecuencia_cardiaca": 80, "temperatura": 36.4, "peso_kg": 84, "talla_cm": 170, "saturacion_o2": 97}'),
(4, 4, 2, '2026-10-10 09:00', 'Control ginecológico anual', 'Sin hallazgos patológicos', 'Papanicolau realizado', 'completada',
 '{"presion_arterial": "108/68", "frecuencia_cardiaca": 70, "temperatura": 36.3, "peso_kg": 56, "talla_cm": 158, "saturacion_o2": 99}'),
(6, 1, 1, '2026-10-20 11:00', 'Malestar general y cansancio', 'Síndrome viral', 'Reposo y hidratación', 'programada',
 '{"presion_arterial": "112/72", "frecuencia_cardiaca": 76, "temperatura": 37.3, "peso_kg": 55, "talla_cm": 165, "saturacion_o2": 98}')
ON CONFLICT DO NOTHING;

-- =============================================
-- EXÁMENES DE LABORATORIO (15)
-- =============================================
INSERT INTO laboratorios (id_consulta, tipo_examen, fecha_solicitud, fecha_resultado, resultados, observaciones, estado) VALUES
(1, 'Hemoglobina glucosilada (HbA1c)', '2026-01-10', '2026-01-15',
 '{"hba1c": {"valor": 8.5, "unidad": "%", "referencia": "< 7.0 %"}, "glucosa_ayunas": {"valor": 165, "unidad": "mg/dL", "referencia": "70-100 mg/dL"}}',
 'HbA1c elevada, ajustar tratamiento', 'completado'),
(2, 'Espirometría', '2026-01-15', '2026-01-20',
 '{"fev1": {"valor": 68, "unidad": "%", "referencia": "> 80 %"}, "fvc": {"valor": 75, "unidad": "%"}, "relacion_fev1_fvc": {"valor": 0.72, "referencia": "> 0.70"}}',
 'Patrón obstructivo leve, consistente con asma', 'completado'),
(3, 'Electrocardiograma', '2026-02-05', '2026-02-05',
 '{"ritmo": "sinusal", "frecuencia_cardiaca": 110, "pr_ms": 160, "qrs_ms": 90, "qt_ms": 400, "hallazgos": "extrasístoles ventriculares aisladas"}',
 'Extrasístoles benignas, seguimiento', 'completado'),
(5, 'Electroencefalograma (EEG)', '2026-02-20', '2026-02-27',
 '{"actividad_basal": "normal", "ondas_delta": false, "punta_onda": true, "localizacion": "temporal izquierdo", "conclusion": "actividad epileptiforme focal"}',
 'Confirma foco epileptogénico temporal izquierdo', 'completado'),
(7, 'Perfil lipídico y función cardíaca', '2026-03-05', '2026-03-10',
 '{"colesterol_total": {"valor": 185, "unidad": "mg/dL"}, "ldl": {"valor": 95, "unidad": "mg/dL"}, "hdl": {"valor": 42, "unidad": "mg/dL"}, "trigliceridos": {"valor": 150, "unidad": "mg/dL"}, "ck_mb": {"valor": 15, "unidad": "U/L"}}',
 'Perfil lipídico en metas con tratamiento', 'completado'),
(9, 'Función renal completa', '2026-03-18', '2026-03-22',
 '{"creatinina": {"valor": 1.8, "unidad": "mg/dL", "referencia": "0.7-1.2"}, "bun": {"valor": 28, "unidad": "mg/dL"}, "tasa_filtracion": {"valor": 48, "unidad": "mL/min/1.73m2"}, "potasio": {"valor": 4.2, "unidad": "mEq/L"}}',
 'TFG 48 mL/min, ERC estadio IIIa', 'completado'),
(11, 'Perfil glucémico completo', '2026-04-10', '2026-04-14',
 '{"hba1c": {"valor": 7.1, "unidad": "%"}, "glucosa_ayunas": {"valor": 128, "unidad": "mg/dL"}, "glucosa_postprandial": {"valor": 155, "unidad": "mg/dL"}}',
 'Control glicémico mejorado respecto a consulta anterior', 'completado'),
(12, 'Perfil tiroideo (TSH, T4L)', '2026-04-15', '2026-04-18',
 '{"tsh": {"valor": 2.1, "unidad": "mUI/L", "referencia": "0.5-4.5"}, "t4_libre": {"valor": 1.3, "unidad": "ng/dL", "referencia": "0.9-1.7"}}',
 'Función tiroidea dentro de rangos normales con levotiroxina', 'completado'),
(13, 'Test de urea en aliento (H. pylori)', '2026-04-22', '2026-04-25',
 '{"resultado": "positivo", "actividad_ureasa": "alta", "cepa_detectada": "H. pylori CagA positivo"}',
 'H. pylori positivo, iniciar terapia erradicadora triple', 'completado'),
(14, 'Cultivo faríngeo', '2026-05-01', '2026-05-04',
 '{"germen_aislado": "Streptococcus pyogenes", "sensibilidad_penicilina": "sensible", "sensibilidad_eritromicina": "sensible", "colonias": "abundantes"}',
 'Confirma faringoamigdalitis estreptocócica', 'completado'),
(21, 'Troponina I y enzimas cardíacas', '2026-07-02', '2026-07-02',
 '{"troponina_i": {"valor": 0.08, "unidad": "ng/mL", "referencia": "< 0.04"}, "ck_mb": {"valor": 25, "unidad": "U/L"}, "bнатрийуретический": "no_aplica"}',
 'Troponina ligeramente elevada, observación hospitalaria indicada', 'completado'),
(24, 'Hemocultivo y cultivo esputo', '2026-08-01', '2026-08-05',
 '{"hemocultivo": "negativo", "cultivo_esputo": {"germen": "Streptococcus pneumoniae", "sensibilidad_amoxicilina": "sensible", "sensibilidad_penicilina": "sensible"}}',
 'Neumonía neumocócica, responde a amoxicilina', 'completado'),
(27, 'Función renal de control', '2026-09-05', '2026-09-08',
 '{"creatinina": {"valor": 1.9, "unidad": "mg/dL"}, "tasa_filtracion": {"valor": 45, "unidad": "mL/min/1.73m2"}, "microalbuminuria": {"valor": 85, "unidad": "mg/g"}}',
 'Leve deterioro de TFG, mantener nefrología', 'completado'),
(29, 'Papanicolau (PAP)', '2026-10-10', '2026-10-15',
 '{"resultado": "NILM", "celulas_escamosas": "normales", "celulas_glandulares": "normales", "inflamacion": "leve", "vph": "negativo"}',
 'Resultado normal, próxima prueba en 3 años', 'completado'),
(28, 'Hemoglobina glucosilada seguimiento', '2026-10-01', '2026-10-04',
 '{"hba1c": {"valor": 7.1, "unidad": "%"}, "glucosa_ayunas": {"valor": 125, "unidad": "mg/dL"}, "insulina_basal": {"valor": 12, "unidad": "uUI/mL"}}',
 'Control glucémico en meta, mantener esquema actual', 'completado')
ON CONFLICT DO NOTHING;

-- =============================================
-- PRESCRIPCIONES (20)
-- =============================================
INSERT INTO prescripciones (id_consulta, id_medicamento, dosis, frecuencia, duracion, indicaciones, fecha_emision, estado) VALUES
(1,  3,  '850 mg', 'Cada 12 horas', '90 días', 'Tomar con alimentos. No suspender sin consultar al médico.', '2026-01-10', 'activa'),
(1,  4,  '50 mg',  'Una vez al día', '90 días', 'Tomar en la mañana. Control de presión en casa.', '2026-01-10', 'activa'),
(2,  8,  '2 puffs', 'Al inicio de broncoespasmo', 'Uso a demanda', 'Usar inhalador de rescate al inicio de síntomas.', '2026-01-15', 'activa'),
(5,  6,  '200 mg', 'Cada 8 horas', '90 días', 'No suspender bruscamente. Control neurológico mensual.', '2026-02-20', 'activa'),
(7,  5,  '20 mg',  'Una vez al día (noche)', '90 días', 'Tomar en la noche. Evitar toronjas.', '2026-03-05', 'activa'),
(7,  13, '81 mg',  'Una vez al día', 'Indefinido', 'Cardioprotección. No suspender sin indicación médica.', '2026-03-05', 'activa'),
(8,  19, '10 mg',  'Una vez al día (noche)', '30 días', 'Tomar en la noche. Puede causar somnolencia.', '2026-03-10', 'activa'),
(9,  11, '10 mg',  'Una vez al día', '90 días', 'Control presión arterial. Monitorear función renal.', '2026-03-18', 'activa'),
(11, 3,  '850 mg', 'Cada 12 horas', '90 días', 'Hemoglobina glucosilada cada 3 meses.', '2026-04-10', 'activa'),
(11, 4,  '50 mg',  'Una vez al día', '90 días', 'Monitoreo de presión en casa.', '2026-04-10', 'activa'),
(12, 7,  '50 mcg', 'Una vez al día (ayunas)', 'Indefinido', 'Tomar 30 min antes del desayuno. No suspender.', '2026-04-15', 'activa'),
(13, 12, '20 mg',  'Cada 12 horas', '14 días', 'Protector gástrico. Tomar 30 min antes de comidas.', '2026-04-22', 'activa'),
(13, 1,  '500 mg', 'Cada 8 horas', '14 días', 'Terapia erradicadora H. pylori. Completar tratamiento.', '2026-04-22', 'completada'),
(14, 1,  '500 mg', 'Cada 8 horas', '10 días', 'Amoxicilina para faringoamigdalitis. Completar el esquema.', '2026-05-01', 'completada'),
(15, 12, '20 mg',  'Una vez al día', '30 días', 'Control síntomas gástricos asociados a EPOC.', '2026-05-08', 'activa'),
(16, 18, '10 mg',  'Una vez al día', '14 días', 'Prednisona oral, reducir dosis gradualmente.', '2026-05-14', 'completada'),
(19, 10, '300 mg', 'Una vez al día', '90 días', 'Alopurinol para control de ácido úrico.', '2026-06-10', 'activa'),
(19, 11, '10 mg',  'Una vez al día', '90 días', 'Control presión arterial.', '2026-06-10', 'activa'),
(24, 1,  '500 mg', 'Cada 8 horas', '7 días', 'Amoxicilina para neumonía. Reposo y abundantes líquidos.', '2026-08-01', 'completada'),
(28, 3,  '850 mg', 'Cada 12 horas', '90 días', 'Continuar Metformina. Control en 3 meses.', '2026-10-01', 'activa')
ON CONFLICT DO NOTHING;

-- =============================================
-- PROCEDIMIENTOS MÉDICOS (15)
-- =============================================
INSERT INTO procedimientos (id_consulta, nombre_proc, descripcion, fecha_realizacion, resultado, observaciones, estado) VALUES
(1,  'Medición de presión arterial', 'Toma de presión arterial en ambos brazos', '2026-01-10', '150/90 mmHg brazo derecho, 148/88 mmHg brazo izquierdo', 'Hipertensión confirmada', 'realizado'),
(2,  'Nebulización con broncodilatador', 'Nebulización de salbutamol 2.5 mg en solución fisiológica 3 cc', '2026-01-15', 'Mejoría de saturación O2 de 93% a 97%', 'Respuesta favorable', 'realizado'),
(3,  'Electrocardiograma de 12 derivaciones', 'ECG estándar de 12 derivaciones', '2026-02-05', 'Extrasístoles ventriculares aisladas, ritmo sinusal', 'Sin cambios isquémicos agudos', 'realizado'),
(5,  'Extracción de sangre para EEG', 'Preparación para electroencefalograma, extracción de muestra', '2026-02-20', 'Muestra obtenida sin complicaciones', 'Envío a laboratorio de neurofisiología', 'realizado'),
(7,  'Ecocardiograma transtorácico', 'Ecocardiograma para evaluación de función ventricular', '2026-03-05', 'FE 55%, sin alteraciones de motilidad regional, válvulas normales', 'Función ventricular preservada', 'realizado'),
(9,  'Toma de muestra para función renal', 'Extracción de sangre y orina para perfil renal', '2026-03-18', 'Muestras obtenidas, remitidas a laboratorio', 'Sin complicaciones', 'realizado'),
(13, 'Endoscopia digestiva alta', 'Endoscopia para visualización de mucosa gástrica', '2026-04-25', 'Úlcera gástrica antral 0.8 cm, mucosa eritematosa difusa', 'Biopsia tomada para H. pylori y descarte neoplasia', 'realizado'),
(14, 'Hisopado faríngeo para cultivo', 'Toma de muestra faríngea para cultivo bacteriológico', '2026-05-01', 'Muestra de exudado faríngeo obtenida', 'Enviada a microbiología', 'realizado'),
(15, 'Espirometría basal y post-broncodilatador', 'Medición de volúmenes y flujos pulmonares', '2026-05-08', 'FEV1 65% post-broncodilatador, respuesta positiva a broncodilatador', 'EPOC moderado con componente reversible', 'realizado'),
(21, 'Troponina de urgencia', 'Extracción seriada de troponina cada 3 horas', '2026-07-02', 'Troponina I: 0.08 ng/mL a las 3 horas', 'Monitoreo cardíaco continuo instaurado', 'realizado'),
(24, 'Radiografía de tórax PA', 'Radiografía de tórax posteroanterior', '2026-08-01', 'Infiltrado en lóbulo inferior derecho, compatible con neumonía', 'Sin derrame pleural, sin cardiomegalia', 'realizado'),
(25, 'Arthroscopia diagnóstica de rodilla', 'Procedimiento artroscópico diagnóstico de rodilla derecha', '2026-08-25', 'Desgaste cartilaginoso en platillo tibial medial grado II', 'Se planifica fisioterapia intensiva', 'realizado'),
(27, 'Medición de presión arterial', 'Control de presión en paciente con ERC', '2026-09-05', '145/92 mmHg, presión elevada en contexto de ERC', 'Ajuste antihipertensivo', 'realizado'),
(28, 'Toma de glucosa capilar', 'Medición de glucosa capilar pre y postprandial', '2026-10-01', 'Preprandial: 125 mg/dL, Postprandial: 155 mg/dL', 'Control aceptable', 'realizado'),
(16, 'Biopsia de piel', 'Biopsia punch de lesión cutánea en antebrazo derecho', '2026-05-14', 'Dermatitis espongiótica, compatible con dermatitis de contacto alérgica', 'Sin malignidad, confirma diagnóstico clínico', 'realizado')
ON CONFLICT DO NOTHING;
