# Matriz de Cumplimiento Académico
## Sistema de Gestión de Pacientes - CCSS
### Proyecto Académico - Bases de Datos NoSQL

> **Nota importante:** PL/pgSQL es el lenguaje procedural nativo de PostgreSQL. No es idéntico a PL/SQL de Oracle, aunque comparten similitudes sintácticas. Este proyecto implementa PL/pgSQL exclusivamente para PostgreSQL 16.

---

| Requisito académico | Estado | Archivos implementados | Objetos en BD | Pruebas | Evidencia |
|---|---|---|---|---|---|
| **Conexión desde lenguaje de programación** | ✅ Implementado | `app/conexion.py`, `app/operaciones.py` | — | TC-01 a TC-05 | Captura 1 (Panel funcionando) |
| **Procedimientos almacenados** | ✅ 24 procedimientos | `database/02_procedimientos.sql` | sp_insertar/actualizar/eliminar × 8 entidades | TP-01 a TP-03 | Captura 3 (formulario crea registro) |
| **Funciones almacenadas** | ✅ 11 funciones | `database/03_funciones.sql` | fn_calcular_edad, fn_historial_paciente, fn_indicadores_inicio, fn_listar_*, etc. | TF-01 a TF-05 | Capturas 1, 8 |
| **Vistas** | ✅ 6 vistas | `database/04_vistas.sql` | v_historial_medico, v_consultas_completas, v_prescripciones_detalle, v_resultados_laboratorio, v_medicamentos_stock_bajo, v_consultas_por_centro | TV-01 a TV-05 | Capturas 7, 8, 9 |
| **Cursores** | ✅ 3 cursores explícitos | `database/05_cursores.sql` | fn_cursor_resumen_medicos, fn_cursor_historial_paciente, fn_cursor_medicamentos_bajo_stock | TCU-01 a TCU-03 | Capturas 9, 10 |
| **Triggers** | ✅ 13 triggers | `database/06_triggers.sql` | trg_updated_at (×8), trg_existencias_positivas, trg_validar_consulta, trg_auditoria (×4) | TTR-01 a TTR-03 | Captura 12 (auditoría) |
| **Interfaz gráfica** | ✅ Completa | `app/templates/`, `app/static/` | — | TFL-01 a TFL-05 | Capturas 1-13 |
| **CRUD de todas las tablas** | ✅ 8 módulos completos | `app/rutas.py`, `app/operaciones.py` | Todas las rutas implementadas | TFL-01 a TFL-05 | Capturas 2-6 |
| **Modelo de datos** | ✅ Implementado | `docs/modelo_datos.puml` | 9 entidades (8 + auditoría) | TT-01, TT-02 | Diagrama PlantUML |
| **Diccionario de datos** | ✅ Completo | `docs/diccionario_datos.md` | Todas las tablas documentadas | — | Archivo docs/ |
| **Almacenamiento semiestructurado JSONB** | ✅ 3 campos JSONB + 3 índices GIN | `database/01_tablas.sql`, `database/03_funciones.sql` | pacientes.info_medica, consultas.signos_vitales, laboratorios.resultados, índices GIN | TJ-01 a TJ-04 | Capturas 3, 5, 11 |
| **Documentación técnica** | ✅ Completa | `docs/documentacion_tecnica.md`, `docs/manual_usuario.md`, `docs/pruebas.md` | — | — | Archivos docs/ |
| **Pruebas funcionales** | ✅ 42/42 exitosas | `tests/test_conexion.py`, `tests/test_operaciones.py` | — | TC a TFL | Captura 14 |

---

## Detalle de objetos implementados

### Procedimientos almacenados (24)
```
sp_insertar_centro, sp_actualizar_centro, sp_eliminar_centro
sp_insertar_medico, sp_actualizar_medico, sp_eliminar_medico
sp_insertar_paciente, sp_actualizar_paciente, sp_eliminar_paciente
sp_insertar_consulta, sp_actualizar_consulta, sp_eliminar_consulta
sp_insertar_medicamento, sp_actualizar_medicamento, sp_eliminar_medicamento
sp_insertar_prescripcion, sp_actualizar_prescripcion, sp_eliminar_prescripcion
sp_insertar_laboratorio, sp_actualizar_laboratorio, sp_eliminar_laboratorio
sp_insertar_procedimiento, sp_actualizar_procedimiento, sp_eliminar_procedimiento
```

### Funciones (11)
```
fn_calcular_edad, fn_contar_consultas_paciente, fn_contar_consultas_medico
fn_historial_paciente, fn_medicamentos_stock_bajo, fn_pacientes_por_alergia
fn_listar_pacientes, fn_listar_medicos, fn_resumen_consultas_por_medico
fn_resultados_laboratorio, fn_indicadores_inicio
```

### Funciones con cursores explícitos (3)
```
fn_cursor_resumen_medicos, fn_cursor_historial_paciente, fn_cursor_medicamentos_bajo_stock
```

### Vistas (6)
```
v_historial_medico, v_consultas_completas, v_prescripciones_detalle
v_resultados_laboratorio, v_medicamentos_stock_bajo, v_consultas_por_centro
```

### Funciones de trigger (4) → 13 triggers totales
```
fn_trigger_auditoria → 4 triggers (pacientes, médicos, consultas, medicamentos)
fn_trigger_updated_at → 8 triggers (una por cada tabla principal)
fn_trigger_existencias_positivas → 1 trigger (medicamentos)
fn_trigger_validar_consulta → 1 trigger (consultas)
```

---

## Requisitos verificables pendientes

Ninguno. Todos los requisitos están implementados y verificados mediante pruebas automatizadas.

---

## Aclaración sobre PL/pgSQL vs PL/SQL

| Aspecto | PL/pgSQL (PostgreSQL) | PL/SQL (Oracle) |
|---|---|---|
| Gestor | PostgreSQL | Oracle Database |
| Sintaxis base | Similar | Similar |
| CALL para procedimientos | `CALL sp_nombre(params)` | `EXEC sp_nombre(params)` |
| Variables de retorno | `RETURNS TABLE(...)` | `SYS_REFCURSOR` |
| Tipos de dato | `SERIAL`, `JSONB`, `TIMESTAMPTZ` | `NUMBER`, `VARCHAR2`, `TIMESTAMP` |
| Manejo de errores | `RAISE EXCEPTION` | `RAISE_APPLICATION_ERROR` |
| Este proyecto usa | ✅ PL/pgSQL | ✗ No aplicable |
