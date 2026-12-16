"""
app/operaciones.py
Módulo de operaciones con la base de datos.
Todas las escrituras usan procedimientos almacenados (CALL).
Las lecturas usan funciones y vistas.
"""

import json
from .conexion import obtener_conexion


# ============================================================
# UTILIDADES
# ============================================================

def _ejecutar_call(sql, params=()):
    """Ejecuta un CALL a un procedimiento almacenado con commit."""
    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute(sql, params)
        conn.commit()


def _consultar(sql, params=()):
    """Ejecuta una consulta SELECT y retorna lista de diccionarios."""
    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute(sql, params)
            return cur.fetchall()


def _consultar_uno(sql, params=()):
    """Ejecuta una consulta SELECT y retorna un único diccionario."""
    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute(sql, params)
            return cur.fetchone()


# ============================================================
# CENTROS DE SALUD
# ============================================================

def obtener_centros(busqueda=""):
    if busqueda:
        return _consultar(
            "SELECT * FROM centros_salud WHERE nombre ILIKE %s ORDER BY nombre",
            (f"%{busqueda}%",)
        )
    return _consultar("SELECT * FROM centros_salud ORDER BY nombre")


def obtener_centro(id_centro):
    return _consultar_uno("SELECT * FROM centros_salud WHERE id_centro = %s", (id_centro,))


def insertar_centro(nombre, tipo_centro, provincia, canton, direccion, telefono, estado):
    _ejecutar_call(
        "CALL sp_insertar_centro(%s, %s, %s, %s, %s, %s, %s)",
        (nombre, tipo_centro, provincia, canton, direccion, telefono, estado)
    )


def actualizar_centro(id_centro, nombre, tipo_centro, provincia, canton, direccion, telefono, estado):
    _ejecutar_call(
        "CALL sp_actualizar_centro(%s, %s, %s, %s, %s, %s, %s, %s)",
        (id_centro, nombre, tipo_centro, provincia, canton, direccion, telefono, estado)
    )


def eliminar_centro(id_centro):
    _ejecutar_call("CALL sp_eliminar_centro(%s)", (id_centro,))


# ============================================================
# MÉDICOS
# ============================================================

def obtener_medicos(busqueda=""):
    if busqueda:
        return _consultar(
            """SELECT m.*, cs.nombre AS nombre_centro,
                      m.nombre || ' ' || m.apellidos AS nombre_completo
               FROM medicos m LEFT JOIN centros_salud cs ON m.id_centro = cs.id_centro
               WHERE m.nombre ILIKE %s OR m.apellidos ILIKE %s OR m.especialidad ILIKE %s
               ORDER BY m.apellidos""",
            (f"%{busqueda}%", f"%{busqueda}%", f"%{busqueda}%")
        )
    return _consultar(
        """SELECT m.*, cs.nombre AS nombre_centro,
                  m.nombre || ' ' || m.apellidos AS nombre_completo
           FROM medicos m LEFT JOIN centros_salud cs ON m.id_centro = cs.id_centro
           ORDER BY m.apellidos"""
    )


def obtener_medico(id_medico):
    return _consultar_uno(
        """SELECT m.*, cs.nombre AS nombre_centro
           FROM medicos m LEFT JOIN centros_salud cs ON m.id_centro = cs.id_centro
           WHERE m.id_medico = %s""",
        (id_medico,)
    )


def insertar_medico(codigo_prof, nombre, apellidos, especialidad, telefono, correo, id_centro, estado):
    _ejecutar_call(
        "CALL sp_insertar_medico(%s, %s, %s, %s, %s, %s, %s, %s)",
        (codigo_prof, nombre, apellidos, especialidad, telefono, correo, id_centro, estado)
    )


def actualizar_medico(id_medico, codigo_prof, nombre, apellidos, especialidad, telefono, correo, id_centro, estado):
    _ejecutar_call(
        "CALL sp_actualizar_medico(%s, %s, %s, %s, %s, %s, %s, %s, %s)",
        (id_medico, codigo_prof, nombre, apellidos, especialidad, telefono, correo, id_centro, estado)
    )


def eliminar_medico(id_medico):
    _ejecutar_call("CALL sp_eliminar_medico(%s)", (id_medico,))


# ============================================================
# PACIENTES
# ============================================================

