--1. Agregar la instalación 'Spa' (facid 9) con sus costos y datos de inversión.
-- Idea: INSERT con la lista de columnas y una fila en VALUES, en el mismo orden.
INSERT INTO cd.facilities 
(facid, name, membercost, guestcost, initialoutlay, 
 monthlymaintenance)
 VALUES (9, 'Spa', 20, 30, 100000, 800);

--2. Agregar en una sola sentencia el 'Spa' (facid 9) y el 'Squash Court 2' (facid 10).
-- Idea: un INSERT puede llevar varias filas en VALUES, separadas por comas.
 INSERT INTO cd.facilities 
(facid, name, membercost, guestcost, initialoutlay, 
 monthlymaintenance)
 VALUES (9, 'Spa', 20, 30, 100000, 800),
 		(10,'Squash Court 2', 3.5, 17.5, 5000, 80);

--3. Agregar el 'Spa' otra vez, pero calculando el facid como el mayor existente + 1.
-- Idea: INSERT ... SELECT en lugar de VALUES; la subconsulta con max(facid) genera el id.
INSERT INTO cd.facilities
    (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
    SELECT (SELECT max(facid) FROM cd.facilities)+1, 'Spa', 20, 30, 100000, 800;    

--4. Corregir la inversión inicial de la segunda cancha de tenis: es 10000.
-- Idea: UPDATE con WHERE para cambiar solo esa fila (sin WHERE cambiaría toda la tabla).
UPDATE cd.facilities 
SET initialoutlay = 10000
WHERE name LIKE 'Tennis Court 2';

--5. Subir el precio de las canchas de tenis a 6 para miembros y 30 para invitados.
-- Idea: un UPDATE puede cambiar varias columnas a la vez; IN (0, 1) toma las dos canchas.
UPDATE cd.facilities
SET membercost = 6, guestcost = 30
WHERE facid IN (0, 1);

--6. Hacer que la segunda cancha de tenis cueste un 10 % más que la primera.
-- Idea: subconsultas dentro del SET leen los precios de la otra fila (facid 0) y los multiplican por 1.1.
UPDATE cd.facilities
SET membercost = 1.1*(SELECT membercost FROM cd.facilities WHERE facid = 0),
	guestcost = 1.1*(SELECT guestcost FROM cd.facilities WHERE facid = 0)
WHERE facid = 1;

--7. Borrar todas las reservas.
-- Idea: DELETE sin WHERE vacía la tabla; es el único caso en que debe ir sin filtro.
DELETE FROM cd.bookings;

--8. Borrar al miembro 37, que nunca ha hecho una reserva.
-- Idea: filtrar por la clave primaria asegura que se borra exactamente una fila.
DELETE FROM cd.members
WHERE memid = 37;

--9. Borrar a todos los miembros que nunca han hecho una reserva.
-- Idea: NOT IN con una subconsulta de los memid que sí aparecen en bookings.
-- Ojo: si la subconsulta devolviera algún NULL, NOT IN no borraría nada; NOT EXISTS evita ese caso.
DELETE FROM cd.members 
WHERE memid NOT IN (SELECT memid FROM cd.bookings);      