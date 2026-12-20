--1. Contar cuántas instalaciones hay.
-- Idea: Sin GROUP BY, COUNT(*) resume toda la tabla en una sola fila.
-- Herramientas: COUNT(*)
SELECT COUNT(*)
FROM cd.facilities;
--2. Contar cuántas instalaciones cobran a los invitados 10 o más.
-- Idea: WHERE filtra las filas primero; COUNT(*) cuenta solo las que quedan.
-- Herramientas: COUNT(*), WHERE
SELECT COUNT(*)
FROM cd.facilities
WHERE guestcost >= 10;
--3. Cuántas recomendaciones ha hecho cada miembro, ordenado por id del recomendador.
-- Idea: GROUP BY recommendedby forma un grupo por recomendador y COUNT(*) cuenta sus filas. IS NOT NULL quita a los no recomendados para que no salga un grupo NULL.
-- Herramientas: COUNT(*), GROUP BY, WHERE ... IS NOT NULL, ORDER BY
SELECT recommendedby,
	count(*)
FROM cd.members
WHERE recommendedby IS NOT NULL
GROUP BY recommendedby
ORDER BY recommendedby;
--4. Total de slots reservados por instalación.
-- Idea: Un grupo por facid; SUM(slots) suma los slots de cada grupo.
-- Herramientas: SUM, GROUP BY, ORDER BY, alias con AS
SELECT facid,
	SUM(slots) AS Total_Slots
FROM cd.bookings
GROUP BY facid
ORDER BY facid;
--5. Slots por instalación solo en septiembre de 2012, ordenado por total.
-- Idea: WHERE deja el mes completo con >= el día 1 y < el 1 del mes siguiente; después se agrupa y se suma.
-- Herramientas: SUM, WHERE con rango de fechas, DATE 'aaaa-mm-dd', GROUP BY, ORDER BY por alias
SELECT facid,
	SUM(slots) AS Total_Slots
FROM cd.bookings
WHERE starttime >= DATE '2012-09-01'
	AND starttime < DATE '2012-10-1'
GROUP BY facid
ORDER BY Total_Slots;
--6. Slots por instalación y por mes durante 2012, ordenado por instalación y mes.
-- Idea: Se agrupa por dos columnas (facid y mes): un grupo por cada combinación. EXTRACT saca el mes y el año de la fecha.
-- Herramientas: SUM, EXTRACT(MONTH/YEAR FROM ...), GROUP BY y ORDER BY de dos columnas
-- Corregido por Claude: EXTRACT va directo en el SELECT (sin subconsulta) y se ordena por instalación y mes.
SELECT facid,
	EXTRACT(
		MONTH
		FROM starttime
	) AS mes,
	SUM(slots) AS Total_Slots
FROM cd.bookings
WHERE EXTRACT(
		YEAR
		FROM starttime
	) = 2012
GROUP BY facid,
	mes
ORDER BY facid,
	mes;
--7. Cuántos miembros han hecho al menos una reserva.
-- Idea: La subconsulta del FROM deja una fila por miembro con reservas; afuera se cuentan. Alternativa directa: SELECT COUNT(DISTINCT memid) FROM cd.bookings.
-- Herramientas: COUNT(*), subconsulta en el FROM, INNER JOIN, GROUP BY
SELECT COUNT (*)
FROM (
		SELECT COUNT(*)
		FROM cd.members AS A
			INNER JOIN cd.bookings AS B ON A.memid = B.memid
		GROUP BY A.memid
	);
--8. Instalaciones con más de 1000 slots reservados.
-- Idea: HAVING filtra grupos después de sumar; en el WHERE no se puede usar SUM porque los grupos aún no existen.
-- Herramientas: SUM, GROUP BY, HAVING
SELECT facid,
	SUM(slots) AS Total_Slots
FROM cd.bookings
GROUP BY facid
HAVING SUM(slots) > 1000
ORDER BY facid;
--9. Ingreso total de cada instalación, ordenado por ingreso.
-- Idea: CASE elige por reserva el precio de invitado (memid 0) o de miembro; se multiplica por slots y SUM acumula por instalación.
-- Herramientas: SUM con CASE dentro, INNER JOIN, GROUP BY, ORDER BY
SELECT facs.name,
	sum(
		slots * CASE
			WHEN memid = 0 then facs.guestcost
			ELSE facs.membercost
		END
	) AS revenue
FROM cd.bookings bks
	INNER JOIN cd.facilities facs ON bks.facid = facs.facid
GROUP BY facs.name
ORDER BY revenue;
--10. Instalaciones con ingreso total menor a 1000, ordenadas por ingreso.
-- Idea: Mismo cálculo del 9, filtrado con HAVING. Se repite la expresión porque el alias revenue no existe todavía cuando corre el HAVING.
-- Herramientas: SUM con CASE, GROUP BY, HAVING, ORDER BY
-- Agregado por Claude: el ORDER BY revenue, que pide el enunciado.
SELECT A.name,
	SUM(
		slots * CASE
			WHEN memid = 0 THEN A.guestcost
			ELSE A.membercost
		END
	) AS revenue
