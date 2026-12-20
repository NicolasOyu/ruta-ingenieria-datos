# SQL

Ejercicios resueltos, un archivo `.sql` por sección o plataforma. Cada ejercicio incluye el enunciado, lo que pide y la idea de la solución.

## PostgreSQL Exercises

Base de datos de un club deportivo (esquema `cd`: `members`, `facilities` y `bookings`), cargada en PostgreSQL 17 sobre Docker. Ejercicios de [pgexercises.com](https://pgexercises.com/).

| Sección | Archivo | Ejercicios | Temas | Estado |
| --- | --- | --- | --- | --- |
| Basic | [01_basic.sql](pgexercises/01_basic.sql) | 12 | `SELECT`, `WHERE`, `LIKE`, `IN`, `CASE`, `DISTINCT`, `UNION`, `MAX`, subconsultas | ✅ |
| Joins and Subqueries | [02_joins.sql](pgexercises/02_joins.sql) | 8 | `INNER`/`LEFT JOIN`, self join, `CONCAT`, `CASE`, subconsultas en `SELECT` y `FROM` | ✅ (6 y 7 con apoyo de la solución) |
| Modifying data | [03_modifying.sql](pgexercises/03_modifying.sql) | 9 | `INSERT` (`VALUES` y `SELECT`), `UPDATE`, `DELETE`, subconsultas en `SET` y `WHERE` | ✅ |
| Aggregation | [04_aggregation.sql](pgexercises/04_aggregation.sql) · [guía de herramientas](pgexercises/04_aggregation_guia.md) | 22 | `COUNT`, `SUM`, `GROUP BY`, `HAVING`, `ROLLUP`, window functions (`RANK`, `ROW_NUMBER`, `NTILE`), `generate_series` | ✅ (6, 10, 12, 16, 17 y 19 corregidos con Claude; 20 a 22 con apoyo de la solución) |
