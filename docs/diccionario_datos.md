# Diccionario de Datos
## Sistema de Gestión de Pacientes - CCSS
### Proyecto Académico - Bases de Datos NoSQL

---

## Tabla: `auditoria`

| Campo | Tipo | Longitud | PK | FK | Restricciones | Descripción |
|---|---|---|---|---|---|---|
| id_auditoria | SERIAL | — | ✓ | — | NOT NULL | Identificador único del registro de auditoría |
| tabla_afectada | VARCHAR | 60 | — | — | NOT NULL | Nombre de la tabla que fue modificada |
| operacion | VARCHAR | 10 | — | — | NOT NULL, CHECK (INSERT/UPDATE/DELETE) | Tipo de operación realizada |
| fecha_hora | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha y hora exacta del cambio |
| usuario_bd | VARCHAR | 60 | — | — | NOT NULL, DEFAULT current_user | Usuario de PostgreSQL que realizó el cambio |
| datos_anteriores | JSONB | — | — | — | NULL | Estado del registro antes del cambio (NULL en INSERT) |
| datos_nuevos | JSONB | — | — | — | NULL | Estado del registro después del cambio (NULL en DELETE) |

---

## Tabla: `centros_salud`

| Campo | Tipo | Longitud | PK | FK | Restricciones | Descripción |
|---|---|---|---|---|---|---|
| id_centro | SERIAL | — | ✓ | — | NOT NULL | Identificador único del centro |
| nombre | VARCHAR | 120 | — | — | NOT NULL | Nombre del centro de salud |
| tipo_centro | VARCHAR | 50 | — | — | NOT NULL, CHECK | Tipo: Hospital, EBAIS, Clínica, Centro Especializado |
| provincia | VARCHAR | 40 | — | — | NOT NULL | Provincia de Costa Rica |
| canton | VARCHAR | 60 | — | — | NOT NULL | Cantón de ubicación |
| direccion | TEXT | — | — | — | NULL | Dirección física detallada |
| telefono | VARCHAR | 20 | — | — | NULL | Número de teléfono |
| estado | VARCHAR | 10 | — | — | NOT NULL, DEFAULT 'activo', CHECK (activo/inactivo) | Estado del registro |
| created_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de creación |
| updated_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de última modificación (actualizada por trigger) |

---

## Tabla: `medicos`

| Campo | Tipo | Longitud | PK | FK | Restricciones | Descripción |
|---|---|---|---|---|---|---|
| id_medico | SERIAL | — | ✓ | — | NOT NULL | Identificador único del médico |
| codigo_prof | VARCHAR | 20 | — | — | NOT NULL, UNIQUE | Código del Colegio de Médicos (ficticio) |
| nombre | VARCHAR | 60 | — | — | NOT NULL | Nombre del médico |
| apellidos | VARCHAR | 80 | — | — | NOT NULL | Apellidos del médico |
| especialidad | VARCHAR | 80 | — | — | NOT NULL | Especialidad médica |
| telefono | VARCHAR | 20 | — | — | NULL | Teléfono de contacto |
| correo | VARCHAR | 100 | — | — | NULL | Correo electrónico |
| id_centro | INT | — | — | ✓ centros_salud | NULL, ON DELETE RESTRICT | Centro de salud asignado |
| estado | VARCHAR | 10 | — | — | NOT NULL, DEFAULT 'activo', CHECK | Estado del registro |
| created_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de creación |
| updated_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de modificación |

---

## Tabla: `pacientes`

| Campo | Tipo | Longitud | PK | FK | Restricciones | Descripción |
|---|---|---|---|---|---|---|
| id_paciente | SERIAL | — | ✓ | — | NOT NULL | Identificador único del paciente |
| cedula | VARCHAR | 20 | — | — | NOT NULL, UNIQUE | Número de cédula (ficticio) |
| nombre | VARCHAR | 60 | — | — | NOT NULL | Nombre del paciente |
| apellidos | VARCHAR | 80 | — | — | NOT NULL | Apellidos del paciente |
| fecha_nac | DATE | — | — | — | NOT NULL | Fecha de nacimiento |
| sexo | CHAR | 1 | — | — | NOT NULL, CHECK (M/F/O) | Sexo del paciente |
| telefono | VARCHAR | 20 | — | — | NULL | Teléfono de contacto |
| correo | VARCHAR | 100 | — | — | NULL | Correo electrónico |
| direccion | TEXT | — | — | — | NULL | Dirección de residencia |
| tipo_sangre | VARCHAR | 5 | — | — | NULL, CHECK (A+/A-/B+/B-/AB+/AB-/O+/O-) | Tipo de sangre |
| estado | VARCHAR | 10 | — | — | NOT NULL, DEFAULT 'activo', CHECK | Estado del registro |
| **info_medica** | **JSONB** | — | — | — | NOT NULL, DEFAULT '{}' | **Documento JSON: alergias, antecedentes, observaciones** |
| created_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de creación |
| updated_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de modificación |

