# Documentación Técnica
## Sistema de Gestión de Pacientes - CCSS
### Proyecto Académico - Curso Bases de Datos NoSQL

---

## 1. Descripción general del sistema

El Sistema de Gestión de Pacientes es una aplicación web académica inspirada en las operaciones de la Caja Costarricense de Seguro Social (CCSS). Permite administrar pacientes, médicos, centros de salud, consultas médicas, laboratorios, prescripciones, procedimientos médicos y medicamentos.

**Importante:** Este proyecto utiliza exclusivamente información ficticia con fines educativos. No está vinculado ni representa a la CCSS de forma oficial.

---

## 2. Arquitectura

La arquitectura es monolítica, diseñada para ser comprendida y mantenida por un estudiante universitario:

```
Navegador Web
     ↓ HTTP
Flask (Python) - app/rutas.py
     ↓ Llama funciones de operaciones.py
app/operaciones.py - Capa de acceso a datos
     ↓ Psycopg 3
PostgreSQL 16 (127.0.0.1:5432)
```

**Componentes principales:**
- `run.py` — Punto de entrada de la aplicación
- `app/__init__.py` — Fábrica de la aplicación Flask
- `app/conexion.py` — Gestión de conexiones a PostgreSQL
- `app/operaciones.py` — Operaciones CRUD y consultas
- `app/rutas.py` — Controladores HTTP y protección CSRF
- `app/templates/` — Plantillas HTML con Jinja2
- `app/static/` — CSS y JavaScript

---

## 3. Tecnologías utilizadas

| Tecnología | Versión | Uso |
|---|---|---|
| Python | 3.12 | Lenguaje principal |
| Flask | 3.1 | Framework web |
| PostgreSQL | 16 | Base de datos relacional/híbrida |
| PL/pgSQL | — | Procedimientos, funciones, triggers |
| Psycopg | 3.3 | Driver PostgreSQL para Python |
| Jinja2 | 3.1 | Motor de plantillas HTML |
| python-dotenv | 1.2 | Variables de entorno |
| HTML5/CSS3 | — | Interfaz gráfica |
| JavaScript nativo | — | Comportamiento del cliente |

---

## 4. Configuración del entorno

### Archivo `.env`
```
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=ccss_db
DB_USER=ccss_user
DB_PASSWORD=tu_contraseña
SECRET_KEY=clave_secreta_flask
```

### Variables disponibles en `conexion.py`:
- `DB_HOST` — Dirección del servidor PostgreSQL
- `DB_PORT` — Puerto de conexión
- `DB_NAME` — Nombre de la base de datos
- `DB_USER` — Usuario de PostgreSQL
- `DB_PASSWORD` — Contraseña (solo en `.env`, nunca en código)
- `SECRET_KEY` — Clave para sesiones Flask y protección CSRF

---

## 5. Conexión con PostgreSQL

El módulo [`conexion.py`](../app/conexion.py) implementa:

```python
def obtener_conexion():
    return psycopg.connect(
        host=DB_HOST, port=DB_PORT, dbname=DB_NAME,
        user=DB_USER, password=DB_PASSWORD,
        row_factory=dict_row  # filas como diccionarios
    )
```

Características:
- Cada operación abre y cierra su propia conexión
- Se usa `dict_row` para acceder a columnas por nombre
- Las transacciones se confirman con `commit()` o revierten con `rollback()`
- Las consultas parametrizadas evitan inyección SQL

---

## 6. Diseño de la base de datos

### Tablas principales (8)
1. `centros_salud` — Hospitales, EBAIS y clínicas
2. `medicos` — Personal médico del sistema
3. `pacientes` — Expedientes de pacientes (con JSONB)
4. `consultas` — Atenciones médicas (con JSONB)
5. `medicamentos` — Inventario farmacológico
6. `prescripciones` — Recetas emitidas en consultas
7. `laboratorios` — Exámenes solicitados (con JSONB)
8. `procedimientos` — Procedimientos realizados en consultas

### Tabla auxiliar
- `auditoria` — Registro automático de cambios (generada por triggers)

---

## 7. Modelo híbrido relacional y documental

PostgreSQL es un gestor **relacional** que también soporta documentos JSON mediante el tipo de dato **JSONB**. Este proyecto no es NoSQL puro: es un **modelo híbrido**.

### Comparación de enfoques

