--1. Histogram of Tweets (Twitter). Histograma de tweets por usuario en 2022: cuántos usuarios publicaron 1 tweet, cuántos 2, etc.
-- Idea: GROUP BY user_id cuenta los tweets de cada usuario; COUNT(*) OVER (PARTITION BY COUNT(*)) cuenta cuántos usuarios tienen ese mismo total, y DISTINCT deja una fila por cubeta. Otra forma: un CTE con los tweets por usuario y afuera GROUP BY por ese total.
-- Herramientas: COUNT(*), GROUP BY, COUNT(*) OVER (PARTITION BY ...), DISTINCT, WHERE con rango de fechas
SELECT DISTINCT COUNT(*) tweet_bucket,
    COUNT(*) OVER(PARTITION BY COUNT(*)) users_num
FROM tweets
WHERE tweet_date Between '01/01/2022' and '12/31/2022'
GROUP BY user_id;
--2. Data Science Skills (LinkedIn). Candidatos que tienen las tres habilidades pedidas (Python, Tableau y PostgreSQL), ordenados por id.
-- Idea: WHERE ... IN deja solo las tres habilidades y GROUP BY cuenta cuántas tiene cada candidato.
-- Herramientas: WHERE ... IN, COUNT, GROUP BY
-- Pendiente: el enunciado pide solo candidate_id; skill_count sobra en el SELECT (el HAVING puede usar COUNT(skill) sin mostrarlo).
SELECT candidate_id,
    COUNT(skill) AS skill_count
FROM candidates
WHERE skill IN ('Python', 'Tableau', 'PostgreSQL')
GROUP BY candidate_id
HAVING COUNT(skill) = 3
ORDER BY candidate_id
;
--3. Page With No Likes (Facebook). Ids de las páginas sin ningún like, ordenados.
-- Idea: LEFT JOIN conserva todas las páginas; las que no tienen pareja en page_likes quedan con NULL y el WHERE ... IS NULL las deja (anti-join).
-- Herramientas: LEFT JOIN, WHERE ... IS NULL, ORDER BY
SELECT A.page_id
FROM pages AS A
    LEFT JOIN page_likes AS B ON A.page_id = B.page_id
WHERE B.page_id IS NULL
ORDER BY A.page_id;
--4. Unfinished Parts (Tesla). Piezas que empezaron el ensamblaje pero no lo han terminado.
-- Idea: Una pieza sin terminar es la que no tiene fecha de fin: se filtra con IS NULL.
-- Herramientas: WHERE ... IS NULL
SELECT part,
    assembly_step
FROM parts_assembly
WHERE finish_date IS NULL;
--5. Laptop vs. Mobile Viewership (New York Times). Total de vistas en laptop y en móvil (tablet + teléfono), en dos columnas.
-- Idea: COUNT(*) FILTER (WHERE ...) cuenta solo las filas que cumplen la condición: dos conteos distintos en una sola consulta (agregación condicional).
-- Herramientas: COUNT(*) FILTER (WHERE ...), OR
SELECT COUNT(*) FILTER (
        WHERE device_type LIKE 'laptop'
    ) AS laptop_views,
    COUNT(*) FILTER (
        WHERE device_type LIKE 'tablet'
            OR device_type LIKE 'phone'
    ) AS mobile_views
FROM viewership;
--6. Average Post Hiatus, Part 1 (Facebook). Para cada usuario con al menos dos posts en 2021, días entre su primer y su último post de ese año.
-- Idea: MAX(post_date) - MIN(post_date) da los días entre el primer y el último post; ::date quita la hora para que la resta dé días enteros.
-- Herramientas: MAX, MIN, resta de fechas, ::date, GROUP BY, HAVING
SELECT user_id,
    (MAX(post_date)::date - MIN(post_date)::date) AS days_between
FROM posts
WHERE post_date < '01/01/2022' AND post_date >= '01/01/2021'
GROUP BY user_id
HAVING COUNT(*) >= 2;
--7. Teams Power Users (Microsoft). Los 2 usuarios que más mensajes enviaron en agosto de 2022, con su total, de mayor a menor.
-- Idea: Se filtra agosto, se cuenta por remitente, se ordena de mayor a menor y LIMIT 2 deja los dos primeros.
-- Herramientas: COUNT, WHERE con rango de fechas, GROUP BY, ORDER BY ... DESC, LIMIT
SELECT sender_id,
    COUNT(sent_date) AS message_count
FROM messages
WHERE sent_date >= '08/01/2022'
    AND sent_date < '09/01/2022'
GROUP BY sender_id
ORDER BY message_count DESC
LIMIT 2;
--8. Duplicate Job Listings (LinkedIn). Cuántas empresas publicaron ofertas duplicadas (mismo título y misma descripción en la misma empresa).
-- Idea: La subconsulta agrupa por empresa y oferta y cuenta las repeticiones; afuera se cuentan las que se repiten.
-- Herramientas: COUNT, GROUP BY de varias columnas, subconsulta en el FROM
-- Pendiente: falta la descripción en el GROUP BY (duplicado = mismo título Y misma descripción); afuera, COUNT(*) cuenta ofertas duplicadas, no empresas: una empresa con dos ofertas duplicadas distintas se contaría dos veces (usar COUNT(DISTINCT company_id)). El ORDER BY de la subconsulta no hace nada.
SELECT COUNT(*) AS duplicate_companies
FROM (
        SELECT company_id,
            title,
            COUNT(company_id)
        FROM job_listings
        GROUP BY company_id,
            title
        ORDER BY company_id
    ) AS A
WHERE A.count > 1;
--9. Cities With Completed Trades (Robinhood). Las 3 ciudades con más órdenes completadas, de mayor a menor.
-- Idea: La subconsulta une usuarios con órdenes y deja las completadas; afuera se cuenta por ciudad, se ordena y LIMIT 3 deja las tres primeras. También se puede hacer sin subconsulta: JOIN + WHERE + GROUP BY directo.
-- Herramientas: INNER JOIN, WHERE, COUNT, GROUP BY, ORDER BY ... DESC, LIMIT, subconsulta en el FROM
SELECT cities.city,
    COUNT (cities.city) AS total_orders
FROM (
        SELECT city
        FROM users AS A
            INNER JOIN trades AS B ON A.user_id = B.user_id
        WHERE B.status LIKE 'Completed'
    ) AS cities
GROUP BY cities.city
ORDER BY total_orders DESC
LIMIT 3;
--10. Average Review Ratings (Amazon). Promedio de estrellas por producto y por mes, redondeado a 2 decimales, ordenado por mes y producto.
-- Idea: EXTRACT saca el mes de la fecha; se agrupa por mes y producto y AVG promedia las estrellas.
-- Herramientas: AVG, ROUND(valor, 2), EXTRACT(MONTH FROM ...), GROUP BY de dos columnas
SELECT EXTRACT(
        MONTH
        FROM submit_date
    ) AS mth,
    product_id AS product,
    ROUND(AVG(stars), 2) AS avg_stars
FROM reviews
GROUP BY mth,
    product
ORDER BY mth, product;