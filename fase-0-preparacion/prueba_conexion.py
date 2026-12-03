"""Prueba de conexión a PostgreSQL desde Python.

Lee las credenciales desde el archivo .env (que nunca se sube a GitHub),
se conecta a la base `practica` y muestra el contenido de la tabla `prueba`.
"""

import os

import psycopg
from dotenv import load_dotenv

load_dotenv()

conexion = psycopg.connect(
    host=os.getenv("PG_HOST", "localhost"),
    port=os.getenv("PG_PORT", "5432"),
    dbname=os.getenv("PG_DB", "practica"),
    user=os.getenv("PG_USER", "postgres"),
    password=os.getenv("PG_PASSWORD"),
)

with conexion:
    with conexion.cursor() as cursor:
        cursor.execute("SELECT version();")
        print("Conectado a:", cursor.fetchone()[0])

        cursor.execute("SELECT id, herramienta, instalada FROM prueba ORDER BY id;")
        print("\nContenido de la tabla prueba:")
        for id_, herramienta, instalada in cursor.fetchall():
            estado = "sí" if instalada else "no"
            print(f"  {id_}. {herramienta} (instalada: {estado})")
