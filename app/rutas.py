"""
app/rutas.py
Rutas y controladores de la aplicación Flask.
Incluye protección CSRF básica, validación y manejo de errores.
"""

import secrets
from functools import wraps
from flask import (Blueprint, render_template, request, redirect,
                   url_for, flash, session, abort)
from . import operaciones as ops

rutas_bp = Blueprint("rutas", __name__)

# ============================================================
# PROTECCIÓN CSRF (implementación sencilla sin dependencias extra)
# ============================================================

def generar_csrf_token():
    if "csrf_token" not in session:
        session["csrf_token"] = secrets.token_hex(32)
    return session["csrf_token"]


def verificar_csrf():
    token_form = request.form.get("csrf_token", "")
    token_session = session.get("csrf_token", "")
    if not token_form or token_form != token_session:
        abort(403)


def csrf_requerido(f):
    @wraps(f)
    def decorada(*args, **kwargs):
        if request.method == "POST":
            verificar_csrf()
        return f(*args, **kwargs)
    return decorada


# Inyectar token en todas las plantillas
@rutas_bp.context_processor
def inyectar_csrf():
    return {"csrf_token": generar_csrf_token()}


# ============================================================
# MANEJADORES DE ERROR
# ============================================================

@rutas_bp.app_errorhandler(403)
def error_403(e):
    return render_template("error.html", codigo=403,
                           mensaje="Acceso no autorizado o token CSRF inválido."), 403


@rutas_bp.app_errorhandler(404)
def error_404(e):
    return render_template("error.html", codigo=404,
                           mensaje="La página solicitada no fue encontrada."), 404


@rutas_bp.app_errorhandler(500)
def error_500(e):
    return render_template("error.html", codigo=500,
                           mensaje="Error interno del servidor."), 500


# ============================================================
# INICIO
# ============================================================

@rutas_bp.route("/")
def inicio():
    try:
        indicadores = ops.obtener_indicadores()
        consultas_recientes = ops.obtener_consultas_recientes(5)
    except Exception as e:
        flash(f"Error al cargar indicadores: {e}", "danger")
        indicadores = None
        consultas_recientes = []
    return render_template("inicio.html",
                           indicadores=indicadores,
                           consultas_recientes=consultas_recientes)


# ============================================================
# CENTROS DE SALUD
# ============================================================

@rutas_bp.route("/centros")
def centros():
    busqueda = request.args.get("busqueda", "")
    try:
        lista = ops.obtener_centros(busqueda)
    except Exception as e:
        flash(f"Error al cargar centros: {e}", "danger")
        lista = []
    return render_template("centros_salud.html", centros=lista, busqueda=busqueda)