**Estructura del campo JSONB `info_medica`:**
```json
{
  "alergias": ["Penicilina", "Aspirina"],
  "antecedentes": ["Hipertensión", "Diabetes tipo 2"],
  "observaciones": "Texto libre adicional",
  "medicacion_actual": ["Metformina", "Losartán"]
}
```

---

## Tabla: `consultas`

| Campo | Tipo | Longitud | PK | FK | Restricciones | Descripción |
|---|---|---|---|---|---|---|
| id_consulta | SERIAL | — | ✓ | — | NOT NULL | Identificador único de la consulta |
| id_paciente | INT | — | — | ✓ pacientes | NOT NULL, ON DELETE RESTRICT | Paciente atendido |
| id_medico | INT | — | — | ✓ medicos | NOT NULL, ON DELETE RESTRICT | Médico que atiende |
| id_centro | INT | — | — | ✓ centros_salud | NOT NULL, ON DELETE RESTRICT | Centro donde se realiza |
| fecha_hora | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha y hora de la consulta |
| motivo | TEXT | — | — | — | NOT NULL | Motivo de consulta |
| diagnostico | TEXT | — | — | — | NULL | Diagnóstico emitido |
| observaciones | TEXT | — | — | — | NULL | Notas adicionales |
| estado | VARCHAR | 20 | — | — | NOT NULL, DEFAULT 'programada', CHECK | Estado: programada/en_curso/completada/cancelada |
| **signos_vitales** | **JSONB** | — | — | — | NOT NULL, DEFAULT '{}' | **Documento JSON con signos vitales** |
| created_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de creación |
| updated_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de modificación |

**Estructura del campo JSONB `signos_vitales`:**
```json
{
  "presion_arterial": "120/80",
  "frecuencia_cardiaca": 72,
  "temperatura": 36.5,
  "peso_kg": 70,
  "talla_cm": 170,
  "saturacion_o2": 98
}
```

---

## Tabla: `medicamentos`

| Campo | Tipo | Longitud | PK | FK | Restricciones | Descripción |
|---|---|---|---|---|---|---|
| id_medicamento | SERIAL | — | ✓ | — | NOT NULL | Identificador único |
| codigo | VARCHAR | 20 | — | — | NOT NULL, UNIQUE | Código interno del medicamento |
| nombre | VARCHAR | 100 | — | — | NOT NULL | Nombre del medicamento |
| descripcion | TEXT | — | — | — | NULL | Descripción farmacológica |
| presentacion | VARCHAR | 60 | — | — | NULL | Forma farmacéutica (tabletas, cápsulas, etc.) |
| concentracion | VARCHAR | 60 | — | — | NULL | Concentración del principio activo |
| existencias | INT | — | — | — | NOT NULL, DEFAULT 0, CHECK (>= 0) | Unidades en inventario |
| fecha_vencimiento | DATE | — | — | — | NULL | Fecha de vencimiento |
| estado | VARCHAR | 10 | — | — | NOT NULL, DEFAULT 'activo', CHECK | Estado del registro |
| created_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de creación |
| updated_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de modificación |

---

## Tabla: `prescripciones`

| Campo | Tipo | Longitud | PK | FK | Restricciones | Descripción |
|---|---|---|---|---|---|---|
| id_prescripcion | SERIAL | — | ✓ | — | NOT NULL | Identificador único |
| id_consulta | INT | — | — | ✓ consultas | NOT NULL, ON DELETE RESTRICT | Consulta asociada |
| id_medicamento | INT | — | — | ✓ medicamentos | NOT NULL, ON DELETE RESTRICT | Medicamento prescrito |
| dosis | VARCHAR | 60 | — | — | NOT NULL | Dosis indicada |
| frecuencia | VARCHAR | 60 | — | — | NOT NULL | Frecuencia de administración |
| duracion | VARCHAR | 60 | — | — | NULL | Duración del tratamiento |
| indicaciones | TEXT | — | — | — | NULL | Instrucciones adicionales |
| fecha_emision | DATE | — | — | — | NOT NULL, DEFAULT CURRENT_DATE | Fecha de emisión de la receta |
| estado | VARCHAR | 10 | — | — | NOT NULL, DEFAULT 'activa', CHECK (activa/completada/cancelada) | Estado |
| created_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de creación |
| updated_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de modificación |

