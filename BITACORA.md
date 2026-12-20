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

---

## Semana 2 · 7 – 13 de diciembre de 2026
**Fase / bloque:** Fase 1 · Bloque 1.1, SQL de la base a avanzado
**Horas dedicadas:**

### Días 1 a 3 · 7 a 10 de diciembre
**Lo que aprendí:**
- Repasé `SELECT`, `WHERE`, `ORDER BY`, `LIMIT`/`OFFSET`, `DISTINCT`, `LIKE` e `IN` con las lecciones 1 a 5 de SQLBolt.
- Cargué la base de PostgreSQL Exercises (club deportivo, esquema `cd`) en mi PostgreSQL de Docker con `Invoke-WebRequest`, `docker cp` y `psql -f`.
- Qué es un esquema, la jerarquía servidor → base de datos → esquema → tabla, y el `search_path`.
- Resolví los 12 ejercicios de la sección Basic: `CASE`, `UNION`, funciones de agregación (`MAX`) y subconsultas.
- Pasé por una revisión de código real en el PR #2: corregí en la misma rama, con varios commits, hasta que se aprobó.

**Lo que más me costó y cómo lo resolví:**
- Los bordes de las condiciones: "more than" es `>` y no `>=`; con fechas tipo `timestamp`, "desde el 1 de septiembre" es `>= '2012-09-01'`.
- Los textos entre comillas distinguen mayúsculas: `'Cheap'` no es igual a `'cheap'`. Hay que respetar los valores exactos que pide el requerimiento.
- Los comentarios deben describir lo que el código realmente hace, y los mensajes de commit lo que el commit realmente cambia.
- `mkdir` crea carpetas, no archivos: para crear un archivo se usa `New-Item`.

**Lo que sigue:**
- PostgreSQL Exercises: secciones Joins and Subqueries y Modifying data.
- SQLBolt: lecciones de JOINs (6 a 8).

### Días 4 a 6 · 11 a 13 de diciembre
**Lo que aprendí:**
- Terminé las lecciones de JOINs de SQLBolt (6 a 8): `INNER`, `LEFT`, `RIGHT` y `FULL JOIN`, y cómo aparecen los `NULL` cuando una fila no tiene pareja.
- Empecé la sección Joins and Subqueries de PostgreSQL Exercises: JOIN de dos y tres tablas, self join (unir `cd.members` consigo misma) y `CONCAT` para juntar nombre y apellido en una columna.

**Lo que más me costó y cómo lo resolví:**
- Mis errores fueron de lectura del enunciado, no de sintaxis: qué columnas pide, qué tabla debe quedar completa y qué filtro aplicar. Antes de escribir, respondo esas preguntas.
- La condición de nulo es `IS NULL` / `IS NOT NULL`; un `LEFT JOIN` filtrado con `IS NOT NULL` en la tabla de la derecha equivale a un `INNER JOIN`.
- El orden de los lados en `ON` no cambia nada. Los repetidos vienen de relaciones uno a muchos (un miembro con varias reservas), no de un producto cartesiano; `DISTINCT` los limpia cuando sé por qué aparecen.

## Semana 3 · 14 – 20 de diciembre de 2026
**Fase / bloque:** Fase 1 · Bloque 1.1, SQL de la base a avanzado
**Horas dedicadas:**

### Días 1 y 2 · 14 y 15 de diciembre
**Lo que aprendí:**
- Cerré la sección Joins and Subqueries (8 ejercicios) y la integré con el PR #3.
- Subconsultas en tres lugares: en el `WHERE` (un valor o una lista con `IN` / `NOT IN`), en el `SELECT` (un valor por fila) y en el `FROM` (tabla derivada con alias obligatorio).
- Subconsulta correlacionada: usa una columna de la consulta de afuera y se ejecuta una vez por cada fila.