FROM cd.facilities AS A
	INNER JOIN cd.bookings AS B ON A.facid = B.facid
GROUP BY A.name
HAVING SUM(
		slots * CASE
			WHEN memid = 0 THEN A.guestcost
			ELSE A.membercost
		END
	) < 1000
ORDER BY revenue;
--11. La instalación con más slots reservados.
-- Idea: Se suma por instalación, se ordena de mayor a menor y LIMIT 1 deja la primera. Si hubiera empate mostraría solo una (ver el 17).
-- Herramientas: SUM, GROUP BY, ORDER BY ... DESC, LIMIT
SELECT facid,
	sum(slots) as "Total Slots"
FROM cd.bookings
GROUP BY facid
ORDER BY sum(slots) desc
LIMIT 1;
--12. Slots por instalación y mes en 2012, con subtotal por instalación y total general.
-- Idea: ROLLUP agrega a los grupos normales una fila de subtotal por facid (mes NULL) y una de total general (todo NULL).
-- Herramientas: SUM, EXTRACT, GROUP BY ROLLUP, ORDER BY
-- Corregido por Claude: EXTRACT directo en el SELECT y en el ROLLUP; orden por instalación y mes (los subtotales con NULL quedan al final de cada grupo).
SELECT facid,
	EXTRACT(
		MONTH
		FROM starttime
	) AS mes,
	SUM(slots) AS Total_Slots
FROM cd.bookings
WHERE EXTRACT(
		YEAR
		FROM starttime
	) = 2012
GROUP BY ROLLUP(
		facid,
		EXTRACT(
			MONTH
			FROM starttime
		)
	)
ORDER BY facid,
	mes;
--13. Total de horas reservadas por instalación, con id y nombre.
-- Idea: Cada slot es media hora: SUM(slots) * 0.5 da horas y ROUND deja 2 decimales. Las dos columnas no agregadas van en el GROUP BY.
-- Herramientas: SUM, ROUND(valor, 2), INNER JOIN, GROUP BY de dos columnas
SELECT facs.facid,
	facs.name,
	ROUND(SUM(bks.slots) * 0.5, 2) AS "Total Hours"
FROM cd.bookings bks
	INNER JOIN cd.facilities facs ON facs.facid = bks.facid
GROUP BY facs.facid,
	facs.name
ORDER BY facs.facid;
--14. Primera reserva de cada miembro desde el 1 de septiembre de 2012, ordenado por id.
-- Idea: WHERE deja las reservas desde esa fecha y MIN(starttime) toma la más temprana de cada miembro.
-- Herramientas: MIN, WHERE con fecha, INNER JOIN, GROUP BY
SELECT A.surname,
	firstname,
	B.memid,
	MIN(B.starttime)
FROM cd.members AS A
	INNER JOIN cd.bookings AS B ON A.memid = B.memid
WHERE B.starttime >= '2012-09-1'
GROUP BY A.surname,
	A.firstname,
	b.memid
ORDER BY B.memid;
--15. Lista de miembros con el total de miembros en cada fila, ordenada por fecha de ingreso.
-- Idea: COUNT(*) OVER () es una función de ventana: pone el total en cada fila sin colapsar la lista (un COUNT normal devolvería una sola fila).
-- Herramientas: COUNT(*) OVER (), ORDER BY
SELECT COUNT(*) OVER () AS total_filas,
	firstname,
	surname
FROM cd.members
ORDER BY joindate;
--16. Lista numerada de miembros según su fecha de ingreso.
-- Idea: ROW_NUMBER numera 1, 2, 3...; el ORDER BY dentro del OVER decide a quién le toca cada número.
-- Herramientas: ROW_NUMBER() OVER (ORDER BY ...)
-- Corregido por Claude: el ORDER BY va dentro del OVER para que el número siga la fecha de ingreso.
SELECT ROW_NUMBER() OVER (
		ORDER BY joindate
	) AS NUM_filas,
	firstname,
	surname
FROM cd.members
ORDER BY joindate;
--17. La instalación con más slots, sin LIMIT y mostrando empates.
-- Idea: rank() se calcula después del GROUP BY y no se puede filtrar en el WHERE de la misma consulta: va en una subconsulta y afuera se filtra rank = 1.
-- Herramientas: SUM, GROUP BY, RANK() OVER (ORDER BY ... DESC), subconsulta en el FROM
SELECT facid,
	total
FROM (
		SELECT facid,
			sum(slots) total,
			rank() OVER (
				ORDER BY sum(slots) DESC
			) rank
		FROM cd.bookings
		GROUP BY facid
	) AS ranked
