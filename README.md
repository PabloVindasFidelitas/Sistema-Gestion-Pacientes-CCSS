# Sistema de Gestión de Pacientes - CCSS
Proyecto académico — Bases de Datos NoSQL | Python + Flask + PostgreSQL

---

## ¿Por qué cuenta como NoSQL?

Este proyecto implementa un **modelo híbrido** usando PostgreSQL con JSONB, que es el enfoque que usan empresas como Instagram, Uber y GitLab en producción. No es una base de datos puramente relacional ni puramente documental — es lo mejor de ambos mundos.

### Campos JSONB implementados

| Tabla | Campo | Contenido del documento |
|---|---|---|
| `pacientes` | `info_medica` | Alergias, antecedentes, medicación actual, observaciones |
| `consultas` | `signos_vitales` | Presión arterial, temperatura, frecuencia cardíaca, peso, talla, saturación O₂ |
| `laboratorios` | `resultados` | Parámetros con valor, unidad y rango de referencia |

### ¿Por qué JSONB y no columnas normales?

- **`info_medica`**: cada paciente tiene alergias y antecedentes distintos. No tiene sentido crear 50 columnas opcionales cuando la mayoría estarían vacías.
- **`signos_vitales`**: no siempre se toman todos los signos. Con JSONB se guarda solo lo que se midió, sin NULLs en todas partes.
- **`resultados`**: un hemograma tiene 15 parámetros, una espirometría tiene 4 completamente distintos. Imposible modelar con columnas fijas.

### Operaciones NoSQL que se demuestran

```sql
-- Buscar pacientes con alergia a Penicilina (operador de contención @>)
SELECT nombre, apellidos FROM pacientes
WHERE info_medica @> '{"alergias": ["Penicilina"]}';

-- Extraer un atributo del documento (operador ->>)
SELECT signos_vitales->>'presion_arterial' FROM consultas WHERE id_consulta = 1;

-- Actualizar un campo dentro del documento sin tocar el resto (jsonb_set)
UPDATE pacientes
SET info_medica = jsonb_set(info_medica, '{observaciones}', '"actualizado"', true)
WHERE cedula = '1-0100-0001';

-- Índice GIN para búsquedas rápidas dentro de documentos
CREATE INDEX idx_gin_info_medica ON pacientes USING GIN (info_medica);
```

### Diferencia relacional vs documental en este proyecto

| Aspecto | Tablas relacionales | Campos JSONB |
|---|---|---|
| Ejemplo | `medicos`, `centros_salud` | `info_medica`, `signos_vitales` |
| Estructura | Fija, con esquema | Flexible, varía por registro |
| Búsqueda | JOIN + WHERE | Operadores `@>`, `->>`, `->` |
| Índice | B-tree | GIN |
| Cuándo usarlo | Datos que siempre tienen la misma forma | Datos que varían entre registros |

---

## Instalación rápida

```powershell
# 1. Copiar y configurar el .env
copy .env.example .env
# Editar .env → DB_PASSWORD=tu_contraseña

# 2. Instalar base de datos
.\.venv\Scripts\python.exe instalar_bd.py

# 3. Iniciar la aplicación
.\.venv\Scripts\python.exe run.py
```

Abrir: **http://127.0.0.1:5000**

## Pruebas

```powershell
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```

42 pruebas — 42 exitosas, incluidas pruebas específicas de operaciones JSONB.
