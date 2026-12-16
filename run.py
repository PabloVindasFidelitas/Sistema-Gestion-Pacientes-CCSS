"""
run.py
Sistema de Gestión de Pacientes - CCSS
Punto de entrada para ejecutar la aplicación Flask.

Ejecutar con:
    .\.venv\Scripts\python.exe run.py
"""

from app import crear_app

app = crear_app()

if __name__ == "__main__":
    app.run(
        host="127.0.0.1",
        port=5000,
        debug=True
    )