WHERE rank = 1;
--18. Ranking de miembros por horas reservadas, redondeadas a la decena más cercana.
-- Idea: ROUND con -1 redondea a decenas; RANK ordena por esas horas y los empates comparten puesto (1, 1, 3).
-- Herramientas: SUM, ROUND(valor, -1), RANK() OVER, INNER JOIN, GROUP BY, ORDER BY de varias columnas
SELECT A.firstname,
	A.surname,
	ROUND(SUM(B.slots) * 0.5, -1) AS "Total Hours",
	rank() OVER (
		ORDER BY ROUND(SUM(B.slots) * 0.5, -1) DESC
	) AS "Rank"
FROM cd.members AS A
	INNER JOIN cd.bookings AS B ON A.memid = B.memid
GROUP BY A.memid,
	A.firstname,
	A.surname
ORDER BY "Rank",
	A.surname,
	A.firstname;
--19. Las 3 instalaciones con más ingresos, incluyendo empates.
-- Idea: El RANK por ingreso se calcula en una subconsulta y afuera se filtra rank <= 3. LIMIT 3 no sirve porque ignora los empates.
-- Herramientas: SUM con CASE, RANK() OVER, subconsulta en el FROM, WHERE, ORDER BY
-- Corregido por Claude: LIMIT 3 no respeta empates. Se calcula el RANK en una subconsulta y afuera se filtra rank <= 3 (mismo patrón del ejercicio 17).
SELECT name,
	rank
FROM (
		SELECT A.name,
			RANK() OVER (
				ORDER BY SUM(
						slots * CASE
							WHEN memid = 0 THEN A.guestcost
							ELSE A.membercost
						END
					) DESC
			) AS rank
		FROM cd.facilities AS A
			INNER JOIN cd.bookings AS B ON A.facid = B.facid
		GROUP BY A.name
	) AS ranked
WHERE rank <= 3
ORDER BY rank,
	name;
--20. Clasificar las instalaciones en ingresos altos, medios y bajos, ordenado por clase y nombre.
-- Idea: En la subconsulta, NTILE(3) reparte las instalaciones (ordenadas por ingreso de mayor a menor) en 3 grupos del mismo tamaño: 1 = más ingreso. Afuera, CASE convierte 1/2/3 en 'high'/'average'/'low'.
-- Herramientas: NTILE(3) OVER (ORDER BY ...), SUM con CASE, subconsulta en el FROM, CASE
SELECT name,
	CASE
		WHEN class = 1 then 'high'
		WHEN class = 2 THEN 'average'
		ELSE 'low'
	END revenue
FROM (
		SELECT facs.name AS name,
			ntile(3) OVER (
				ORDER BY sum(
						CASE
							WHEN memid = 0 THEN slots * facs.guestcost
							ELSE slots * membercost
						END
					) DESC
			) AS class
		FROM cd.bookings bks
			INNER JOIN cd.facilities facs ON bks.facid = facs.facid
		GROUP BY facs.name
	) AS subq
ORDER BY class,
	name;
--21. Cuántos meses tarda cada instalación en recuperar su inversión inicial.
-- Idea: Los datos cubren 3 meses: ingreso total / 3 = ingreso mensual; menos el mantenimiento = ganancia mensual; inversión inicial / ganancia mensual = meses. Basta agrupar por facs.facid: al ser la clave primaria, PostgreSQL deja usar las demás columnas de facs.
-- Herramientas: SUM con CASE, aritmética con agregaciones, INNER JOIN, GROUP BY por clave primaria
SELECT facs.name AS name,
	facs.initialoutlay /(
		(
			sum(
				CASE
					WHEN memid = 0 THEN slots * facs.guestcost
					ELSE slots * membercost
				END
			) / 3
		) - facs.monthlymaintenance
	) AS months
FROM cd.bookings bks
	INNER JOIN cd.facilities facs ON bks.facid = facs.facid
GROUP BY facs.facid
ORDER BY name;
--22. Promedio móvil de ingresos de los últimos 15 días, para cada día de agosto de 2012.
-- Idea: La subconsulta del FROM genera una fila por día con generate_series. Para cada día, la subconsulta correlacionada del SELECT suma los ingresos de los 15 días que terminan en ese día, y / 15 da el promedio.
-- Herramientas: generate_series, CAST, INTERVAL, subconsulta correlacionada en el SELECT, subconsulta en el FROM
select dategen.date,
	(
		-- subconsulta correlacionada: para cada día que recibe,
		-- suma los ingresos de los últimos 15 días
		select sum(
				case
					when memid = 0 then slots * facs.guestcost
					else slots * membercost
				end
			) as rev
		from cd.bookings bks
			inner join cd.facilities facs on bks.facid = facs.facid
		where bks.starttime > dategen.date - interval '14 days'
			and bks.starttime < dategen.date + interval '1 day'
	) / 15 as revenue
from (
		-- genera la lista de días de agosto
		select cast(
				generate_series(timestamp '2012-08-01', '2012-08-31', '1 day') as date
			) as date
	) as dategen
order by dategen.date;