"""
app/__init__.py
Inicialización de la aplicación Flask.
"""

import os
import secrets
from flask import Flask
from dotenv import load_dotenv

load_dotenv()


def crear_app():
    """Fábrica de la aplicación Flask."""
    app = Flask(__name__, template_folder="templates", static_folder="static")

    # Clave secreta para sesiones y protección CSRF
    app.secret_key = os.getenv("SECRET_KEY", secrets.token_hex(32))

    # Registrar las rutas
    from .rutas import rutas_bp
    app.register_blueprint(rutas_bp)

    return app
