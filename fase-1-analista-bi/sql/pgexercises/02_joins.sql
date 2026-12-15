

--1. How can you produce a list of the start times for bookings by members named 'David Farrell'?
-- Idea: unir reservas con miembros por memid y filtrar por nombre y apellido.
-- INNER JOIN solo deja las filas que tienen pareja en las dos tablas.
SELECT starttime 
FROM cd.members 
INNER JOIN cd.bookings
ON cd.members.memid = cd.bookings.memid
WHERE cd.members.firstname = 'David' AND cd.members.surname = 'Farrell';

--2. How can you produce a list of the start times for bookings for tennis courts, for the date '2012-09-21'? Return a list of start time and facility name pairings, ordered by the time.
-- Idea: unir reservas con instalaciones por facid; filtrar canchas de tenis y el día 2012-09-21.
-- starttime::DATE convierte la fecha y hora a solo fecha para compararla con el día.
SELECT starttime, name
FROM cd.facilities AS f
INNER JOIN cd.bookings AS b
ON f.facid = b.facid
WHERE f.name LIKE 'Tennis%' AND b.starttime::DATE = '2012-09-21'
ORDER BY b.starttime;

--3. How can you output a list of all members who have recommended another member? Ensure that there are no duplicates in the list, and that results are ordered by (surname, firstname).
-- Idea: self join. La misma tabla aparece dos veces: A es quien recomienda y B el recomendado.
-- DISTINCT quita repetidos cuando alguien recomendó a varios miembros.
SELECT DISTINCT A.firstname, A.surname 
FROM cd.members AS A 
INNER JOIN cd.members AS B
ON A.memid = B.recommendedby
ORDER BY A.surname, A.firstname;

--4. How can you output a list of all members, including the individual who recommended them (if any)? Ensure that results are ordered by (surname, firstname).
-- Idea: self join con LEFT JOIN para conservar también a los miembros sin recomendador.
-- Si no hay recomendador, recfname y recsname quedan en NULL.
SELECT A.firstname AS memfname, A.surname AS memsname, B.firstname AS recfname, B.surname AS recsname 
from cd.members AS A
LEFT JOIN cd.members as B
ON A.recommendedby = B.memid
order by memsname, memfname;

--5. How can you produce a list of all members who have used a tennis court? Include in your output the name of the court, and the name of the member formatted as a single column. Ensure no duplicate data, and order by the member name followed by the facility name.
-- Idea: dos INNER JOIN (miembros -> reservas -> instalaciones) y filtro por canchas de tenis.
-- Cada reserva genera una fila (relación uno a muchos); DISTINCT deja una por miembro y cancha.
SELECT DISTINCT CONCAT(firstname, ' ', surname) AS member, C.name AS facility
FROM cd.members AS A
INNER JOIN cd.bookings AS B ON A.memid = B.memid
INNER JOIN cd.facilities AS C ON B.facid = C.facid 
WHERE C.name LIKE 'Tennis%'
ORDER BY member, facility;

--6. How can you produce a list of bookings on the day of 2012-09-14 which will cost the member (or guest) more than $30? Remember that guests have different costs to members (the listed costs are per half-hour 'slot'), and the guest user is always ID 0. Include in your output the name of the facility, the name of the member formatted as a single column, and the cost. Order by descending cost, and do not use any subqueries.(Esta no la pude hacer yo me toco ver la solucion)
-- Idea: el costo depende de si es invitado (memid = 0, guestcost) o miembro (membercost), por slots.
-- El rango de fecha usa >= y < para tomar el día completo; el cálculo del costo se repite en el WHERE.
select mems.firstname || ' ' || mems.surname as member, 
	facs.name as facility, 
	case 
		when mems.memid = 0 then
			bks.slots*facs.guestcost
		else
			bks.slots*facs.membercost
	end as cost
        from
                cd.members mems                
                inner join cd.bookings bks
                        on mems.memid = bks.memid
                inner join cd.facilities facs
                        on bks.facid = facs.facid
        where
		bks.starttime >= '2012-09-14' and 
		bks.starttime < '2012-09-15' and (
			(mems.memid = 0 and bks.slots*facs.guestcost > 30) or
			(mems.memid != 0 and bks.slots*facs.membercost > 30)
		)
order by cost desc;    

--7.How can you output a list of all members, including the individual who recommended them (if any), without using any joins? Ensure that there are no duplicates in the list, and that each firstname + surname pairing is formatted as a column and ordered. 
-- Idea: subconsulta en el SELECT en lugar de JOIN; devuelve un solo valor por miembro.
-- Busca al recomendador con recommendedby; si no tiene, la columna queda en NULL.
select distinct mems.firstname || ' ' ||  mems.surname as member,
	(select recs.firstname || ' ' || recs.surname as recommender 
		from cd.members recs 
		where recs.memid = mems.recommendedby
	)
	from 
		cd.members mems
order by member;    

--8. The Produce a list of costly bookings exercise contained some messy logic: we had to calculate the booking cost in both the WHERE clause and the CASE statement. Try to simplify this calculation using subqueries. For reference, the question was:How can you produce a list of bookings on the day of 2012-09-14 which will cost the member (or guest) more than $30? Remember that guests have different costs to members (the listed costs are per half-hour 'slot'), and the guest user is always ID 0. Include in your output the name of the facility, the name of the member formatted as a single column, and the cost. Order by descending cost.
-- Idea: subconsulta en el FROM (tabla derivada "bookings") que calcula el costo una sola vez.
-- La consulta externa ya puede filtrar con cost > 30 porque la subconsulta creó esa columna.
SELECT member, facility, cost FROM (
	SELECT
		mems.firstname || ' ' || mems.surname as member,
		facs.name AS facility,
		CASE
			WHEN mems.memid = 0 then
				bks.slots*facs.guestcost
			ELSE
				bks.slots*facs.membercost
		END AS cost
		FROM
			cd.members mems
			INNER JOIN cd.bookings bks
				ON mems.memid = bks.memid
			INNER JOIN cd.facilities facs
				ON bks.facid = facs.facid
		WHERE
			bks.starttime >= '2012-09-14' and
			bks.starttime < '2012-09-15'
	) AS bookings
	where cost > 30
ORDER BY cost DESC; 