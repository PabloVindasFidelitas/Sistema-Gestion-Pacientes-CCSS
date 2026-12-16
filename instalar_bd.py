"""
instalar_bd.py
Sistema de Gestión de Pacientes - CCSS
Instalador automático de la base de datos.

Ejecutar con:
    .venv\\Scripts\\python.exe instalar_bd.py
"""

import os
import sys
import psycopg
from dotenv import load_dotenv

# Forzar UTF-8 en la salida de la consola (Windows)
if sys.stdout.encoding != 'utf-8':
    sys.stdout.reconfigure(encoding='utf-8', errors='replace')

load_dotenv()

DB_HOST     = os.getenv("DB_HOST", "127.0.0.1")
DB_PORT     = os.getenv("DB_PORT", "5432")
DB_NAME     = os.getenv("DB_NAME", "ccss_db")
DB_USER     = os.getenv("DB_USER", "ccss_user")
DB_PASSWORD = os.getenv("DB_PASSWORD", "")

SCRIPTS = [
    ("01_tablas.sql",        "Creación de tablas e índices"),
    ("02_procedimientos.sql","Procedimientos almacenados"),
    ("03_funciones.sql",     "Funciones PL/pgSQL"),
    ("04_vistas.sql",        "Vistas"),
    ("05_cursores.sql",      "Cursores"),
    ("06_triggers.sql",      "Triggers y funciones de auditoría"),
    ("07_datos_prueba.sql",  "Datos de prueba"),
]

VERDE   = ""
ROJO    = ""
AMARILLO = ""
RESET   = ""
NEGRITA = ""


def separador():
    print("-" * 60)


def ejecutar_script(conexion, ruta_script, descripcion):
    """Lee y ejecuta un archivo SQL completo dentro de una transacción."""
    print(f"\n{AMARILLO}▶ Ejecutando: {descripcion}{RESET}")
    print(f"  Archivo: {ruta_script}")

    if not os.path.exists(ruta_script):
        print(f"  {ROJO}✗ Archivo no encontrado: {ruta_script}{RESET}")
        return False

    with open(ruta_script, "r", encoding="utf-8") as f:
        sql = f.read()

    try:
        with conexion.cursor() as cur:
            cur.execute(sql)
        conexion.commit()
        print(f"  [OK] Completado exitosamente.")
        return True
    except Exception as e:
        conexion.rollback()
        print(f"  [ERROR] Error al ejecutar {os.path.basename(ruta_script)}:")
        print(f"  {e}")
        return False


def main():
    separador()
    print(f"{NEGRITA}Sistema de Gestión de Pacientes - CCSS{RESET}")
    print(f"{NEGRITA}Instalador de Base de Datos{RESET}")
    separador()
    print(f"  Host     : {DB_HOST}:{DB_PORT}")
    print(f"  Base     : {DB_NAME}")
    print(f"  Usuario  : {DB_USER}")
    separador()

    # Verificar que el archivo .env existe
    if not os.path.exists(".env"):
        print(f"{ROJO}Error: No se encontró el archivo .env{RESET}")
        print("Copia .env.example a .env y configura la contraseña.")
        sys.exit(1)

    # Verificar que la contraseña está configurada
    if not DB_PASSWORD:
        print(f"{ROJO}Error: DB_PASSWORD no está configurada en .env{RESET}")
        sys.exit(1)

    # Intentar conectar
    print("\nVerificando conexión a PostgreSQL...")
    try:
        conn = psycopg.connect(
            host=DB_HOST, port=DB_PORT, dbname=DB_NAME,
            user=DB_USER, password=DB_PASSWORD,
            autocommit=False
        )
        print(f"[OK] Conexion exitosa.")
    except Exception as e:
        print(f"[ERROR] No se pudo conectar a PostgreSQL:")
        print(f"  {e}")
        print("\nVerifique que:")
        print("  - PostgreSQL esté en ejecución")
        print("  - La contraseña en .env sea correcta")
        print("  - El usuario y base de datos existan")
        sys.exit(1)

    # Ejecutar scripts en orden
    directorio_db = os.path.join(os.path.dirname(__file__), "database")
    exitosos = 0
    fallidos  = 0

    for archivo, descripcion in SCRIPTS:
        ruta = os.path.join(directorio_db, archivo)
        ok = ejecutar_script(conn, ruta, descripcion)
        if ok:
            exitosos += 1
        else:
            fallidos += 1
            respuesta = input("\n  Desea continuar con el siguiente script? (s/n): ").strip().lower()
            if respuesta != 's':
                print(f"\nInstalacion interrumpida por el usuario.")
                conn.close()
                sys.exit(1)

    conn.close()

    # Resumen final
    separador()
    print(f"\n{NEGRITA}Resumen de instalación:{RESET}")
    print(f"  [OK] Scripts exitosos : {exitosos}")
    if fallidos:
        print(f"  [ERROR] Scripts fallidos : {fallidos}")
    else:
        print(f"  Scripts fallidos  : {fallidos}")

    if fallidos == 0:
        print(f"\n[OK] Instalacion completada exitosamente!")
        print(f"\nAhora puede iniciar la aplicación con:")
        print(f"  .venv\\Scripts\\python.exe run.py")
    else:
        print(f"\nInstalacion completada con errores. Revise los mensajes anteriores.")
    separador()


if __name__ == "__main__":
    main()