| Característica | Base de Datos Relacional | Base de Datos Documental | Modelo Híbrido (este proyecto) |
|---|---|---|---|
| Estructura | Tablas con esquema fijo | Documentos JSON sin esquema fijo | Tablas con campos JSONB embebidos |
| Consultas | SQL estándar | Consultas de documentos | SQL + operadores JSONB |
| Integridad referencial | Llaves foráneas | Generalmente ausente | Llaves foráneas + documentos flexibles |
| Indexación | B-tree, Hash | Índices de documentos | B-tree + GIN (para JSONB) |
| Ejemplo de BD | PostgreSQL, MySQL | MongoDB, CouchDB | PostgreSQL con JSONB |

### Campos JSONB implementados
- `pacientes.info_medica` — Alergias, antecedentes, observaciones
- `consultas.signos_vitales` — Presión arterial, temperatura, etc.
- `laboratorios.resultados` — Resultados con valores y referencias
- `auditoria.datos_anteriores` / `datos_nuevos` — Estado completo del registro

### Operadores JSONB utilizados
- `->` — Extrae un valor como JSONB
- `->>` — Extrae un valor como texto
- `@>` — Contención (el documento contiene el fragmento)
- `jsonb_set()` — Actualiza un campo dentro del documento

### Índices GIN
Los índices GIN (Generalized Inverted Index) permiten búsquedas eficientes dentro de documentos JSONB:
```sql
CREATE INDEX idx_gin_info_medica ON pacientes USING GIN (info_medica);
```

---

## 8. Procedimientos almacenados (24)

Los procedimientos se invocan desde Python con `CALL sp_nombre(params)`.

### Nomenclatura
`sp_[accion]_[entidad]`

### Lista de procedimientos implementados

| Procedimiento | Entidad | Acción |
|---|---|---|
| `sp_insertar_centro` | centros_salud | INSERT |
| `sp_actualizar_centro` | centros_salud | UPDATE |
| `sp_eliminar_centro` | centros_salud | DELETE |
| `sp_insertar_medico` | medicos | INSERT |
| `sp_actualizar_medico` | medicos | UPDATE |
| `sp_eliminar_medico` | medicos | DELETE |
| `sp_insertar_paciente` | pacientes | INSERT |
| `sp_actualizar_paciente` | pacientes | UPDATE |
| `sp_eliminar_paciente` | pacientes | DELETE |
| `sp_insertar_consulta` | consultas | INSERT |
| `sp_actualizar_consulta` | consultas | UPDATE |
| `sp_eliminar_consulta` | consultas | DELETE |
| `sp_insertar_medicamento` | medicamentos | INSERT |
| `sp_actualizar_medicamento` | medicamentos | UPDATE |
| `sp_eliminar_medicamento` | medicamentos | DELETE |
| `sp_insertar_prescripcion` | prescripciones | INSERT |
| `sp_actualizar_prescripcion` | prescripciones | UPDATE |
| `sp_eliminar_prescripcion` | prescripciones | DELETE |
| `sp_insertar_laboratorio` | laboratorios | INSERT |
| `sp_actualizar_laboratorio` | laboratorios | UPDATE |
| `sp_eliminar_laboratorio` | laboratorios | DELETE |
| `sp_insertar_procedimiento` | procedimientos | INSERT |
| `sp_actualizar_procedimiento` | procedimientos | UPDATE |
| `sp_eliminar_procedimiento` | procedimientos | DELETE |

**Nota:** PL/pgSQL es el lenguaje procedural propio de PostgreSQL. No es idéntico a PL/SQL de Oracle, aunque comparten similitudes sintácticas.

---

## 9. Funciones almacenadas

| Función | Propósito | Retorno |
|---|---|---|
| `fn_calcular_edad(fecha)` | Calcula la edad a partir de la fecha de nacimiento | INT |
| `fn_contar_consultas_paciente(id)` | Cuenta consultas de un paciente | BIGINT |
| `fn_contar_consultas_medico(id)` | Cuenta consultas atendidas por un médico | BIGINT |
| `fn_historial_paciente(id)` | Historial completo de consultas de un paciente | TABLE |
| `fn_medicamentos_stock_bajo(umbral)` | Medicamentos con existencias bajas | TABLE |
| `fn_pacientes_por_alergia(alergia)` | Busca pacientes con una alergia usando JSONB `@>` | TABLE |
| `fn_listar_pacientes()` | Lista todos los pacientes con edad calculada | TABLE |
| `fn_listar_medicos()` | Lista todos los médicos con su centro | TABLE |
| `fn_resumen_consultas_por_medico()` | Totales de consultas por médico | TABLE |
| `fn_resultados_laboratorio(id)` | Resultados de laboratorio con JSONB | TABLE |
| `fn_indicadores_inicio()` | Totales para el panel de control | TABLE |

---

## 10. Vistas

