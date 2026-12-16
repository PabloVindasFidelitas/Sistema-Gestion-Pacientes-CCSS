# Documentación de Pruebas
## Sistema de Gestión de Pacientes - CCSS
### Proyecto Académico

Todas las pruebas se ejecutaron con:
```
.venv\Scripts\python.exe -m unittest discover -s tests -v
```
**Resultado final: 42 pruebas ejecutadas, 42 exitosas, 0 fallidas.**

---

## Resultados por categoría

| ID | Clase | Funcionalidad evaluada | Resultado esperado | Resultado obtenido | Estado |
|---|---|---|---|---|---|
| TC-01 | TestConexion | Importar módulo conexion.py | Módulo importable | Módulo importado correctamente | ✓ EXITOSO |
| TC-02 | TestConexion | Conexión exitosa a PostgreSQL | Conexión establecida | Conexión establecida | ✓ EXITOSO |
| TC-03 | TestConexion | Consulta básica `SELECT 1` | Retorna valor 1 | Retornó valor 1 | ✓ EXITOSO |
| TC-04 | TestConexion | Usuario y base de datos correctos | ccss_user / ccss_db | Verificado correctamente | ✓ EXITOSO |
| TC-05 | TestConexion | Variables de entorno definidas | 5 variables presentes | Todas presentes | ✓ EXITOSO |
| TD-01 | TestDatosPrueba | Centros de salud cargados (≥5) | ≥ 5 registros | 5 registros | ✓ EXITOSO |
| TD-02 | TestDatosPrueba | Médicos cargados (≥10) | ≥ 10 registros | 10 registros | ✓ EXITOSO |
| TD-03 | TestDatosPrueba | Pacientes cargados (≥20) | ≥ 20 registros | 20 registros | ✓ EXITOSO |
| TD-04 | TestDatosPrueba | Consultas cargadas (≥30) | ≥ 30 registros | 30 registros | ✓ EXITOSO |
| TD-05 | TestDatosPrueba | Medicamentos cargados (≥20) | ≥ 20 registros | 20 registros | ✓ EXITOSO |
| TP-01 | TestProcedimientos | sp_insertar_paciente + rollback | Paciente creado y eliminado | Procedimiento ejecutado, rollback aplicado | ✓ EXITOSO |
| TP-02 | TestProcedimientos | sp_insertar_centro + rollback | Centro creado y eliminado | Procedimiento ejecutado, rollback aplicado | ✓ EXITOSO |
| TP-03 | TestProcedimientos | sp_insertar_medicamento + rollback | Medicamento creado y eliminado | Procedimiento ejecutado, rollback aplicado | ✓ EXITOSO |
| TF-01 | TestFunciones | fn_calcular_edad() | Entero positivo | 34 (para fecha 1990-01-01) | ✓ EXITOSO |
| TF-02 | TestFunciones | fn_indicadores_inicio() | Fila con 5 conteos | Retornó fila con totales | ✓ EXITOSO |
| TF-03 | TestFunciones | fn_historial_paciente(1) | ≥ 0 registros | Registros del paciente 1 | ✓ EXITOSO |
| TF-04 | TestFunciones | fn_medicamentos_stock_bajo(10) | ≥ 0 registros | Medicamentos con < 10 existencias | ✓ EXITOSO |
| TF-05 | TestFunciones | fn_pacientes_por_alergia('Penicilina') | ≥ 1 registro | Pacientes con alergia encontrados | ✓ EXITOSO |
| TV-01 | TestVistas | v_historial_medico | ≥ 0 registros | Vista ejecutada correctamente | ✓ EXITOSO |
| TV-02 | TestVistas | v_consultas_completas | Fila con datos | Retornó datos completos | ✓ EXITOSO |
| TV-03 | TestVistas | v_prescripciones_detalle | ≥ 0 registros | Vista ejecutada correctamente | ✓ EXITOSO |
| TV-04 | TestVistas | v_medicamentos_stock_bajo | ≥ 0 registros | Vista ejecutada correctamente | ✓ EXITOSO |
| TV-05 | TestVistas | v_consultas_por_centro | ≥ 0 registros | Vista ejecutada correctamente | ✓ EXITOSO |
| TCU-01 | TestCursores | fn_cursor_resumen_medicos() | ≥ 1 fila | Cursor recorrió médicos correctamente | ✓ EXITOSO |
| TCU-02 | TestCursores | fn_cursor_historial_paciente(1) | ≥ 0 filas | Cursor ejecutado con contador | ✓ EXITOSO |
| TCU-03 | TestCursores | fn_cursor_medicamentos_bajo_stock(10) | ≥ 0 filas | Cursor ejecutado con niveles de alerta | ✓ EXITOSO |
| TTR-01 | TestTriggers | Trigger auditoría genera registro | +1 registro en auditoria | Registro generado automáticamente | ✓ EXITOSO |
| TTR-02 | TestTriggers | Trigger existencias negativas | Excepción al intentar -1 | Excepción lanzada por el trigger | ✓ EXITOSO |
| TTR-03 | TestTriggers | Trigger updated_at | Fecha actualizada | Timestamp actualizado en UPDATE | ✓ EXITOSO |
| TJ-01 | TestJSONB | Operador @> (containment) | ≥ 1 paciente con Penicilina | Pacientes encontrados | ✓ EXITOSO |
| TJ-02 | TestJSONB | Operadores -> y ->> | Campos extraídos | Valores JSON extraídos correctamente | ✓ EXITOSO |
| TJ-03 | TestJSONB | jsonb_set() actualiza campo | Campo actualizado | Campo 'test_campo' actualizado con rollback | ✓ EXITOSO |
| TJ-04 | TestJSONB | Índice GIN existe | COUNT = 1 | Índice idx_gin_info_medica encontrado | ✓ EXITOSO |
| TI-01 | TestIntegridadReferencial | No eliminar paciente con consultas | Excepción | Excepción lanzada por sp_eliminar_paciente | ✓ EXITOSO |
| TI-02 | TestIntegridadReferencial | No eliminar centro con médicos | Excepción | Excepción lanzada por sp_eliminar_centro | ✓ EXITOSO |
| TFL-01 | TestFlask | Ruta inicio GET / | HTTP 200 | HTTP 200 | ✓ EXITOSO |
| TFL-02 | TestFlask | Ruta /pacientes GET | HTTP 200 | HTTP 200 | ✓ EXITOSO |
| TFL-03 | TestFlask | Ruta /medicos GET | HTTP 200 | HTTP 200 | ✓ EXITOSO |
| TFL-04 | TestFlask | Ruta inexistente → 404 | HTTP 404 | HTTP 404 | ✓ EXITOSO |
| TFL-05 | TestFlask | POST sin token CSRF → 403 | HTTP 403 | HTTP 403 | ✓ EXITOSO |
| TT-01 | TestTablas | Las 8 tablas principales existen | 8 tablas | 8 tablas verificadas | ✓ EXITOSO |
| TT-02 | TestTablas | Tabla auditoria existe | COUNT = 1 | Tabla encontrada | ✓ EXITOSO |

