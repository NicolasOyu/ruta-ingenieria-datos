# Bitácora

Registro semanal de lo que aprendo. La entrada más reciente va arriba.

Plantilla para cada semana:

```
## Semana N · fecha de inicio – fecha de fin
**Fase / bloque:**
**Horas dedicadas:**
**Lo que aprendí:**
-
**Lo que más me costó y cómo lo resolví:**
-
**Lo que sigue:**
-
```

---

## Semana 1 · 3 – 9 de diciembre de 2026
**Fase / bloque:** Fase 0 · Preparación
**Horas dedicadas:**
**Lo que aprendí:**
- Revisé mi entorno: VS Code, Python 3.13, Git 2.50, PostgreSQL 16 y Docker ya estaban instalados.
- Agregué `psql` a la terminal de Windows.
- Conecté Git con GitHub usando GitHub CLI (`gh auth login`).
- Actualicé mi perfil de GitHub y creé este repositorio.
- Creé la base `practica` y la tabla `prueba` en PostgreSQL desde DBeaver.
- Me conecté a PostgreSQL desde Python con `psycopg`, en un entorno virtual y con las credenciales en un archivo `.env` que no se sube a GitHub.

**Lo que más me costó y cómo lo resolví:**
- No recordaba la contraseña de PostgreSQL: la restablecí cambiando temporalmente `pg_hba.conf` a `trust`, usando `\password` y restaurando la configuración original.
- La base nueva no aparecía en DBeaver: había que activar *Show all databases* en la pestaña Main de la conexión.

**Lo que sigue:**
- Practicar ramas y pull requests con Learn Git Branching.
- Correr PostgreSQL en un contenedor de Docker.
- Completar el perfil de LinkedIn y hacer la primera publicación.
