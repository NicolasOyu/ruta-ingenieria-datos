# Guía de la sección Aggregation

Qué hace cada herramienta que usé en [04_aggregation.sql](04_aggregation.sql) y en qué ejercicio aparece. Base: esquema `cd` de PostgreSQL Exercises (`members`, `facilities`, `bookings`).

## 1. El orden en que PostgreSQL ejecuta una consulta

Casi todas las dudas de esta sección se resuelven con este orden. SQL **no** se ejecuta en el orden en que se escribe:

| Paso | Cláusula | Qué hace |
| --- | --- | --- |
| 1 | `FROM` / `JOIN` | Arma la tabla de trabajo uniendo las tablas |
| 2 | `WHERE` | Filtra **filas** individuales |
| 3 | `GROUP BY` | Junta las filas en grupos |
| 4 | `HAVING` | Filtra **grupos** completos |
| 5 | `SELECT` | Calcula las columnas: primero las agregaciones, después las funciones de ventana (`OVER`) |
| 6 | `ORDER BY` | Ordena el resultado final |
| 7 | `LIMIT` | Corta el resultado |

Tres consecuencias que aparecen en los ejercicios:

- En el `WHERE` no se puede usar `SUM()` ni `COUNT()`, porque los grupos todavía no existen. Para filtrar por un total se usa `HAVING` (ejercicios 8 y 10).
- Una función de ventana (`RANK() OVER ...`) se calcula después del `WHERE` y del `HAVING`, así que tampoco se puede filtrar en ellos. Hay que calcularla en una subconsulta y filtrar afuera (ejercicio 17).
- `ORDER BY` es lo único que garantiza el orden del resultado. Sin él, PostgreSQL devuelve las filas en el orden que le resulte más cómodo, aunque a veces parezcan ordenadas.

## 2. Funciones de agregación

Toman muchas filas y devuelven **un** valor. Sin `GROUP BY` resumen toda la tabla; con `GROUP BY`, un valor por grupo.

| Función | Qué devuelve | Ejercicios |
| --- | --- | --- |
| `COUNT(*)` | Cuántas filas hay | 1, 2, 3, 7 |
| `SUM(col)` | La suma de una columna numérica | 4, 5, 6, 8–13, 17–19 |
| `MIN(col)` / `MAX(col)` | El valor más pequeño / más grande (también fechas) | 14 |

- **Ejercicio 1:** `SELECT COUNT(*) FROM cd.facilities;` cuenta todas las instalaciones: una sola fila con un número.
- **Ejercicio 2:** el `WHERE guestcost >= 10` filtra primero las filas y después `COUNT(*)` cuenta solo las que quedaron.
- **Ejercicio 14:** `MIN(B.starttime)` devuelve, para cada miembro, la fecha más temprana de sus reservas, es decir, su primera reserva desde el 1 de septiembre.

## 3. `GROUP BY`: resumir por grupos

`GROUP BY col` junta las filas que tienen el mismo valor en `col`, y cada función de agregación se calcula dentro de cada grupo.

**Regla de oro:** toda columna del `SELECT` que no esté dentro de una función de agregación tiene que estar en el `GROUP BY`.

- **Ejercicio 3:** `GROUP BY recommendedby` forma un grupo por cada miembro que recomendó, y `count(*)` cuenta cuántas recomendaciones hizo. El `WHERE recommendedby IS NOT NULL` quita antes a quienes nadie recomendó; si no, saldría un grupo `NULL`.
- **Ejercicio 4:** `GROUP BY facid` + `SUM(slots)` da el total de slots reservados por instalación.
- **Ejercicio 6:** se agrupa por **dos** columnas (`facid` y el mes): un grupo por cada combinación instalación–mes.
- **Ejercicio 13:** se agrupa por `facs.facid, facs.name` porque las dos columnas están en el `SELECT` fuera de una agregación.
- **Ejercicio 18:** se agrupa por `A.memid, A.firstname, A.surname`. Incluir `memid` evita juntar a dos personas que se llamen igual.

## 4. `WHERE` frente a `HAVING`

| | `WHERE` | `HAVING` |
| --- | --- | --- |
| Filtra | Filas, antes de agrupar | Grupos, después de agrupar |
| Puede usar `SUM`, `COUNT`… | No | Sí |
| Ejemplo | Ejercicio 5: solo reservas de septiembre | Ejercicio 8: solo instalaciones con más de 1000 slots |