| Vista | Propósito |
|---|---|
| `v_historial_medico` | Historial médico de pacientes (JOIN de 4 tablas) |
| `v_consultas_completas` | Consultas con datos completos del paciente y médico |
| `v_prescripciones_detalle` | Prescripciones con medicamentos y datos del paciente |
| `v_resultados_laboratorio` | Exámenes con resultados JSONB y datos del paciente |
| `v_medicamentos_stock_bajo` | Medicamentos con menos de 10 unidades |
| `v_consultas_por_centro` | Resumen de consultas agrupadas por centro de salud |

---

## 11. Cursores

Los cursores implementados tienen propósito **didáctico**. Algunas operaciones podrían resolverse más eficientemente con consultas SQL directas.

| Función | Cursor interno | Propósito |
|---|---|---|
| `fn_cursor_resumen_medicos()` | `cur_medicos` | Recorre médicos activos y acumula totales |
| `fn_cursor_historial_paciente(id)` | `cur_historial` | Recorre historial de un paciente con contador |
| `fn_cursor_medicamentos_bajo_stock(umbral)` | `cur_med` | Recorre medicamentos y asigna niveles de alerta |

Cada función implementa el ciclo completo: `DECLARE → OPEN → FETCH → EXIT WHEN NOT FOUND → CLOSE`.

---

## 12. Triggers

| Trigger | Tabla | Momento | Función |
|---|---|---|---|
| `trg_updated_at_[tabla]` | Todas (8 tablas) | BEFORE UPDATE | `fn_trigger_updated_at()` — actualiza `updated_at` |
| `trg_existencias_positivas` | medicamentos | BEFORE INSERT/UPDATE | `fn_trigger_existencias_positivas()` — bloquea negativos |
| `trg_validar_consulta` | consultas | BEFORE INSERT/UPDATE | `fn_trigger_validar_consulta()` — valida médico activo |
| `trg_auditoria_[tabla]` | pacientes, medicos, consultas, medicamentos | AFTER INSERT/UPDATE/DELETE | `fn_trigger_auditoria()` — registra cambios |

---

## 13. Operaciones CRUD

Cada entidad tiene rutas Flask completas:

| Entidad | Listar | Crear | Editar | Eliminar | Buscar |
|---|---|---|---|---|---|
| Pacientes | ✓ | ✓ | ✓ | ✓ | ✓ |
| Médicos | ✓ | ✓ | ✓ | ✓ | ✓ |
| Centros de Salud | ✓ | ✓ | ✓ | ✓ | ✓ |
| Consultas | ✓ | ✓ | ✓ | ✓ | ✓ |
| Medicamentos | ✓ | ✓ | ✓ | ✓ | ✓ |
| Prescripciones | ✓ | ✓ | ✓ | ✓ | ✓ |
| Laboratorios | ✓ | ✓ | ✓ | ✓ | ✓ |
| Procedimientos | ✓ | ✓ | ✓ | ✓ | ✓ |
| Auditoría | ✓ (solo lectura) | — | — | — | — |

---

## 14. Interfaz gráfica

- Diseño institucional con paleta azul/blanco/gris
- Menú lateral de navegación siempre visible
- Formularios con validación HTML5 y JavaScript
- Protección CSRF en todos los formularios POST
- Confirmación de eliminación con `confirm()`
- Alertas flash con cierre automático (5 segundos)
- Diseño adaptable a pantallas pequeñas (responsive)
- Badges de estado con colores por semáforo

---

## 15. Seguridad básica

| Medida | Implementación |
|---|---|
| Variables de entorno | `python-dotenv`, archivo `.env` |
| Consultas parametrizadas | Psycopg 3 con placeholders `%s` |
| Protección CSRF | Token aleatorio en sesión Flask |
| Validación HTML5 | Atributos `required`, `type`, `maxlength` |
| Confirmación de eliminaciones | `confirm()` en JavaScript |
| `.env` excluido del repositorio | `.gitignore` |
| Clave secreta Flask | Variable de entorno `SECRET_KEY` |
| Sin inyección SQL | Nunca se concatenan entradas del usuario |

---

## 16. Limitaciones del proyecto

1. **Sin autenticación de usuarios** — El proyecto no implementa login. Es un sistema de gestión local.
2. **Sin paginación** — Las listas muestran todos los registros.
3. **Un proceso por conexión** — No se usa pool de conexiones.
4. **Sin HTTPS** — Configurado solo para ejecución local.
5. **Datos ficticios** — No usar con información real.
6. **Sin pruebas de carga** — El proyecto no fue diseñado para múltiples usuarios simultáneos.