---

## Tabla: `laboratorios`

| Campo | Tipo | Longitud | PK | FK | Restricciones | Descripción |
|---|---|---|---|---|---|---|
| id_laboratorio | SERIAL | — | ✓ | — | NOT NULL | Identificador único |
| id_consulta | INT | — | — | ✓ consultas | NOT NULL, ON DELETE RESTRICT | Consulta que originó el examen |
| tipo_examen | VARCHAR | 100 | — | — | NOT NULL | Nombre del tipo de examen |
| fecha_solicitud | DATE | — | — | — | NOT NULL, DEFAULT CURRENT_DATE | Fecha de solicitud |
| fecha_resultado | DATE | — | — | — | NULL | Fecha de entrega de resultados |
| **resultados** | **JSONB** | — | — | — | NOT NULL, DEFAULT '{}' | **Resultados en formato JSON** |
| observaciones | TEXT | — | — | — | NULL | Observaciones adicionales |
| estado | VARCHAR | 20 | — | — | NOT NULL, DEFAULT 'solicitado', CHECK | Estado del examen |
| created_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de creación |
| updated_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de modificación |

**Estructura del campo JSONB `resultados`:**
```json
{
  "glucosa_ayunas": {"valor": 95, "unidad": "mg/dL", "referencia": "70-100 mg/dL"},
  "hemoglobina": {"valor": 14.5, "unidad": "g/dL", "referencia": "13.5-17.5"}
}
```

---

## Tabla: `procedimientos`

| Campo | Tipo | Longitud | PK | FK | Restricciones | Descripción |
|---|---|---|---|---|---|---|
| id_procedimiento | SERIAL | — | ✓ | — | NOT NULL | Identificador único |
| id_consulta | INT | — | — | ✓ consultas | NOT NULL, ON DELETE RESTRICT | Consulta asociada |
| nombre_proc | VARCHAR | 120 | — | — | NOT NULL | Nombre del procedimiento |
| descripcion | TEXT | — | — | — | NULL | Descripción detallada |
| fecha_realizacion | DATE | — | — | — | NOT NULL, DEFAULT CURRENT_DATE | Fecha de realización |
| resultado | TEXT | — | — | — | NULL | Resultado del procedimiento |
| observaciones | TEXT | — | — | — | NULL | Observaciones adicionales |
| estado | VARCHAR | 20 | — | — | NOT NULL, DEFAULT 'programado', CHECK (programado/realizado/cancelado) | Estado |
| created_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de creación |
| updated_at | TIMESTAMPTZ | — | — | — | NOT NULL, DEFAULT NOW() | Fecha de modificación |

---

## Índices implementados

| Nombre | Tabla | Columna | Tipo | Propósito |
|---|---|---|---|---|
| idx_medicos_centro | medicos | id_centro | B-tree | Búsquedas de médicos por centro |
| idx_consultas_paciente | consultas | id_paciente | B-tree | Historial de consultas por paciente |
| idx_consultas_medico | consultas | id_medico | B-tree | Consultas por médico |
| idx_consultas_centro | consultas | id_centro | B-tree | Consultas por centro |
| idx_prescripciones_consulta | prescripciones | id_consulta | B-tree | Prescripciones por consulta |
| idx_prescripciones_medicamento | prescripciones | id_medicamento | B-tree | Uso de medicamentos |
| idx_laboratorios_consulta | laboratorios | id_consulta | B-tree | Laboratorios por consulta |
| idx_procedimientos_consulta | procedimientos | id_consulta | B-tree | Procedimientos por consulta |
| idx_pacientes_cedula | pacientes | cedula | B-tree | Búsqueda rápida por cédula |
| **idx_gin_info_medica** | **pacientes** | **info_medica** | **GIN** | **Búsquedas JSONB en info médica** |
| **idx_gin_signos_vitales** | **consultas** | **signos_vitales** | **GIN** | **Búsquedas JSONB en signos vitales** |
| **idx_gin_resultados_lab** | **laboratorios** | **resultados** | **GIN** | **Búsquedas JSONB en resultados** |