- **Ejercicio 5:** `WHERE starttime >= DATE '2012-09-01' AND starttime < DATE '2012-10-01'` deja solo las reservas de septiembre y después se suma por instalación. El rango con `>=` y `<` toma el mes completo sin depender de la hora.
- **Ejercicio 8:** `HAVING SUM(slots) > 1000` descarta los grupos cuyo total no pasa de 1000.
- **Ejercicio 10:** el `HAVING` repite toda la expresión del ingreso, porque el alias `revenue` del `SELECT` todavía no existe cuando se ejecuta el `HAVING`. Para no repetirla, se puede calcular el ingreso en una subconsulta y filtrar afuera con `WHERE revenue < 1000`, como en el ejercicio 8 de Joins.

## 5. `CASE` dentro de una agregación

`CASE` elige un valor fila por fila; `SUM` suma lo que el `CASE` eligió.

- **Ejercicios 9, 10 y 19:** `SUM(slots * CASE WHEN memid = 0 THEN guestcost ELSE membercost END)`. Para cada reserva, el `CASE` toma el precio de invitado (memid 0) o de miembro, lo multiplica por los slots, y `SUM` suma todas las reservas de la instalación. Es el mismo cálculo del costo de los ejercicios 6 y 8 de Joins, pero ahora acumulado por grupo.

## 6. Funciones para fechas y números

| Herramienta | Qué hace | Ejercicios |
| --- | --- | --- |
| `EXTRACT(MONTH FROM fecha)` | Saca una parte de una fecha (mes, año, día) como número | 6, 12 |
| `DATE '2012-09-01'` | Escribe un valor de tipo fecha | 5 |
| `ROUND(valor, n)` | Redondea a `n` decimales; con `n` negativo, a decenas, centenas… | 13, 18 |

- **Ejercicios 6 y 12:** `EXTRACT(MONTH FROM starttime)` convierte la fecha y hora de la reserva en un número del 1 al 12 para agrupar por mes, y `EXTRACT(YEAR FROM starttime) = 2012` filtra el año.
- **Ejercicio 13:** cada slot es media hora, así que `SUM(slots) * 0.5` da horas, y `ROUND(..., 2)` deja dos decimales.
- **Ejercicio 18:** `ROUND(SUM(slots) * 0.5, -1)` redondea las horas a la decena más cercana (por ejemplo, 147 → 150).

## 7. Subtotales con `ROLLUP`

`GROUP BY ROLLUP(a, b)` calcula los grupos normales (a, b) y además agrega filas de subtotal: una por cada `a` (con `b` en `NULL`) y una fila de total general (todo en `NULL`).

- **Ejercicio 12:** `GROUP BY ROLLUP(facid, EXTRACT(MONTH FROM starttime))` devuelve los slots de cada instalación por mes, el total del año de cada instalación (fila con mes `NULL`) y el total de todas (fila con `facid` y mes en `NULL`).

## 8. `ORDER BY` y `LIMIT`

- `ORDER BY col DESC` ordena de mayor a menor; con varias columnas, desempata con la siguiente.
- `LIMIT n` deja solo las primeras `n` filas. **Solo tiene sentido después de un `ORDER BY`.**
- **Ejercicio 11:** `ORDER BY sum(slots) DESC LIMIT 1` deja la instalación con más slots. Si dos instalaciones empataran, `LIMIT 1` mostraría solo una: por eso existe el ejercicio 17.

## 9. Subconsultas en el `FROM`

Una subconsulta en el `FROM` es una tabla temporal: primero se calcula y después la consulta de afuera la lee como si fuera una tabla.

- **Ejercicio 7:** la subconsulta devuelve una fila por cada miembro con reservas y la consulta de afuera las cuenta. Otra forma más directa es `SELECT COUNT(DISTINCT memid) FROM cd.bookings;`, que cuenta los `memid` distintos sin agrupar.
- **Ejercicio 17:** la subconsulta calcula el total y el `rank()` de cada instalación; afuera, `WHERE rank = 1` filtra. Es la forma de filtrar por una función de ventana (ver la sección 1).

## 10. Funciones de ventana (`OVER`)

Una agregación normal **colapsa** las filas: de muchas filas sale una por grupo. Una función de ventana **no colapsa**: calcula un valor mirando otras filas y lo pone al lado de **cada** fila.

```sql
función() OVER (PARTITION BY ... ORDER BY ...)
```

- `OVER ()` vacío: la "ventana" es todo el resultado.
- `ORDER BY` dentro del `OVER`: define en qué orden se numeran o se rankean las filas. Es independiente del `ORDER BY` final de la consulta.
- `PARTITION BY` (no se usó aquí): reinicia el cálculo por grupo, como un `GROUP BY` que no colapsa.

