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

### Día 1 · 3 de diciembre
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

### Día 2 · 4 de diciembre
**Lo que aprendí:**
- Ramas y merge con Learn Git Branching (niveles 1 a 3 de la introducción).
- Reescribí `prueba_conexion.py` desde cero en la rama `reescribir-conexion`: conexión con `with` (context manager), cursor, `fetchone`/`fetchall`, f-strings y comentarios.
- Abrí mi primer pull request, lo corregí con un segundo commit en la misma rama (estilo PEP 8) y lo fusioné a `main` con `gh pr merge`.
- Levanté PostgreSQL 17 en un contenedor de Docker en el puerto 5433 (con volumen para los datos) y lo conecté desde DBeaver y con `docker exec`.

**Lo que más me costó y cómo lo resolví:**
- Las llaves de los f-strings: cada variable va en su propio `{}` y el texto fijo va afuera.
- En el `docker run` usé `-p` en lugar de `-e` para `POSTGRES_DB`: `-e` es para variables de entorno y `-p` solo para puertos.
- La descarga de la imagen falló por DNS (`no such host`); se resolvió reintentando con `docker pull`.

### Días 3 y 4 · 5 y 6 de diciembre
**Lo que aprendí:**
- Creé el README de perfil de GitHub (repositorio especial `NicolasOyu/NicolasOyu`), clonándolo con `gh repo create --clone`.
- La diferencia entre crear un repo local y subirlo (`git init` + `--source . --push`) o crearlo en GitHub y clonarlo (`--clone`), y por qué un repo debe nacer en un solo lugar (`unrelated histories`).
- Qué es el *upstream* de una rama y por qué `git push -u origin main` es necesario la primera vez.
- Completé el perfil de LinkedIn: titular, Acerca de, educación, experiencia, certificaciones (AWS, SAS y Scrum Master), aptitudes y enlace a GitHub.

**Lo que más me costó y cómo lo resolví:**
- El primer `git push` del repo de perfil falló con `no upstream branch`: se resolvió con `git push -u origin main`.

## ✅ Fase 0 completada · 6 de diciembre de 2026
Entorno listo (Git, GitHub, PostgreSQL, DBeaver, Docker y Python), primer pull request fusionado, perfil de GitHub y LinkedIn completos. Queda pendiente la primera publicación en LinkedIn, a la espera de más conexiones.

**Lo que sigue:**
- Fase 1 · Analista de Datos / BI: empezar con el bloque 1.1, SQL de la base a avanzado.
