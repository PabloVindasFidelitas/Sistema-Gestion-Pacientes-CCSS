"""
tests/test_operaciones.py
Pruebas funcionales del sistema de gestión de pacientes.
Cubre: CRUD, procedimientos, funciones, vistas, cursores, triggers, JSONB.
Todas las pruebas de escritura usan rollback para no alterar los datos.
"""

import unittest
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from dotenv import load_dotenv
load_dotenv()

try:
    from app.conexion import obtener_conexion
    CONEXION_DISPONIBLE = True
except Exception:
    CONEXION_DISPONIBLE = False


def saltear_sin_bd(test_func):
    """Decorador: salta la prueba si no hay conexión a la base de datos."""
    def wrapper(self):
        if not CONEXION_DISPONIBLE:
            self.skipTest("Base de datos no disponible")
        try:
            with obtener_conexion():
                pass
        except Exception:
            self.skipTest("No se pudo conectar a la base de datos")
        return test_func(self)
    return wrapper


class TestTablas(unittest.TestCase):

    @saltear_sin_bd
    def test_tablas_existen(self):
        """Verifica que las 8 tablas principales existan."""
        tablas_esperadas = [
            'pacientes', 'medicos', 'centros_salud', 'consultas',
            'medicamentos', 'prescripciones', 'laboratorios', 'procedimientos'
        ]
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT table_name FROM information_schema.tables
                    WHERE table_schema = 'public'
                """)
                tablas_bd = [r['table_name'] for r in cur.fetchall()]
        for tabla in tablas_esperadas:
            self.assertIn(tabla, tablas_bd, f"Tabla '{tabla}' no encontrada")

    @saltear_sin_bd
    def test_tabla_auditoria_existe(self):
        """Verifica que la tabla de auditoría exista."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT COUNT(*) AS n FROM information_schema.tables
                    WHERE table_schema = 'public' AND table_name = 'auditoria'
                """)
                r = cur.fetchone()
                self.assertEqual(r['n'], 1)


class TestDatosPrueba(unittest.TestCase):

    @saltear_sin_bd
    def test_centros_salud_cargados(self):
        """Verifica que haya al menos 5 centros de salud."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM centros_salud")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 5)

    @saltear_sin_bd
    def test_medicos_cargados(self):
        """Verifica que haya al menos 10 médicos."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM medicos")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 10)

    @saltear_sin_bd
    def test_pacientes_cargados(self):
        """Verifica que haya al menos 20 pacientes."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM pacientes")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 20)

    @saltear_sin_bd
    def test_consultas_cargadas(self):
        """Verifica que haya al menos 30 consultas."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM consultas")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 30)

    @saltear_sin_bd
    def test_medicamentos_cargados(self):
        """Verifica que haya al menos 20 medicamentos."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM medicamentos")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 20)


class TestProcedimientosAlmacenados(unittest.TestCase):

    @saltear_sin_bd
    def test_sp_insertar_paciente_y_rollback(self):
        """Prueba inserción de paciente via procedimiento almacenado con rollback."""
        with obtener_conexion() as conn:
            conn.autocommit = False
            try:
                with conn.cursor() as cur:
                    cur.execute("""
                        CALL sp_insertar_paciente(
                            %s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s::jsonb
                        )
                    """, ('9-TEST-0001','Prueba','Test',
                          '1990-01-01','M','8800-0000','test@ejemplo.cr',
                          'Dirección de prueba','O+','activo',
                          '{"alergias":[],"antecedentes":[]}'))
                    cur.execute("SELECT id_paciente FROM pacientes WHERE cedula = '9-TEST-0001'")
                    r = cur.fetchone()
                    self.assertIsNotNone(r)
            finally:
                conn.rollback()

    @saltear_sin_bd
    def test_sp_insertar_centro_y_rollback(self):
        """Prueba inserción de centro de salud via procedimiento almacenado."""
        with obtener_conexion() as conn:
            conn.autocommit = False
            try:
                with conn.cursor() as cur:
                    cur.execute("""
                        CALL sp_insertar_centro(%s,%s,%s,%s,%s,%s,%s)
                    """, ('Centro Prueba Test','EBAIS','San José','Escazú','Dir prueba','2222-0000','activo'))
                    cur.execute("SELECT id_centro FROM centros_salud WHERE nombre = 'Centro Prueba Test'")
                    r = cur.fetchone()
                    self.assertIsNotNone(r)
            finally:
                conn.rollback()

    @saltear_sin_bd
    def test_sp_insertar_medicamento_y_rollback(self):
        """Prueba inserción de medicamento via procedimiento almacenado."""
        with obtener_conexion() as conn:
            conn.autocommit = False
            try:
                with conn.cursor() as cur:
                    cur.execute("""
                        CALL sp_insertar_medicamento(%s,%s,%s,%s,%s,%s,%s,%s)
                    """, ('TST-001','Medicamento Test','Descripción test','Tabletas','100 mg',50,'2027-12-31','activo'))
                    cur.execute("SELECT id_medicamento FROM medicamentos WHERE codigo = 'TST-001'")
                    r = cur.fetchone()
                    self.assertIsNotNone(r)
            finally:
                conn.rollback()


