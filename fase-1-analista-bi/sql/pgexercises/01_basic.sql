-- =====================================================
-- PostgreSQL Exercises · Sección Basic
-- https://pgexercises.com/questions/basic/
-- Base: exercises (esquema cd) en PostgreSQL 17 (Docker)
-- =====================================================

-- 1. Retrieve everything from a table
-- Pide: toda la información de la tabla facilities.
-- Idea: SELECT * trae todas las columnas; sin WHERE trae todas las filas.
SELECT * FROM cd.facilities;

-- 2. You want to print out a list of all of the facilities and their cost to members. How would you retrieve a list of only facility names and costs?
-- Pide: el nombre de cada instalación y su costo para los socios.
-- Idea: listar solo las columnas name y membercost en vez de usar *, para traer únicamente lo que se pide.
SELECT name, membercost FROM cd.facilities;

-- 3. How can you produce a list of facilities that charge a fee to members?
-- Pide: todos los datos de las instalaciones que cobran una tarifa a los socios.
-- Idea: SELECT * trae todas las columnas y WHERE filtra las instalaciones con membercost mayor a 0.
SELECT * FROM cd.facilities WHERE membercost > 0;

-- 4. How can you produce a list of facilities that charge a fee to members, and that fee is less than 1/50th of the monthly maintenance cost? Return the facid, facility name, member cost, and monthly maintenance of the facilities in question.
-- Pide: facid, nombre, costo para socios y mantenimiento mensual de las instalaciones que cobran a los socios y cuya tarifa es menor a 1/50 del mantenimiento mensual.
-- Idea: dos condiciones unidas con AND: membercost > 0 y membercost menor a monthlymaintenance / 50.0. Se divide entre 50.0 para forzar una división decimal.
SELECT facid, name, membercost, monthlymaintenance FROM cd.facilities 
        WHERE membercost > 0 AND (membercost < monthlymaintenance/50.0); 

-- 5. How can you produce a list of all facilities with the word 'Tennis' in their name?
-- Pide: los datos de las instalaciones cuyo nombre contiene la palabra 'Tennis'.
-- Idea: LIKE con % antes y después de la palabra busca 'Tennis' en cualquier parte del nombre. LIKE distingue mayúsculas de minúsculas.
SELECT * FROM cd.facilities WHERE name LIKE '%Tennis%';

-- 6. How can you retrieve the details of facilities with ID 1 and 5? Try to do it without using the OR operator.
-- Pide: los datos de las instalaciones con ID 1 y 5, sin usar OR.
-- Idea: IN (1, 5) compara facid contra una lista de valores; equivale a facid = 1 OR facid = 5, pero es más corto y fácil de ampliar.
SELECT * FROM cd.facilities WHERE facid IN (1,5);   

-- 7. How can you produce a list of facilities, with each labelled as 'cheap' or 'expensive' depending on if their monthly maintenance cost is more than $100? Return the name and monthly maintenance of the facilities in question.
-- Pide: el nombre de cada instalación y una columna que la clasifique como 'expensive' si su mantenimiento mensual es mayor a 100, o 'cheap' en caso contrario.
-- Idea: CASE WHEN crea una columna calculada fila por fila; se usa > (no >=) porque el enunciado dice "more than". END AS cost le pone nombre a la nueva columna.
SELECT name, 
        CASE WHEN monthlymaintenance > 100 THEN 'expensive' 
            ELSE 'cheap' END AS cost 
FROM cd.facilities; 

-- 8. How can you produce a list of members who joined after the start of September 2012? Return the memid, surname, firstname, and joindate of the members in question.
-- Pide: memid, apellido, nombre y fecha de ingreso de los socios que se unieron desde el inicio de septiembre de 2012.
-- Idea: WHERE filtra por joindate >= '2012-09-01'. Se usa >= porque joindate incluye la hora y '2012-09-01' equivale a la medianoche de ese día.
SELECT memid, surname, firstname, joindate FROM cd.members WHERE joindate >= '2012-09-01';

-- 9. How can you produce an ordered list of the first 10 surnames in the members table? The list must not contain duplicates.
-- Pide: los primeros 10 apellidos de la tabla members, en orden alfabético y sin repetidos.
-- Idea: DISTINCT elimina los apellidos repetidos, ORDER BY los ordena de forma ascendente (A-Z) y LIMIT 10 deja solo los primeros 10.
SELECT DISTINCT surname FROM cd.members ORDER BY surname LIMIT 10;
 
-- 10. You, for some reason, want a combined list of all surnames and all facility names
-- Pide: una sola lista con todos los apellidos de los socios y todos los nombres de las instalaciones.
-- Idea: UNION junta los resultados de dos consultas, una debajo de la otra, y elimina duplicados. Ambas consultas devuelven una sola columna de texto.
SELECT surname FROM cd.members UNION SELECT NAME FROM cd.facilities;     

-- 11. You'd like to get the signup date of your last member. How can you retrieve this information?
-- Pide: la fecha de ingreso del socio más reciente.
-- Idea: MAX(joindate) devuelve la fecha más alta de la tabla; AS latest le pone nombre a la columna.
SELECT max(joindate) AS latest FROM cd.members;        

-- 12. You'd like to get the first and last name of the last member(s) who signed up - not just the date. How can you do that?
-- Pide: nombre, apellido y fecha de ingreso del socio (o socios) que se unió más recientemente.
-- Idea: una subconsulta calcula primero la fecha máxima, y WHERE trae las filas que tienen esa fecha. MAX sola no sirve porque devuelve un solo valor, no la fila completa.

SELECT firstname, surname, joindate FROM cd.members 
        WHERE joindate = (SELECT max(joindate) FROM cd.members);  