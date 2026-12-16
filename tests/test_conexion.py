"""
tests/test_conexion.py
Prueba de conexión a la base de datos PostgreSQL.
"""

import unittest
import os
import sys

# Agregar el directorio raíz al path para importar módulos del proyecto
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from dotenv import load_dotenv
load_dotenv()


class TestConexion(unittest.TestCase):

    def test_importar_modulo_conexion(self):
        """Verifica que el módulo de conexión se puede importar."""
        from app.conexion import obtener_conexion
        self.assertTrue(callable(obtener_conexion))

    def test_conexion_exitosa(self):
        """Verifica que se puede establecer una conexión con PostgreSQL."""
        from app.conexion import obtener_conexion
        try:
            with obtener_conexion() as conn:
                self.assertFalse(conn.closed)
        except Exception as e:
            self.fail(f"No se pudo conectar: {e}")

    def test_consulta_basica(self):
        """Ejecuta una consulta básica y verifica el resultado."""
        from app.conexion import obtener_conexion
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1 AS valor")
                fila = cur.fetchone()
                self.assertEqual(fila["valor"], 1)

    def test_usuario_y_base_de_datos(self):
        """Verifica que el usuario y la base de datos corresponden a la configuración."""
        from app.conexion import obtener_conexion
        db_name = os.getenv("DB_NAME", "ccss_db")
        db_user = os.getenv("DB_USER", "ccss_user")
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT current_user, current_database()")
                fila = cur.fetchone()
                self.assertEqual(fila["current_user"], db_user)
                self.assertEqual(fila["current_database"], db_name)

    def test_variables_entorno_configuradas(self):
        """Verifica que las variables de entorno necesarias están definidas."""
        self.assertIsNotNone(os.getenv("DB_HOST"), "DB_HOST no configurada")
        self.assertIsNotNone(os.getenv("DB_PORT"), "DB_PORT no configurada")
        self.assertIsNotNone(os.getenv("DB_NAME"), "DB_NAME no configurada")
        self.assertIsNotNone(os.getenv("DB_USER"), "DB_USER no configurada")
        self.assertIsNotNone(os.getenv("DB_PASSWORD"), "DB_PASSWORD no configurada")


if __name__ == "__main__":
    unittest.main()