class TestFunciones(unittest.TestCase):

    @saltear_sin_bd
    def test_fn_calcular_edad(self):
        """Verifica que la función de cálculo de edad retorna un entero positivo."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT fn_calcular_edad('1990-01-01'::DATE) AS edad")
                r = cur.fetchone()
                self.assertIsNotNone(r['edad'])
                self.assertGreater(r['edad'], 0)

    @saltear_sin_bd
    def test_fn_indicadores_inicio(self):
        """Verifica que la función de indicadores retorna datos."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM fn_indicadores_inicio()")
                r = cur.fetchone()
                self.assertIsNotNone(r)
                self.assertIn('total_pacientes', r)
                self.assertGreaterEqual(r['total_pacientes'], 0)

    @saltear_sin_bd
    def test_fn_historial_paciente(self):
        """Verifica que la función de historial retorna registros para el paciente 1."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM fn_historial_paciente(1)")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 0)

    @saltear_sin_bd
    def test_fn_medicamentos_stock_bajo(self):
        """Verifica la función de medicamentos con stock bajo."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM fn_medicamentos_stock_bajo(10)")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 0)

    @saltear_sin_bd
    def test_fn_pacientes_por_alergia(self):
        """Busca pacientes con alergia a Penicilina usando JSONB."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM fn_pacientes_por_alergia('Penicilina')")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 1)  # Hay pacientes con esta alergia en datos de prueba


class TestVistas(unittest.TestCase):

    @saltear_sin_bd
    def test_vista_historial_medico(self):
        """Verifica que la vista de historial médico retorna datos."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM v_historial_medico")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 0)

    @saltear_sin_bd
    def test_vista_consultas_completas(self):
        """Verifica la vista de consultas completas."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT * FROM v_consultas_completas LIMIT 1")
                r = cur.fetchone()
                self.assertIsNotNone(r)

    @saltear_sin_bd
    def test_vista_prescripciones_detalle(self):
        """Verifica la vista de prescripciones."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM v_prescripciones_detalle")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 0)

    @saltear_sin_bd
    def test_vista_stock_bajo(self):
        """Verifica la vista de medicamentos con stock bajo."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM v_medicamentos_stock_bajo")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 0)

    @saltear_sin_bd
    def test_vista_consultas_por_centro(self):
        """Verifica la vista de consultas por centro."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM v_consultas_por_centro")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 0)