def obtener_pacientes(busqueda=""):
    if busqueda:
        return _consultar(
            """SELECT *, fn_calcular_edad(fecha_nac) AS edad,
                      nombre || ' ' || apellidos AS nombre_completo
               FROM pacientes
               WHERE nombre ILIKE %s OR apellidos ILIKE %s OR cedula ILIKE %s
               ORDER BY apellidos""",
            (f"%{busqueda}%", f"%{busqueda}%", f"%{busqueda}%")
        )
    return _consultar(
        """SELECT *, fn_calcular_edad(fecha_nac) AS edad,
                  nombre || ' ' || apellidos AS nombre_completo
           FROM pacientes ORDER BY apellidos"""
    )


def obtener_paciente(id_paciente):
    return _consultar_uno(
        "SELECT *, fn_calcular_edad(fecha_nac) AS edad FROM pacientes WHERE id_paciente = %s",
        (id_paciente,)
    )


def insertar_paciente(cedula, nombre, apellidos, fecha_nac, sexo, telefono,
                      correo, direccion, tipo_sangre, estado, info_medica):
    if isinstance(info_medica, dict):
        info_medica = json.dumps(info_medica, ensure_ascii=False)
    _ejecutar_call(
        "CALL sp_insertar_paciente(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s::jsonb)",
        (cedula, nombre, apellidos, fecha_nac, sexo, telefono,
         correo, direccion, tipo_sangre, estado, info_medica)
    )


def actualizar_paciente(id_paciente, cedula, nombre, apellidos, fecha_nac, sexo,
                        telefono, correo, direccion, tipo_sangre, estado, info_medica):
    if isinstance(info_medica, dict):
        info_medica = json.dumps(info_medica, ensure_ascii=False)
    _ejecutar_call(
        "CALL sp_actualizar_paciente(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s::jsonb)",
        (id_paciente, cedula, nombre, apellidos, fecha_nac, sexo,
         telefono, correo, direccion, tipo_sangre, estado, info_medica)
    )


def eliminar_paciente(id_paciente):
    _ejecutar_call("CALL sp_eliminar_paciente(%s)", (id_paciente,))


# ============================================================
# CONSULTAS MÉDICAS
# ============================================================

def obtener_consultas(busqueda=""):
    if busqueda:
        return _consultar(
            """SELECT c.*, p.nombre || ' ' || p.apellidos AS paciente, p.cedula,
                      m.nombre || ' ' || m.apellidos AS medico, cs.nombre AS centro_salud
               FROM consultas c
               JOIN pacientes p ON c.id_paciente = p.id_paciente
               JOIN medicos m ON c.id_medico = m.id_medico
               JOIN centros_salud cs ON c.id_centro = cs.id_centro
               WHERE p.nombre ILIKE %s OR p.apellidos ILIKE %s OR p.cedula ILIKE %s
               ORDER BY c.fecha_hora DESC""",
            (f"%{busqueda}%", f"%{busqueda}%", f"%{busqueda}%")
        )
    return _consultar(
        """SELECT c.*, p.nombre || ' ' || p.apellidos AS paciente, p.cedula,
                  m.nombre || ' ' || m.apellidos AS medico, cs.nombre AS centro_salud
           FROM consultas c
           JOIN pacientes p ON c.id_paciente = p.id_paciente
           JOIN medicos m ON c.id_medico = m.id_medico
           JOIN centros_salud cs ON c.id_centro = cs.id_centro
           ORDER BY c.fecha_hora DESC"""
    )


def obtener_consulta(id_consulta):
    return _consultar_uno(
        """SELECT c.*, p.nombre || ' ' || p.apellidos AS paciente, p.cedula,
                  m.nombre || ' ' || m.apellidos AS medico, cs.nombre AS centro_salud
           FROM consultas c
           JOIN pacientes p ON c.id_paciente = p.id_paciente
           JOIN medicos m ON c.id_medico = m.id_medico
           JOIN centros_salud cs ON c.id_centro = cs.id_centro
           WHERE c.id_consulta = %s""",
        (id_consulta,)
    )