| Función | Qué hace | Ejercicios |
| --- | --- | --- |
| `COUNT(*) OVER ()` | Pone el total de filas en cada fila | 15 |
| `ROW_NUMBER() OVER (ORDER BY ...)` | Numera las filas 1, 2, 3… sin repetir | 16 |
| `RANK() OVER (ORDER BY ...)` | Posición en un ranking; los empates comparten puesto y se salta el siguiente (1, 1, 3) | 17, 18, 19 |
| `NTILE(n) OVER (ORDER BY ...)` | Reparte las filas ordenadas en `n` grupos del mismo tamaño (1, 2, …, n) | 20 |

- **Ejercicio 15:** `COUNT(*) OVER ()` repite el total de miembros en cada fila sin perder la lista de nombres. Con `COUNT(*)` normal saldría una sola fila.
- **Ejercicio 16:** `ROW_NUMBER() OVER (ORDER BY joindate)` numera a los miembros según su fecha de ingreso. El orden tiene que ir **dentro** del `OVER`: con `OVER ()` vacío los números se reparten en cualquier orden, aunque el `ORDER BY` final ordene las filas.
- **Ejercicio 17:** `rank() OVER (ORDER BY sum(slots) DESC)` rankea las instalaciones por total. Se puede poner `sum()` dentro del `OVER` porque la ventana se calcula después del `GROUP BY`.
- **Ejercicio 18:** el `RANK()` ordena a los miembros por horas redondeadas; quienes tengan las mismas horas comparten puesto.
- **Ejercicio 19:** el "top 3 incluyendo empates" calcula el `RANK()` en una subconsulta y, afuera, filtra con `WHERE rank <= 3`, como en el 17. `LIMIT 3` no sirve: corta en 3 filas aunque haya empates.

- **Ejercicio 20:** `NTILE(3) OVER (ORDER BY ingreso DESC)` parte las instalaciones en tres tercios: 1 para las de más ingreso, 3 para las de menos. Como es una función de ventana, va en una subconsulta, y afuera un `CASE` traduce 1, 2 y 3 a `'high'`, `'average'` y `'low'`.

## 11. Cálculos sobre agregaciones y series de fechas

| Herramienta | Qué hace | Ejercicios |
| --- | --- | --- |
| Aritmética con agregaciones | Una agregación es un número: se puede dividir, restar o multiplicar | 13, 21 |
| `GROUP BY` por clave primaria | Si agrupas por la clave primaria de una tabla, puedes usar sus demás columnas sin listarlas | 21 |
| `generate_series(inicio, fin, paso)` | Genera una fila por cada valor entre inicio y fin; con fechas, una fila por día | 22 |
| `CAST(valor AS date)` | Convierte un valor a otro tipo; aquí, de fecha y hora a solo fecha | 22 |
| `INTERVAL '14 days'` | Una cantidad de tiempo que se suma o resta a una fecha | 22 |
| Subconsulta correlacionada | Subconsulta que usa una columna de la consulta de afuera; se ejecuta una vez por cada fila | 22 |

- **Ejercicio 21:** los datos cubren 3 meses, así que `SUM(ingreso) / 3` es el ingreso mensual. Restando `monthlymaintenance` queda la ganancia mensual, e `initialoutlay / ganancia` da los meses para recuperar la inversión. Se agrupa solo por `facs.facid` y aun así se usan `facs.name`, `facs.initialoutlay` y `facs.monthlymaintenance`: como `facid` es la clave primaria, cada grupo tiene un solo valor de esas columnas.
- **Ejercicio 22:** `generate_series(timestamp '2012-08-01', '2012-08-31', '1 day')` crea las 31 fechas de agosto, una por fila. Para cada fecha, la subconsulta del `SELECT` suma los ingresos entre `fecha - 14 días` y el final de ese día (15 días en total), y la división entre 15 da el promedio móvil. Es "correlacionada" porque usa `dategen.date`, la fecha de la fila de afuera.

## Resumen para repasar

- **Agregación** (`COUNT`, `SUM`, `MIN`): muchas filas → un valor.
- **`GROUP BY`:** un valor por grupo. Lo que no se agrega va en el `GROUP BY`.
- **`WHERE`** filtra filas antes de agrupar; **`HAVING`** filtra grupos después.
- **Ventana (`OVER`):** calcula sin colapsar filas. No se filtra en `WHERE`; se envuelve en una subconsulta.
- **`ORDER BY`** es lo único que garantiza el orden; **`LIMIT`** sin `ORDER BY` corta filas al azar.
- **Subconsulta correlacionada:** usa una columna de afuera y se repite por cada fila (promedios móviles, "el último de cada uno").