---

## Errores encontrados y corregidos

| Error | Descripción | Causa | Corrección aplicada |
|---|---|---|---|
| ERR-01 | `AmbiguousColumn: id_medico` en cursor | El nombre de columna de la tabla coincidía con la variable de retorno PL/pgSQL | Se usaron alias de tabla (`m.id_medico`, `m.nombre`, etc.) en el cursor |
| ERR-02 | `AmbiguousColumn: id_medicamento` en cursor | Mismo problema en fn_cursor_medicamentos_bajo_stock | Se usó alias `med.` en la consulta del cursor |
| ERR-03 | `TypeError: NoneType is not iterable` en base.html | `request.endpoint` es `None` al capturar error 404 | Se agregó condición `request.endpoint and '...' in request.endpoint` |

---

## Evidencias para el documento universitario

Las siguientes capturas de pantalla deben tomarse manualmente:

| # | Pantalla | URL | Qué demuestra |
|---|---|---|---|
| 1 | Panel de control | http://127.0.0.1:5000 | Indicadores en tiempo real desde PostgreSQL |
| 2 | Lista de pacientes | http://127.0.0.1:5000/pacientes | Módulo CRUD con búsqueda |
| 3 | Formulario nuevo paciente | http://127.0.0.1:5000/pacientes/nuevo | Campos JSONB para alergias/antecedentes |
| 4 | Lista de consultas | http://127.0.0.1:5000/consultas | Tabla con múltiples relaciones |
| 5 | Formulario nueva consulta | http://127.0.0.1:5000/consultas/nueva | Campo JSONB signos vitales |
| 6 | Lista de laboratorios | http://127.0.0.1:5000/laboratorios | Módulo con resultados JSONB |
| 7 | Módulo de reportes | http://127.0.0.1:5000/reportes | Tarjetas de reportes con fuentes BD |
| 8 | Reporte historial | http://127.0.0.1:5000/reportes/historial?id_paciente=1 | Función fn_historial_paciente() |
| 9 | Reporte médicos | http://127.0.0.1:5000/reportes/medicos | Cursor fn_cursor_resumen_medicos() |
| 10 | Reporte stock bajo | http://127.0.0.1:5000/reportes/stock | Cursor con niveles de alerta |
| 11 | Reporte alergias | http://127.0.0.1:5000/reportes/alergias?alergia=Penicilina | Búsqueda JSONB con operador @> |
| 12 | Reporte auditoría | http://127.0.0.1:5000/reportes/auditoria | Registros generados por triggers |
| 13 | Mensaje de error al eliminar | Intentar eliminar paciente con consultas | Protección de integridad referencial |
| 14 | Resultado de pruebas | Terminal con 42 OK | Cobertura de pruebas unitarias |