def insertar_consulta(id_paciente, id_medico, id_centro, fecha_hora, motivo,
                      diagnostico, observaciones, estado, signos_vitales):
    if isinstance(signos_vitales, dict):
        signos_vitales = json.dumps(signos_vitales, ensure_ascii=False)
    _ejecutar_call(
        "CALL sp_insertar_consulta(%s,%s,%s,%s,%s,%s,%s,%s,%s::jsonb)",
        (id_paciente, id_medico, id_centro, fecha_hora, motivo,
         diagnostico, observaciones, estado, signos_vitales)
    )


def actualizar_consulta(id_consulta, id_paciente, id_medico, id_centro, fecha_hora,
                        motivo, diagnostico, observaciones, estado, signos_vitales):
    if isinstance(signos_vitales, dict):
        signos_vitales = json.dumps(signos_vitales, ensure_ascii=False)
    _ejecutar_call(
        "CALL sp_actualizar_consulta(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s::jsonb)",
        (id_consulta, id_paciente, id_medico, id_centro, fecha_hora,
         motivo, diagnostico, observaciones, estado, signos_vitales)
    )


def eliminar_consulta(id_consulta):
    _ejecutar_call("CALL sp_eliminar_consulta(%s)", (id_consulta,))


# ============================================================
# MEDICAMENTOS
# ============================================================

def obtener_medicamentos(busqueda=""):
    if busqueda:
        return _consultar(
            "SELECT * FROM medicamentos WHERE nombre ILIKE %s OR codigo ILIKE %s ORDER BY nombre",
            (f"%{busqueda}%", f"%{busqueda}%")
        )
    return _consultar("SELECT * FROM medicamentos ORDER BY nombre")


def obtener_medicamento(id_medicamento):
    return _consultar_uno("SELECT * FROM medicamentos WHERE id_medicamento = %s", (id_medicamento,))


def insertar_medicamento(codigo, nombre, descripcion, presentacion, concentracion,
                         existencias, fecha_vencimiento, estado):
    _ejecutar_call(
        "CALL sp_insertar_medicamento(%s,%s,%s,%s,%s,%s,%s,%s)",
        (codigo, nombre, descripcion, presentacion, concentracion,
         existencias, fecha_vencimiento, estado)
    )


def actualizar_medicamento(id_medicamento, codigo, nombre, descripcion, presentacion,
                           concentracion, existencias, fecha_vencimiento, estado):
    _ejecutar_call(
        "CALL sp_actualizar_medicamento(%s,%s,%s,%s,%s,%s,%s,%s,%s)",
        (id_medicamento, codigo, nombre, descripcion, presentacion,
         concentracion, existencias, fecha_vencimiento, estado)
    )


def eliminar_medicamento(id_medicamento):
    _ejecutar_call("CALL sp_eliminar_medicamento(%s)", (id_medicamento,))


# ============================================================
# PRESCRIPCIONES
# ============================================================

def obtener_prescripciones(busqueda=""):
    if busqueda:
        return _consultar(
            """SELECT pr.*, p.nombre || ' ' || p.apellidos AS paciente, med.nombre AS medicamento
               FROM prescripciones pr
               JOIN consultas c ON pr.id_consulta = c.id_consulta
               JOIN pacientes p ON c.id_paciente = p.id_paciente
               JOIN medicamentos med ON pr.id_medicamento = med.id_medicamento
               WHERE p.nombre ILIKE %s OR p.apellidos ILIKE %s OR med.nombre ILIKE %s
               ORDER BY pr.fecha_emision DESC""",
            (f"%{busqueda}%", f"%{busqueda}%", f"%{busqueda}%")
        )
    return _consultar(
        """SELECT pr.*, p.nombre || ' ' || p.apellidos AS paciente, med.nombre AS medicamento
           FROM prescripciones pr
           JOIN consultas c ON pr.id_consulta = c.id_consulta
           JOIN pacientes p ON c.id_paciente = p.id_paciente
           JOIN medicamentos med ON pr.id_medicamento = med.id_medicamento
           ORDER BY pr.fecha_emision DESC"""
    )


def obtener_prescripcion(id_prescripcion):
    return _consultar_uno(
        """SELECT pr.*, p.nombre || ' ' || p.apellidos AS paciente, med.nombre AS medicamento
           FROM prescripciones pr
           JOIN consultas c ON pr.id_consulta = c.id_consulta
           JOIN pacientes p ON c.id_paciente = p.id_paciente
           JOIN medicamentos med ON pr.id_medicamento = med.id_medicamento
           WHERE pr.id_prescripcion = %s""",
        (id_prescripcion,)
    )