@rutas_bp.route("/centros/nuevo", methods=["GET", "POST"])
@csrf_requerido
def nuevo_centro():
    if request.method == "POST":
        try:
            ops.insertar_centro(
                request.form["nombre"],
                request.form["tipo_centro"],
                request.form["provincia"],
                request.form["canton"],
                request.form.get("direccion", ""),
                request.form.get("telefono", ""),
                request.form.get("estado", "activo")
            )
            flash("Centro de salud registrado correctamente.", "success")
            return redirect(url_for("rutas.centros"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("form_centro.html", centro=None, accion="Nuevo")


@rutas_bp.route("/centros/editar/<int:id_centro>", methods=["GET", "POST"])
@csrf_requerido
def editar_centro(id_centro):
    centro = ops.obtener_centro(id_centro)
    if not centro:
        flash("Centro no encontrado.", "warning")
        return redirect(url_for("rutas.centros"))
    if request.method == "POST":
        try:
            ops.actualizar_centro(
                id_centro,
                request.form["nombre"],
                request.form["tipo_centro"],
                request.form["provincia"],
                request.form["canton"],
                request.form.get("direccion", ""),
                request.form.get("telefono", ""),
                request.form.get("estado", "activo")
            )
            flash("Centro de salud actualizado correctamente.", "success")
            return redirect(url_for("rutas.centros"))
        except Exception as e:
            flash(f"Error al actualizar: {e}", "danger")
    return render_template("form_centro.html", centro=centro, accion="Editar")


@rutas_bp.route("/centros/eliminar/<int:id_centro>", methods=["POST"])
@csrf_requerido
def eliminar_centro(id_centro):
    try:
        ops.eliminar_centro(id_centro)
        flash("Centro de salud eliminado.", "success")
    except Exception as e:
        flash(f"No se pudo eliminar: {e}", "danger")
    return redirect(url_for("rutas.centros"))


# ============================================================
# MÉDICOS
# ============================================================

@rutas_bp.route("/medicos")
def medicos():
    busqueda = request.args.get("busqueda", "")
    try:
        lista = ops.obtener_medicos(busqueda)
    except Exception as e:
        flash(f"Error al cargar médicos: {e}", "danger")
        lista = []
    return render_template("medicos.html", medicos=lista, busqueda=busqueda)


@rutas_bp.route("/medicos/nuevo", methods=["GET", "POST"])
@csrf_requerido
def nuevo_medico():
    centros = ops.obtener_centros()
    if request.method == "POST":
        try:
            ops.insertar_medico(
                request.form["codigo_prof"],
                request.form["nombre"],
                request.form["apellidos"],
                request.form["especialidad"],
                request.form.get("telefono", ""),
                request.form.get("correo", ""),
                request.form.get("id_centro") or None,
                request.form.get("estado", "activo")
            )
            flash("Médico registrado correctamente.", "success")
            return redirect(url_for("rutas.medicos"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("form_medico.html", medico=None, centros=centros, accion="Nuevo")


@rutas_bp.route("/medicos/editar/<int:id_medico>", methods=["GET", "POST"])
@csrf_requerido
def editar_medico(id_medico):
    medico = ops.obtener_medico(id_medico)
    centros = ops.obtener_centros()
    if not medico:
        flash("Médico no encontrado.", "warning")
        return redirect(url_for("rutas.medicos"))
    if request.method == "POST":
        try:
            ops.actualizar_medico(
                id_medico,
                request.form["codigo_prof"],
                request.form["nombre"],
                request.form["apellidos"],
                request.form["especialidad"],
                request.form.get("telefono", ""),
                request.form.get("correo", ""),
                request.form.get("id_centro") or None,
                request.form.get("estado", "activo")
            )
            flash("Médico actualizado correctamente.", "success")
            return redirect(url_for("rutas.medicos"))
        except Exception as e:
            flash(f"Error al actualizar: {e}", "danger")
    return render_template("form_medico.html", medico=medico, centros=centros, accion="Editar")


@rutas_bp.route("/medicos/eliminar/<int:id_medico>", methods=["POST"])
@csrf_requerido
def eliminar_medico(id_medico):
    try:
        ops.eliminar_medico(id_medico)
        flash("Médico eliminado.", "success")
    except Exception as e:
        flash(f"No se pudo eliminar: {e}", "danger")
    return redirect(url_for("rutas.medicos"))


# ============================================================
# PACIENTES
# ============================================================

@rutas_bp.route("/pacientes")
def pacientes():
    busqueda = request.args.get("busqueda", "")
    try:
        lista = ops.obtener_pacientes(busqueda)
    except Exception as e:
        flash(f"Error al cargar pacientes: {e}", "danger")
        lista = []
    return render_template("pacientes.html", pacientes=lista, busqueda=busqueda)


@rutas_bp.route("/pacientes/nuevo", methods=["GET", "POST"])
@csrf_requerido
def nuevo_paciente():
    if request.method == "POST":
        try:
            import json as _json
            info = {
                "alergias": [a.strip() for a in request.form.get("alergias", "").split(",") if a.strip()],
                "antecedentes": [a.strip() for a in request.form.get("antecedentes", "").split(",") if a.strip()],
                "observaciones": request.form.get("observaciones_jsonb", "")
            }
            ops.insertar_paciente(
                request.form["cedula"],
                request.form["nombre"],
                request.form["apellidos"],
                request.form["fecha_nac"],
                request.form["sexo"],
                request.form.get("telefono", ""),
                request.form.get("correo", ""),
                request.form.get("direccion", ""),
                request.form.get("tipo_sangre") or None,
                request.form.get("estado", "activo"),
                info
            )
            flash("Paciente registrado correctamente.", "success")
            return redirect(url_for("rutas.pacientes"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("form_paciente.html", paciente=None, accion="Nuevo")


@rutas_bp.route("/pacientes/editar/<int:id_paciente>", methods=["GET", "POST"])
@csrf_requerido
def editar_paciente(id_paciente):
    paciente = ops.obtener_paciente(id_paciente)
    if not paciente:
        flash("Paciente no encontrado.", "warning")
        return redirect(url_for("rutas.pacientes"))
    if request.method == "POST":
        try:
            import json as _json
            info = {
                "alergias": [a.strip() for a in request.form.get("alergias", "").split(",") if a.strip()],
                "antecedentes": [a.strip() for a in request.form.get("antecedentes", "").split(",") if a.strip()],
                "observaciones": request.form.get("observaciones_jsonb", "")
            }
            ops.actualizar_paciente(
                id_paciente,
                request.form["cedula"],
                request.form["nombre"],
                request.form["apellidos"],
                request.form["fecha_nac"],
                request.form["sexo"],
                request.form.get("telefono", ""),
                request.form.get("correo", ""),
                request.form.get("direccion", ""),
                request.form.get("tipo_sangre") or None,
                request.form.get("estado", "activo"),
                info
            )
            flash("Paciente actualizado correctamente.", "success")
            return redirect(url_for("rutas.pacientes"))
        except Exception as e:
            flash(f"Error al actualizar: {e}", "danger")
    return render_template("form_paciente.html", paciente=paciente, accion="Editar")


@rutas_bp.route("/pacientes/eliminar/<int:id_paciente>", methods=["POST"])
@csrf_requerido
def eliminar_paciente(id_paciente):
    try:
        ops.eliminar_paciente(id_paciente)
        flash("Paciente eliminado.", "success")
    except Exception as e:
        flash(f"No se pudo eliminar: {e}", "danger")
    return redirect(url_for("rutas.pacientes"))


# ============================================================
# CONSULTAS MÉDICAS
# ============================================================

@rutas_bp.route("/consultas")
def consultas():
    busqueda = request.args.get("busqueda", "")
    try:
        lista = ops.obtener_consultas(busqueda)
    except Exception as e:
        flash(f"Error al cargar consultas: {e}", "danger")
        lista = []
    return render_template("consultas.html", consultas=lista, busqueda=busqueda)


@rutas_bp.route("/consultas/nueva", methods=["GET", "POST"])
@csrf_requerido
def nueva_consulta():
    pacientes_lista = ops.obtener_pacientes()
    medicos_lista   = ops.obtener_medicos()
    centros_lista   = ops.obtener_centros()
    if request.method == "POST":
        try:
            import json as _json
            sv_raw = request.form.get("signos_vitales_json", "{}")
            try:
                sv = _json.loads(sv_raw) if sv_raw.strip() else {}
            except Exception:
                sv = {}
            ops.insertar_consulta(
                request.form["id_paciente"],
                request.form["id_medico"],
                request.form["id_centro"],
                request.form["fecha_hora"],
                request.form["motivo"],
                request.form.get("diagnostico", ""),
                request.form.get("observaciones", ""),
                request.form.get("estado", "programada"),
                sv
            )
            flash("Consulta registrada correctamente.", "success")
            return redirect(url_for("rutas.consultas"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("form_consulta.html", consulta=None,
                           pacientes=pacientes_lista, medicos=medicos_lista,
                           centros=centros_lista, accion="Nueva")


@rutas_bp.route("/consultas/editar/<int:id_consulta>", methods=["GET", "POST"])
@csrf_requerido
def editar_consulta(id_consulta):
    consulta = ops.obtener_consulta(id_consulta)
    if not consulta:
        flash("Consulta no encontrada.", "warning")
        return redirect(url_for("rutas.consultas"))
    pacientes_lista = ops.obtener_pacientes()
    medicos_lista   = ops.obtener_medicos()
    centros_lista   = ops.obtener_centros()
    if request.method == "POST":
        try:
            import json as _json
            sv_raw = request.form.get("signos_vitales_json", "{}")
            try:
                sv = _json.loads(sv_raw) if sv_raw.strip() else {}
            except Exception:
                sv = {}
            ops.actualizar_consulta(
                id_consulta,
                request.form["id_paciente"],
                request.form["id_medico"],
                request.form["id_centro"],
                request.form["fecha_hora"],
                request.form["motivo"],
                request.form.get("diagnostico", ""),
                request.form.get("observaciones", ""),
                request.form.get("estado", "programada"),
                sv
            )
            flash("Consulta actualizada correctamente.", "success")
            return redirect(url_for("rutas.consultas"))
        except Exception as e:
            flash(f"Error al actualizar: {e}", "danger")
    return render_template("form_consulta.html", consulta=consulta,
                           pacientes=pacientes_lista, medicos=medicos_lista,
                           centros=centros_lista, accion="Editar")


@rutas_bp.route("/consultas/eliminar/<int:id_consulta>", methods=["POST"])
@csrf_requerido
def eliminar_consulta(id_consulta):
    try:
        ops.eliminar_consulta(id_consulta)
        flash("Consulta eliminada.", "success")
    except Exception as e:
        flash(f"No se pudo eliminar: {e}", "danger")
    return redirect(url_for("rutas.consultas"))


# ============================================================
# MEDICAMENTOS
# ============================================================

@rutas_bp.route("/medicamentos")
def medicamentos():
    busqueda = request.args.get("busqueda", "")
    try:
        lista = ops.obtener_medicamentos(busqueda)
    except Exception as e:
        flash(f"Error al cargar medicamentos: {e}", "danger")
        lista = []
    return render_template("medicamentos.html", medicamentos=lista, busqueda=busqueda)


@rutas_bp.route("/medicamentos/nuevo", methods=["GET", "POST"])
@csrf_requerido
def nuevo_medicamento():
    if request.method == "POST":
        try:
            ops.insertar_medicamento(
                request.form["codigo"],
                request.form["nombre"],
                request.form.get("descripcion", ""),
                request.form.get("presentacion", ""),
                request.form.get("concentracion", ""),
                int(request.form.get("existencias", 0)),
                request.form.get("fecha_vencimiento") or None,
                request.form.get("estado", "activo")
            )
            flash("Medicamento registrado correctamente.", "success")
            return redirect(url_for("rutas.medicamentos"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("form_medicamento.html", medicamento=None, accion="Nuevo")


@rutas_bp.route("/medicamentos/editar/<int:id_medicamento>", methods=["GET", "POST"])
@csrf_requerido
def editar_medicamento(id_medicamento):
    medicamento = ops.obtener_medicamento(id_medicamento)
    if not medicamento:
        flash("Medicamento no encontrado.", "warning")
        return redirect(url_for("rutas.medicamentos"))
    if request.method == "POST":
        try:
            ops.actualizar_medicamento(
                id_medicamento,
                request.form["codigo"],
                request.form["nombre"],
                request.form.get("descripcion", ""),
                request.form.get("presentacion", ""),
                request.form.get("concentracion", ""),
                int(request.form.get("existencias", 0)),
                request.form.get("fecha_vencimiento") or None,
                request.form.get("estado", "activo")
            )
            flash("Medicamento actualizado correctamente.", "success")
            return redirect(url_for("rutas.medicamentos"))
        except Exception as e:
            flash(f"Error al actualizar: {e}", "danger")
    return render_template("form_medicamento.html", medicamento=medicamento, accion="Editar")


@rutas_bp.route("/medicamentos/eliminar/<int:id_medicamento>", methods=["POST"])
@csrf_requerido
def eliminar_medicamento(id_medicamento):
    try:
        ops.eliminar_medicamento(id_medicamento)
        flash("Medicamento eliminado.", "success")
    except Exception as e:
        flash(f"No se pudo eliminar: {e}", "danger")
    return redirect(url_for("rutas.medicamentos"))


# ============================================================
# PRESCRIPCIONES
# ============================================================

@rutas_bp.route("/prescripciones")
def prescripciones():
    busqueda = request.args.get("busqueda", "")
    try:
        lista = ops.obtener_prescripciones(busqueda)
    except Exception as e:
        flash(f"Error al cargar prescripciones: {e}", "danger")
        lista = []
    return render_template("prescripciones.html", prescripciones=lista, busqueda=busqueda)


@rutas_bp.route("/prescripciones/nueva", methods=["GET", "POST"])
@csrf_requerido
def nueva_prescripcion():
    consultas_lista    = ops.obtener_consultas()
    medicamentos_lista = ops.obtener_medicamentos()
    if request.method == "POST":
        try:
            ops.insertar_prescripcion(
                request.form["id_consulta"],
                request.form["id_medicamento"],
                request.form["dosis"],
                request.form["frecuencia"],
                request.form.get("duracion", ""),
                request.form.get("indicaciones", ""),
                request.form.get("fecha_emision") or None,
                request.form.get("estado", "activa")
            )
            flash("Prescripción registrada correctamente.", "success")
            return redirect(url_for("rutas.prescripciones"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("form_prescripcion.html", prescripcion=None,
                           consultas=consultas_lista, medicamentos=medicamentos_lista, accion="Nueva")


@rutas_bp.route("/prescripciones/editar/<int:id_prescripcion>", methods=["GET", "POST"])
@csrf_requerido
def editar_prescripcion(id_prescripcion):
    prescripcion = ops.obtener_prescripcion(id_prescripcion)
    if not prescripcion:
        flash("Prescripción no encontrada.", "warning")
        return redirect(url_for("rutas.prescripciones"))
    consultas_lista    = ops.obtener_consultas()
    medicamentos_lista = ops.obtener_medicamentos()
    if request.method == "POST":
        try:
            ops.actualizar_prescripcion(
                id_prescripcion,
                request.form["id_consulta"],
                request.form["id_medicamento"],
                request.form["dosis"],
                request.form["frecuencia"],
                request.form.get("duracion", ""),
                request.form.get("indicaciones", ""),
                request.form.get("fecha_emision") or None,
                request.form.get("estado", "activa")
            )
            flash("Prescripción actualizada correctamente.", "success")
            return redirect(url_for("rutas.prescripciones"))
        except Exception as e:
            flash(f"Error al actualizar: {e}", "danger")
    return render_template("form_prescripcion.html", prescripcion=prescripcion,
                           consultas=consultas_lista, medicamentos=medicamentos_lista, accion="Editar")


@rutas_bp.route("/prescripciones/eliminar/<int:id_prescripcion>", methods=["POST"])
@csrf_requerido
def eliminar_prescripcion(id_prescripcion):
    try:
        ops.eliminar_prescripcion(id_prescripcion)
        flash("Prescripción eliminada.", "success")
    except Exception as e:
        flash(f"No se pudo eliminar: {e}", "danger")
    return redirect(url_for("rutas.prescripciones"))


# ============================================================
# LABORATORIOS
# ============================================================

@rutas_bp.route("/laboratorios")
def laboratorios():
    busqueda = request.args.get("busqueda", "")
    try:
        lista = ops.obtener_laboratorios(busqueda)
    except Exception as e:
        flash(f"Error al cargar laboratorios: {e}", "danger")
        lista = []
    return render_template("laboratorios.html", laboratorios=lista, busqueda=busqueda)


@rutas_bp.route("/laboratorios/nuevo", methods=["GET", "POST"])
@csrf_requerido
def nuevo_laboratorio():
    consultas_lista = ops.obtener_consultas()
    if request.method == "POST":
        try:
            import json as _json
            res_raw = request.form.get("resultados_json", "{}")
            try:
                res = _json.loads(res_raw) if res_raw.strip() else {}
            except Exception:
                res = {}
            ops.insertar_laboratorio(
                request.form["id_consulta"],
                request.form["tipo_examen"],
                request.form.get("fecha_solicitud") or None,
                request.form.get("fecha_resultado") or None,
                res,
                request.form.get("observaciones", ""),
                request.form.get("estado", "solicitado")
            )
            flash("Examen de laboratorio registrado correctamente.", "success")
            return redirect(url_for("rutas.laboratorios"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("form_laboratorio.html", laboratorio=None,
                           consultas=consultas_lista, accion="Nuevo")


@rutas_bp.route("/laboratorios/editar/<int:id_laboratorio>", methods=["GET", "POST"])
@csrf_requerido
def editar_laboratorio(id_laboratorio):
    laboratorio = ops.obtener_laboratorio(id_laboratorio)
    if not laboratorio:
        flash("Laboratorio no encontrado.", "warning")
        return redirect(url_for("rutas.laboratorios"))
    consultas_lista = ops.obtener_consultas()
    if request.method == "POST":
        try:
            import json as _json
            res_raw = request.form.get("resultados_json", "{}")
            try:
                res = _json.loads(res_raw) if res_raw.strip() else {}
            except Exception:
                res = {}
            ops.actualizar_laboratorio(
                id_laboratorio,
                request.form["id_consulta"],
                request.form["tipo_examen"],
                request.form.get("fecha_solicitud") or None,
                request.form.get("fecha_resultado") or None,
                res,
                request.form.get("observaciones", ""),
                request.form.get("estado", "solicitado")
            )
            flash("Laboratorio actualizado correctamente.", "success")
            return redirect(url_for("rutas.laboratorios"))
        except Exception as e:
            flash(f"Error al actualizar: {e}", "danger")
    return render_template("form_laboratorio.html", laboratorio=laboratorio,
                           consultas=consultas_lista, accion="Editar")


@rutas_bp.route("/laboratorios/eliminar/<int:id_laboratorio>", methods=["POST"])
@csrf_requerido
def eliminar_laboratorio(id_laboratorio):
    try:
        ops.eliminar_laboratorio(id_laboratorio)
        flash("Examen de laboratorio eliminado.", "success")
    except Exception as e:
        flash(f"No se pudo eliminar: {e}", "danger")
    return redirect(url_for("rutas.laboratorios"))


# ============================================================
# PROCEDIMIENTOS MÉDICOS
# ============================================================

@rutas_bp.route("/procedimientos")
def procedimientos():
    busqueda = request.args.get("busqueda", "")
    try:
        lista = ops.obtener_procedimientos(busqueda)
    except Exception as e:
        flash(f"Error al cargar procedimientos: {e}", "danger")
        lista = []
    return render_template("procedimientos.html", procedimientos=lista, busqueda=busqueda)


@rutas_bp.route("/procedimientos/nuevo", methods=["GET", "POST"])
@csrf_requerido
def nuevo_procedimiento():
    consultas_lista = ops.obtener_consultas()
    if request.method == "POST":
        try:
            ops.insertar_procedimiento(
                request.form["id_consulta"],
                request.form["nombre_proc"],
                request.form.get("descripcion", ""),
                request.form.get("fecha_realizacion") or None,
                request.form.get("resultado", ""),
                request.form.get("observaciones", ""),
                request.form.get("estado", "programado")
            )
            flash("Procedimiento registrado correctamente.", "success")
            return redirect(url_for("rutas.procedimientos"))
        except Exception as e:
            flash(f"Error al registrar: {e}", "danger")
    return render_template("form_procedimiento.html", procedimiento=None,
                           consultas=consultas_lista, accion="Nuevo")


@rutas_bp.route("/procedimientos/editar/<int:id_procedimiento>", methods=["GET", "POST"])
@csrf_requerido
def editar_procedimiento(id_procedimiento):
    procedimiento = ops.obtener_procedimiento(id_procedimiento)
    if not procedimiento:
        flash("Procedimiento no encontrado.", "warning")
        return redirect(url_for("rutas.procedimientos"))
    consultas_lista = ops.obtener_consultas()
    if request.method == "POST":
        try:
            ops.actualizar_procedimiento(
                id_procedimiento,
                request.form["id_consulta"],
                request.form["nombre_proc"],
                request.form.get("descripcion", ""),
                request.form.get("fecha_realizacion") or None,
                request.form.get("resultado", ""),
                request.form.get("observaciones", ""),
                request.form.get("estado", "programado")
            )
            flash("Procedimiento actualizado correctamente.", "success")
            return redirect(url_for("rutas.procedimientos"))
        except Exception as e:
            flash(f"Error al actualizar: {e}", "danger")
    return render_template("form_procedimiento.html", procedimiento=procedimiento,
                           consultas=consultas_lista, accion="Editar")


@rutas_bp.route("/procedimientos/eliminar/<int:id_procedimiento>", methods=["POST"])
@csrf_requerido
def eliminar_procedimiento(id_procedimiento):
    try:
        ops.eliminar_procedimiento(id_procedimiento)
        flash("Procedimiento eliminado.", "success")
    except Exception as e:
        flash(f"No se pudo eliminar: {e}", "danger")
    return redirect(url_for("rutas.procedimientos"))


# ============================================================
# REPORTES
# ============================================================

@rutas_bp.route("/reportes")
def reportes():
    return render_template("reportes.html")


@rutas_bp.route("/reportes/historial")
def reporte_historial():
    pacientes_lista = ops.obtener_pacientes()
    id_paciente = request.args.get("id_paciente", type=int)
    historial = []
    paciente = None
    if id_paciente:
        historial = ops.obtener_historial_paciente(id_paciente)
        paciente  = ops.obtener_paciente(id_paciente)
    return render_template("reporte_historial.html",
                           pacientes=pacientes_lista, historial=historial,
                           paciente=paciente, id_paciente=id_paciente)


@rutas_bp.route("/reportes/medicos")
def reporte_medicos():
    datos = ops.obtener_resumen_medicos()
    return render_template("reporte_medicos.html", datos=datos)


@rutas_bp.route("/reportes/centros")
def reporte_centros():
    datos = ops.obtener_vista_consultas_por_centro()
    return render_template("reporte_centros.html", datos=datos)


@rutas_bp.route("/reportes/stock")
def reporte_stock():
    umbral = request.args.get("umbral", 10, type=int)
    datos  = ops.obtener_medicamentos_stock_bajo(umbral)
    return render_template("reporte_stock.html", datos=datos, umbral=umbral)


@rutas_bp.route("/reportes/laboratorios")
def reporte_laboratorios():
    datos = ops.obtener_vista_laboratorios()
    return render_template("reporte_laboratorios.html", datos=datos)


@rutas_bp.route("/reportes/prescripciones")
def reporte_prescripciones():
    datos = ops.obtener_vista_prescripciones()
    return render_template("reporte_prescripciones_vista.html", datos=datos)


@rutas_bp.route("/reportes/alergias")
def reporte_alergias():
    alergia = request.args.get("alergia", "")
    datos = []
    if alergia:
        datos = ops.obtener_pacientes_por_alergia(alergia)
    return render_template("reporte_alergias.html", datos=datos, alergia=alergia)


@rutas_bp.route("/reportes/auditoria")
def reporte_auditoria():
    datos = ops.obtener_auditoria(200)
    return render_template("reporte_auditoria.html", datos=datos)
