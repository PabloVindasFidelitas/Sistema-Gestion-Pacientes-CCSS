# Manual de Usuario
## Sistema de Gestión de Pacientes - CCSS
### Proyecto Académico

---

## Requisitos previos

- PostgreSQL 16 en ejecución
- Archivo `.env` configurado con la contraseña
- Base de datos instalada (`instalar_bd.py` ejecutado)

---

## Iniciar la aplicación

1. Abrir una terminal en la carpeta del proyecto
2. Ejecutar:
```
.venv\Scripts\python.exe run.py
```
3. Abrir el navegador en: **http://127.0.0.1:5000**
4. Para detener: presionar `Ctrl+C` en la terminal

---

## Pantalla de inicio (Panel de Control)

La pantalla principal muestra:
- **5 tarjetas** con totales: pacientes activos, médicos activos, centros, consultas y medicamentos
- **Tabla de consultas recientes** con las últimas 5 atenciones

Los datos provienen directamente de PostgreSQL mediante la función `fn_indicadores_inicio()`.

---

## Gestión de Centros de Salud

### Consultar centros
1. Hacer clic en **Centros de Salud** en el menú lateral
2. Se muestra la lista completa con tipo, provincia y estado

### Registrar un nuevo centro
1. Hacer clic en **+ Nuevo Centro**
2. Completar el formulario:
   - **Nombre del Centro** (requerido)
   - **Tipo de Centro**: Hospital, EBAIS, Clínica o Centro Especializado
   - **Provincia** (seleccionar de lista)
   - **Cantón** (requerido)
   - Dirección y teléfono (opcionales)
3. Hacer clic en **Registrar**

### Editar un centro
1. En la lista, hacer clic en **Editar** al lado del centro
2. Modificar los campos necesarios
3. Hacer clic en **Actualizar**

### Eliminar un centro
1. Hacer clic en **Eliminar** (aparecerá una confirmación)
2. Si el centro tiene médicos o consultas, el sistema mostrará un mensaje de error

---

## Gestión de Médicos

### Registrar un médico
1. Ir a **Médicos** → **+ Nuevo Médico**
2. Completar:
   - **Código Profesional** (único, formato MED-XXX)
   - **Nombre y Apellidos** (requeridos)
   - **Especialidad** (requerida)
   - **Centro de Salud**: seleccionar de la lista desplegable
   - Teléfono y correo (opcionales)
3. Hacer clic en **Registrar**

---

## Gestión de Pacientes

### Registrar un paciente
1. Ir a **Pacientes** → **+ Nuevo Paciente**
2. Completar datos personales:
   - **Cédula** (única, formato X-XXXX-XXXX)
   - **Nombre y Apellidos** (requeridos)
   - **Fecha de Nacimiento** (requerida)
   - **Sexo**: Masculino, Femenino u Otro
   - **Tipo de Sangre** (opcional)
3. En la sección **Información Médica (JSONB)**:
   - **Alergias**: ingresar separadas por coma (ej: `Penicilina, Aspirina`)
   - **Antecedentes**: ingresar separados por coma (ej: `Hipertensión, Diabetes`)
   - **Observaciones**: texto libre
4. Hacer clic en **Registrar**

**Nota:** Las alergias y antecedentes se almacenan en PostgreSQL como documento JSON (JSONB). Esto permite búsquedas avanzadas desde el módulo de Reportes.

---

## Gestión de Consultas Médicas

### Crear una consulta
1. Ir a **Consultas** → **+ Nueva Consulta**
2. Seleccionar:
   - **Paciente** de la lista desplegable (muestra cédula)
   - **Médico** (muestra nombre y especialidad)
   - **Centro de Salud**
3. Indicar **Fecha y Hora** de la consulta
4. Escribir el **Motivo de Consulta** (requerido)
5. Completar **Diagnóstico** y **Observaciones** si están disponibles
6. En la sección de **Signos Vitales (JSONB)**, ingresar en formato JSON:
```json
{"presion_arterial": "120/80", "temperatura": 36.5, "frecuencia_cardiaca": 72}
```
7. Hacer clic en **Registrar**

---

## Registrar Exámenes de Laboratorio

1. Ir a **Laboratorios** → **+ Nuevo Examen**
2. Seleccionar la **Consulta Médica** asociada
3. Indicar el **Tipo de Examen**
4. Ingresar **Resultados en formato JSON**:
```json
{"glucosa": {"valor": 95, "unidad": "mg/dL", "referencia": "70-100"}}
```
5. Hacer clic en **Registrar**

---

## Crear Prescripciones

1. Ir a **Prescripciones** → **+ Nueva Prescripción**
2. Seleccionar la **Consulta Médica** de la lista
3. Seleccionar el **Medicamento** de la lista
4. Completar **Dosis**, **Frecuencia** y **Duración**
5. Agregar **Indicaciones** si es necesario
6. Hacer clic en **Registrar**

---

## Registrar Procedimientos

1. Ir a **Procedimientos** → **+ Nuevo Procedimiento**
2. Seleccionar la **Consulta Médica** asociada
3. Escribir el **Nombre del Procedimiento**
4. Indicar descripción, resultado y observaciones
5. Hacer clic en **Registrar**

---

## Administrar Medicamentos

1. Ir a **Medicamentos** → **+ Nuevo Medicamento**
2. Completar **Código** (único), **Nombre**, presentación y concentración
3. Indicar **Existencias** (número entero ≥ 0)
4. Ingresar **Fecha de Vencimiento**
5. Hacer clic en **Registrar**

**Nota:** Las filas con existencias bajas (< 10) se marcan en amarillo en la tabla.

---

## Consultar Reportes

Ir a **Reportes** en el menú lateral. Los reportes disponibles son:

| Reporte | Descripción | Fuente en BD |
|---|---|---|
| Historial Médico | Seleccionar un paciente para ver su historial | Función `fn_historial_paciente()` |
| Consultas por Médico | Resumen de atenciones por médico | Cursor `fn_cursor_resumen_medicos()` |
| Consultas por Centro | Totales por centro de salud | Vista `v_consultas_por_centro` |
| Stock Bajo | Medicamentos con pocas existencias | Cursor `fn_cursor_medicamentos_bajo_stock()` |
| Resultados de Laboratorio | Exámenes con JSONB expandido | Vista `v_resultados_laboratorio` |
| Prescripciones | Recetas emitidas | Vista `v_prescripciones_detalle` |
| Pacientes con Alergias | Buscar por nombre de alergia | Función `fn_pacientes_por_alergia()` + operador JSONB `@>` |
| Auditoría | Cambios registrados automáticamente por triggers | Tabla `auditoria` |

---

## Búsqueda de registros

En cada módulo hay un campo de búsqueda en la parte superior. Escriba el término y presione **Buscar**. Para limpiar la búsqueda, haga clic en **Limpiar**.

---

## Mensajes del sistema

| Icono | Tipo | Significado |
|---|---|---|
| Verde | Éxito | La operación se realizó correctamente |
| Rojo | Error | Ocurrió un problema (el mensaje explica el motivo) |
| Amarillo | Advertencia | Acción realizada con observaciones |

Los mensajes verdes desaparecen automáticamente después de 5 segundos.
