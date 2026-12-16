# Módulo de conexión a PostgreSQL
# Utiliza Psycopg 3 y variables de entorno mediante python-dotenv

import psycopg
from psycopg.rows import dict_row
from dotenv import load_dotenv
import os

# Cargar variables de entorno desde el archivo .env
load_dotenv()

# Parámetros de conexión leídos desde variables de entorno
DB_HOST = os.getenv("DB_HOST", "127.0.0.1")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME", "ccss_db")
DB_USER = os.getenv("DB_USER", "ccss_user")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")


def obtener_conexion():
    """
    Abre y retorna una conexión a la base de datos PostgreSQL.
    Lanza una excepción si no es posible conectarse.
    Utiliza dict_row para que las filas se devuelvan como diccionarios.
    """
    try:
        conexion = psycopg.connect(
            host=DB_HOST,
            port=DB_PORT,
            dbname=DB_NAME,
            user=DB_USER,
            password=DB_PASSWORD,
            row_factory=dict_row
        )
        return conexion
    except psycopg.OperationalError as e:
        raise RuntimeError(f"No se pudo conectar a la base de datos: {e}")


def verificar_conexion():
    """
    Verifica la conexión e imprime información sobre la base de datos activa.
    Útil para pruebas y diagnóstico.
    """
    try:
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT current_user, current_database(), version()")
                fila = cur.fetchone()
                print("=== Conexión exitosa a PostgreSQL ===")
                print(f"  Usuario     : {fila['current_user']}")
                print(f"  Base de datos: {fila['current_database']}")
                print(f"  Versión     : {fila['version']}")
                return True
    except Exception as e:
        print(f"Error de conexión: {e}")
        return False


if __name__ == "__main__":
    verificar_conexion()
