# Sistema de Gestión de Pacientes - CCSS
Proyecto académico — Bases de Datos NoSQL

---

## Requisitos
- Python 3.12, PostgreSQL 16, entorno virtual `.venv` ya instalado.

## Configuración
Copiar `.env.example` a `.env` y poner la contraseña:
```
DB_PASSWORD=tu_contraseña
```

## Instalar la base de datos
```powershell
.\.venv\Scripts\python.exe instalar_bd.py
```

## Iniciar la aplicación
```powershell
.\.venv\Scripts\python.exe run.py
```
Abrir: **http://127.0.0.1:5000**

## Ejecutar pruebas
```powershell
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```