def insertar_prescripcion(id_consulta, id_medicamento, dosis, frecuencia,
                          duracion, indicaciones, fecha_emision, estado):
    _ejecutar_call(
        "CALL sp_insertar_prescripcion(%s,%s,%s,%s,%s,%s,%s,%s)",
        (id_consulta, id_medicamento, dosis, frecuencia,
         duracion, indicaciones, fecha_emision, estado)
    )


def actualizar_prescripcion(id_prescripcion, id_consulta, id_medicamento, dosis,
                            frecuencia, duracion, indicaciones, fecha_emision, estado):
    _ejecutar_call(
        "CALL sp_actualizar_prescripcion(%s,%s,%s,%s,%s,%s,%s,%s,%s)",
        (id_prescripcion, id_consulta, id_medicamento, dosis,
         frecuencia, duracion, indicaciones, fecha_emision, estado)
    )


def eliminar_prescripcion(id_prescripcion):
    _ejecutar_call("CALL sp_eliminar_prescripcion(%s)", (id_prescripcion,))


# ============================================================
# LABORATORIOS
# ============================================================

def obtener_laboratorios(busqueda=""):
    if busqueda:
        return _consultar(
            """SELECT l.*, p.nombre || ' ' || p.apellidos AS paciente, l.tipo_examen
               FROM laboratorios l
               JOIN consultas c ON l.id_consulta = c.id_consulta
               JOIN pacientes p ON c.id_paciente = p.id_paciente
               WHERE p.nombre ILIKE %s OR l.tipo_examen ILIKE %s
               ORDER BY l.fecha_solicitud DESC""",
            (f"%{busqueda}%", f"%{busqueda}%")
        )
    return _consultar(
        """SELECT l.*, p.nombre || ' ' || p.apellidos AS paciente
           FROM laboratorios l
           JOIN consultas c ON l.id_consulta = c.id_consulta
           JOIN pacientes p ON c.id_paciente = p.id_paciente
           ORDER BY l.fecha_solicitud DESC"""
    )


def obtener_laboratorio(id_laboratorio):
    return _consultar_uno(
        """SELECT l.*, p.nombre || ' ' || p.apellidos AS paciente, p.cedula,
                  m.nombre || ' ' || m.apellidos AS medico
           FROM laboratorios l
           JOIN consultas c ON l.id_consulta = c.id_consulta
           JOIN pacientes p ON c.id_paciente = p.id_paciente
           JOIN medicos m ON c.id_medico = m.id_medico
           WHERE l.id_laboratorio = %s""",
        (id_laboratorio,)
    )


def insertar_laboratorio(id_consulta, tipo_examen, fecha_solicitud, fecha_resultado,
                         resultados, observaciones, estado):
    if isinstance(resultados, dict):
        resultados = json.dumps(resultados, ensure_ascii=False)
    _ejecutar_call(
        "CALL sp_insertar_laboratorio(%s,%s,%s,%s,%s::jsonb,%s,%s)",
        (id_consulta, tipo_examen, fecha_solicitud, fecha_resultado,
         resultados, observaciones, estado)
    )


def actualizar_laboratorio(id_laboratorio, id_consulta, tipo_examen, fecha_solicitud,
                           fecha_resultado, resultados, observaciones, estado):
    if isinstance(resultados, dict):
        resultados = json.dumps(resultados, ensure_ascii=False)
    _ejecutar_call(
        "CALL sp_actualizar_laboratorio(%s,%s,%s,%s,%s,%s::jsonb,%s,%s)",
        (id_laboratorio, id_consulta, tipo_examen, fecha_solicitud,
         fecha_resultado, resultados, observaciones, estado)
    )


def eliminar_laboratorio(id_laboratorio):
    _ejecutar_call("CALL sp_eliminar_laboratorio(%s)", (id_laboratorio,))


# ============================================================
# PROCEDIMIENTOS MÉDICOS
# ============================================================

