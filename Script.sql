-- ЛЕГКІ

-- розбив оплату на дешево/дорого
SELECT amount,
    CASE WHEN amount < 2 THEN 'Cheap' ELSE 'Expensive' END AS category
FROM payment;

-- закрив пусті імейли через coalesce
SELECT first_name, last_name, 
    COALESCE(email, 'No Email') AS email 
FROM customer;

-- фільми по 0.99 через підзапит
SELECT title, rental_rate 
FROM film 
WHERE film_id IN (SELECT film_id FROM film WHERE rental_rate = 0.99);


-- СЕРЕДНІ

-- шукаю те, чого немає в інвентарі
SELECT title 
FROM film 
WHERE film_id NOT IN (SELECT DISTINCT film_id FROM inventory);

-- клієнти з чеком вище середнього
SELECT DISTINCT c.first_name, c.last_name 
FROM customer c 
JOIN payment p ON c.customer_id = p.customer_id
WHERE p.amount > (SELECT AVG(amount) FROM payment);

-- кількість оренд, де немає нічого — поставив 0
SELECT c.first_name, c.last_name, 
    COALESCE(COUNT(r.rental_id), 0) AS total_rentals
FROM customer c 
LEFT JOIN rental r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name;


-- СКЛАДНІ

-- фільтрую тих, хто тримає фільми довше середнього
SELECT DISTINCT c.first_name, c.last_name 
FROM customer c 
JOIN rental r ON c.customer_id = r.customer_id
WHERE EXTRACT(DAY FROM upper(r.rental_period) - lower(r.rental_period)) > (
    SELECT AVG(EXTRACT(DAY FROM upper(rental_period) - lower(rental_period))) FROM rental
);

-- витягнув бойовики в CTE
WITH action_films AS (
    SELECT f.title, f.length, f.rental_rate 
    FROM film f
    JOIN film_category fc ON f.film_id = fc.film_id
    JOIN category cat ON fc.category_id = cat.category_id
    WHERE cat.name = 'Action'
)
SELECT * FROM action_films 
ORDER BY length DESC;

-- міста де більше 3 клієнтів
SELECT city 
FROM city 
WHERE city_id IN (
    SELECT a.city_id 
    FROM address a 
    JOIN customer cu ON a.address_id = cu.address_id
    GROUP BY a.city_id 
    HAVING COUNT(cu.customer_id) > 3
);

-- середня оренда по фільму більше 3 днів (через CTE)
WITH film_avg_rental AS (
    SELECT i.film_id, 
           AVG(EXTRACT(DAY FROM upper(r.rental_period) - lower(r.rental_period))) AS avg_days
    FROM rental r 
    JOIN inventory i ON r.inventory_id = i.inventory_id 
    GROUP BY i.film_id
)
SELECT f.title, far.avg_days 
FROM film f 
JOIN film_avg_rental far ON f.film_id = far.film_id 
WHERE far.avg_days > 3;