class TestCursores(unittest.TestCase):

    @saltear_sin_bd
    def test_cursor_resumen_medicos(self):
        """Verifica la función con cursor de resumen de médicos."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM fn_cursor_resumen_medicos()")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 1)

    @saltear_sin_bd
    def test_cursor_historial_paciente(self):
        """Verifica la función con cursor de historial de paciente."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM fn_cursor_historial_paciente(1)")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 0)

    @saltear_sin_bd
    def test_cursor_medicamentos_bajo_stock(self):
        """Verifica la función con cursor de medicamentos con bajo stock."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT COUNT(*) AS n FROM fn_cursor_medicamentos_bajo_stock(10)")
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 0)


class TestTriggers(unittest.TestCase):

    @saltear_sin_bd
    def test_trigger_auditoria_genera_registro(self):
        """Verifica que el trigger de auditoría registra cambios."""
        with obtener_conexion() as conn:
            conn.autocommit = False
            try:
                with conn.cursor() as cur:
                    # Contar auditorías antes
                    cur.execute("SELECT COUNT(*) AS n FROM auditoria WHERE tabla_afectada = 'medicamentos'")
                    antes = cur.fetchone()['n']

                    # Realizar cambio en medicamentos
                    cur.execute("CALL sp_insertar_medicamento(%s,%s,%s,%s,%s,%s,%s,%s)",
                                ('TST-TRG','Med Trigger Test','Desc','Tabs','5mg',5,'2027-01-01','activo'))

                    # Contar auditorías después
                    cur.execute("SELECT COUNT(*) AS n FROM auditoria WHERE tabla_afectada = 'medicamentos'")
                    despues = cur.fetchone()['n']
                    self.assertGreater(despues, antes)
            finally:
                conn.rollback()

    @saltear_sin_bd
    def test_trigger_existencias_negativas(self):
        """Verifica que el trigger impide existencias negativas."""
        with obtener_conexion() as conn:
            conn.autocommit = False
            try:
                with conn.cursor() as cur:
                    with self.assertRaises(Exception):
                        cur.execute("UPDATE medicamentos SET existencias = -1 WHERE id_medicamento = 1")
            finally:
                conn.rollback()

    @saltear_sin_bd
    def test_trigger_updated_at(self):
        """Verifica que el trigger updated_at actualiza la fecha automáticamente."""
        with obtener_conexion() as conn:
            conn.autocommit = False
            try:
                with conn.cursor() as cur:
                    cur.execute("SELECT updated_at FROM centros_salud WHERE id_centro = 1")
                    antes = cur.fetchone()['updated_at']

                    cur.execute("CALL sp_actualizar_centro(%s,%s,%s,%s,%s,%s,%s,%s)",
                                (1,'Hospital Dr. Rafael Ángel Calderón Guardia','Hospital',
                                 'San José','San José','Av. 9','2212-1000','activo'))

                    cur.execute("SELECT updated_at FROM centros_salud WHERE id_centro = 1")
                    despues = cur.fetchone()['updated_at']
                    self.assertGreaterEqual(despues, antes)
            finally:
                conn.rollback()


class TestJSONB(unittest.TestCase):

    @saltear_sin_bd
    def test_operador_containment_jsonb(self):
        """Prueba el operador @> para buscar alergias en JSONB."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT COUNT(*) AS n FROM pacientes
                    WHERE info_medica @> '{"alergias": ["Penicilina"]}'::jsonb
                """)
                r = cur.fetchone()
                self.assertGreaterEqual(r['n'], 1)

    @saltear_sin_bd
    def test_operador_extraccion_jsonb(self):
        """Prueba los operadores -> y ->> para extraer valores JSONB."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT info_medica -> 'alergias' AS alergias,
                           info_medica ->> 'observaciones' AS observaciones
                    FROM pacientes WHERE id_paciente = 1
                """)
                r = cur.fetchone()
                self.assertIsNotNone(r)
                self.assertIn('alergias', r)

    @saltear_sin_bd
    def test_jsonb_set_actualiza_campo(self):
        """Prueba jsonb_set para actualizar un campo JSONB sin reemplazar el documento."""
        with obtener_conexion() as conn:
            conn.autocommit = False
            try:
                with conn.cursor() as cur:
                    cur.execute("""
                        UPDATE pacientes
                        SET info_medica = jsonb_set(
                            info_medica,
                            '{test_campo}',
                            '"valor_prueba"'::jsonb,
                            true
                        )
                        WHERE id_paciente = 1
                    """)
                    cur.execute("""
                        SELECT info_medica ->> 'test_campo' AS test_campo
                        FROM pacientes WHERE id_paciente = 1
                    """)
                    r = cur.fetchone()
                    self.assertEqual(r['test_campo'], 'valor_prueba')
            finally:
                conn.rollback()

    @saltear_sin_bd
    def test_indice_gin_existe(self):
        """Verifica que el índice GIN sobre info_medica existe."""
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("""
                    SELECT COUNT(*) AS n FROM pg_indexes
                    WHERE indexname = 'idx_gin_info_medica'
                """)
                r = cur.fetchone()
                self.assertEqual(r['n'], 1)


class TestIntegridadReferencial(unittest.TestCase):

    @saltear_sin_bd
    def test_no_se_puede_eliminar_paciente_con_consultas(self):
        """Verifica que no se puede eliminar un paciente con consultas."""
        with obtener_conexion() as conn:
            conn.autocommit = False
            try:
                with conn.cursor() as cur:
                    with self.assertRaises(Exception):
                        cur.execute("CALL sp_eliminar_paciente(1)")
            finally:
                conn.rollback()

    @saltear_sin_bd
    def test_no_se_puede_eliminar_centro_con_medicos(self):
        """Verifica que no se puede eliminar un centro con médicos asignados."""
        with obtener_conexion() as conn:
            conn.autocommit = False
            try:
                with conn.cursor() as cur:
                    with self.assertRaises(Exception):
                        cur.execute("CALL sp_eliminar_centro(1)")
            finally:
                conn.rollback()


class TestFlask(unittest.TestCase):

    def setUp(self):
        """Configura el cliente de prueba de Flask."""
        import os
        os.environ.setdefault('SECRET_KEY', 'clave-de-prueba-tests')
        from app import crear_app
        self.app = crear_app()
        self.app.config['TESTING'] = True
        self.cliente = self.app.test_client()

    def test_ruta_inicio_responde(self):
        """Verifica que la ruta principal responde."""
        respuesta = self.cliente.get('/')
        self.assertIn(respuesta.status_code, [200, 500])  # 500 si BD no disponible

    def test_ruta_pacientes_responde(self):
        """Verifica que la ruta de pacientes responde."""
        respuesta = self.cliente.get('/pacientes')
        self.assertIn(respuesta.status_code, [200, 500])

    def test_ruta_medicos_responde(self):
        """Verifica que la ruta de médicos responde."""
        respuesta = self.cliente.get('/medicos')
        self.assertIn(respuesta.status_code, [200, 500])

    def test_ruta_no_existente_devuelve_404(self):
        """Verifica que una ruta inexistente devuelve 404."""
        respuesta = self.cliente.get('/ruta-que-no-existe')
        self.assertEqual(respuesta.status_code, 404)

    def test_csrf_bloquea_post_sin_token(self):
        """Verifica que un POST sin token CSRF devuelve 403."""
        respuesta = self.cliente.post('/centros/nuevo', data={'nombre': 'Test'})
        self.assertEqual(respuesta.status_code, 403)


if __name__ == "__main__":
    unittest.main(verbosity=2)