def obtener_procedimientos(busqueda=""):
    if busqueda:
        return _consultar(
            """SELECT pr.*, p.nombre || ' ' || p.apellidos AS paciente
               FROM procedimientos pr
               JOIN consultas c ON pr.id_consulta = c.id_consulta
               JOIN pacientes p ON c.id_paciente = p.id_paciente
               WHERE p.nombre ILIKE %s OR pr.nombre_proc ILIKE %s
               ORDER BY pr.fecha_realizacion DESC""",
            (f"%{busqueda}%", f"%{busqueda}%")
        )
    return _consultar(
        """SELECT pr.*, p.nombre || ' ' || p.apellidos AS paciente
           FROM procedimientos pr
           JOIN consultas c ON pr.id_consulta = c.id_consulta
           JOIN pacientes p ON c.id_paciente = p.id_paciente
           ORDER BY pr.fecha_realizacion DESC"""
    )


def obtener_procedimiento(id_procedimiento):
    return _consultar_uno(
        """SELECT pr.*, p.nombre || ' ' || p.apellidos AS paciente, p.cedula,
                  m.nombre || ' ' || m.apellidos AS medico
           FROM procedimientos pr
           JOIN consultas c ON pr.id_consulta = c.id_consulta
           JOIN pacientes p ON c.id_paciente = p.id_paciente
           JOIN medicos m ON c.id_medico = m.id_medico
           WHERE pr.id_procedimiento = %s""",
        (id_procedimiento,)
    )


def insertar_procedimiento(id_consulta, nombre_proc, descripcion,
                           fecha_realizacion, resultado, observaciones, estado):
    _ejecutar_call(
        "CALL sp_insertar_procedimiento(%s,%s,%s,%s,%s,%s,%s)",
        (id_consulta, nombre_proc, descripcion,
         fecha_realizacion, resultado, observaciones, estado)
    )


def actualizar_procedimiento(id_procedimiento, id_consulta, nombre_proc, descripcion,
                             fecha_realizacion, resultado, observaciones, estado):
    _ejecutar_call(
        "CALL sp_actualizar_procedimiento(%s,%s,%s,%s,%s,%s,%s,%s)",
        (id_procedimiento, id_consulta, nombre_proc, descripcion,
         fecha_realizacion, resultado, observaciones, estado)
    )


def eliminar_procedimiento(id_procedimiento):
    _ejecutar_call("CALL sp_eliminar_procedimiento(%s)", (id_procedimiento,))


# ============================================================
# REPORTES Y CONSULTAS ESPECIALES
# ============================================================

def obtener_indicadores():
    return _consultar_uno("SELECT * FROM fn_indicadores_inicio()")


def obtener_consultas_recientes(limite=5):
    return _consultar(
        """SELECT c.id_consulta, c.fecha_hora,
                  p.nombre || ' ' || p.apellidos AS paciente,
                  m.nombre || ' ' || m.apellidos AS medico,
                  c.motivo, c.estado
           FROM consultas c
           JOIN pacientes p ON c.id_paciente = p.id_paciente
           JOIN medicos m ON c.id_medico = m.id_medico
           ORDER BY c.fecha_hora DESC
           LIMIT %s""",
        (limite,)
    )


def obtener_historial_paciente(id_paciente):
    return _consultar("SELECT * FROM fn_historial_paciente(%s)", (id_paciente,))


def obtener_medicamentos_stock_bajo(umbral=10):
    return _consultar("SELECT * FROM fn_cursor_medicamentos_bajo_stock(%s)", (umbral,))


def obtener_pacientes_por_alergia(alergia):
    return _consultar("SELECT * FROM fn_pacientes_por_alergia(%s)", (alergia,))


def obtener_resumen_medicos():
    return _consultar("SELECT * FROM fn_cursor_resumen_medicos()")


def obtener_auditoria(limite=100):
    return _consultar(
        "SELECT * FROM auditoria ORDER BY fecha_hora DESC LIMIT %s",
        (limite,)
    )


def obtener_vista_prescripciones():
    return _consultar("SELECT * FROM v_prescripciones_detalle ORDER BY fecha_emision DESC")


def obtener_vista_laboratorios():
    return _consultar("SELECT * FROM v_resultados_laboratorio ORDER BY fecha_solicitud DESC")


def obtener_vista_consultas_por_centro():
    return _consultar("SELECT * FROM v_consultas_por_centro ORDER BY total_consultas DESC")