**Lo que más me costó y cómo lo resolví:**
- Los ejercicios 6 a 8 de Joins, que mezclan `CASE` con subconsultas. En el 6 y el 7 tuve que ver la solución, así que hice una sesión de refuerzo: 8 ejercicios extra de subconsultas sobre el esquema `cd` y volví a resolver el 6, el 7 y el 8 desde cero, sin mirar.
- Para revisar una subconsulta, la ejecuto primero sola y compruebo que devuelve lo que espero.

**Lo que sigue:**
- ~~PostgreSQL Exercises: sección Modifying data.~~ Hecho el 16 de diciembre.

### Día 3 · 16 de diciembre
**Lo que aprendí:**
- Resolví y comprobé los ejercicios directamente en pgexercises.com, sin tocar mi base local.
- Transacciones (teoría): `BEGIN` abre un bloque de cambios, `COMMIT` lo guarda y `ROLLBACK` lo deshace. Cómo copiar una base con `CREATE DATABASE ... TEMPLATE` para tener respaldo.
- Resolví los 9 ejercicios de Modifying data (PR #4): `INSERT` con `VALUES` y con `SELECT`, `UPDATE` con subconsultas en el `SET` y `DELETE` con `NOT IN`.

**Lo que más me costó y cómo lo resolví:**
- El ejercicio 3: generar el `facid` como `max(facid) + 1`. Se resuelve con `INSERT ... SELECT` en lugar de `VALUES`.
- Antes de un `UPDATE` o `DELETE`, ejecuto un `SELECT` con el mismo `WHERE` para ver qué filas voy a tocar. Un `UPDATE` o `DELETE` sin `WHERE` afecta a toda la tabla.
- `NOT IN` con una subconsulta que devuelva `NULL` no devuelve filas; `NOT EXISTS` evita esa trampa.

**Lo que sigue:**
- Practicar en DBeaver: crear la copia de seguridad, usar *Manual Commit* y repetir los ejercicios de modificación con transacciones.
- PostgreSQL Exercises: sección Aggregation (`COUNT`, `SUM`, `GROUP BY`, `HAVING`).

### Días 4 y 5 · 17 y 20 de diciembre
**Lo que aprendí:**
- DBeaver: creé `exercises_backup` (respaldo que no se toca) y `exercises_pruebas` (para experimentar) con `CREATE DATABASE ... TEMPLATE`, y activé "Mostrar todas las bases de datos" en la conexión.
- Probé el modo *Manual Commit*: un `INSERT` y dos `DELETE` deshechos con Rollback. Vi en vivo que, si borro todas las reservas primero, `NOT IN` con una lista vacía borra a todos los miembros.
- Decidí empezar el proyecto de Olist al terminar SQL e ir avanzándolo con cada bloque de la fase 1.
- Resolví los 22 ejercicios de Aggregation (PR #5): `COUNT`, `SUM`, `MIN`, `GROUP BY`, `HAVING`, `ROLLUP`, funciones de ventana (`COUNT(*) OVER`, `ROW_NUMBER`, `RANK`, `NTILE`) y `generate_series`. Escribí una guía de herramientas (`04_aggregation_guia.md`) para consultarla después.

**Lo que más me costó y cómo lo resolví:**
- Las funciones de ventana. La clave es el orden en que PostgreSQL ejecuta una consulta: `FROM` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` (agregaciones y luego ventanas) → `ORDER BY` → `LIMIT`. Por eso un `RANK()` no se filtra en el `WHERE`: va en una subconsulta.
- El `ORDER BY` de una ventana va dentro del `OVER`; el `ORDER BY` final solo ordena el resultado.
- `LIMIT` ignora los empates: para "el top 3 con empates" se usa `RANK()` y `WHERE rank <= 3`.
- Claude corrigió los ejercicios 6, 10, 12, 16, 17 y 19, y en el 20, el 21 y el 22 me apoyé en la solución de la página. Son los primeros que repaso con la guía.

**Lo que sigue:**
- DataLemur: problemas de SQL tipo entrevista (CTEs y window functions).
- Al terminar SQL: crear el repositorio `olist-entregas-analisis` y cargar las tablas en PostgreSQL.
