"""
Prueba de conexión a PostgreSQL desde Python.
Abre una conexión con la base de datos `practica`, muestra la versión
del servidor y lista el contenido de la tabla `prueba`.
"""
import os

import psycopg
from dotenv import load_dotenv

# Carga las credenciales del archivo .env como variables de entorno.
# Así la contraseña nunca queda escrita en el código ni se sube a GitHub.
load_dotenv()

# El bloque "with" cierra la conexión automáticamente al terminar,
# incluso si ocurre un error en el medio.
with psycopg.connect(
    host=os.getenv("PG_HOST"),
    port=os.getenv("PG_PORT"),
    dbname=os.getenv("PG_DB"),
    user=os.getenv("PG_USER"),
    password=os.getenv("PG_PASSWORD"),
) as conexion:
    # El cursor es el objeto que envía las consultas y recibe los resultados.
    with conexion.cursor() as cursor:
        cursor.execute("SELECT version();")
        version = cursor.fetchone()  # fetchone devuelve una tupla de una fila
        print("Conectado a:", version[0])

        # Sin ORDER BY, PostgreSQL no garantiza el orden de las filas.
        cursor.execute("SELECT id, herramienta, instalada FROM prueba ORDER BY id;")
        filas = cursor.fetchall()  # lista de tuplas: (id, herramienta, instalada)

        for fila in filas:
            # Convierte el booleano en "Sí"/"No" para mostrarlo legible.
            print(f"{fila[0]}. {fila[1]} (instalada: {'Sí' if fila[2] else 'No'})")