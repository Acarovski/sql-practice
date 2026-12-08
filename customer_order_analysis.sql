-- Customer and Order Analysis (SQLite)

-- Setup: sample data
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (id INTEGER PRIMARY KEY, name TEXT, city TEXT);
CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INTEGER, amount INTEGER, order_date TEXT);

INSERT INTO customers VALUES
(1,'Ayşe','İstanbul'), (2,'Mehmet','İstanbul'),
(3,'Zeynep','Ankara'), (4,'Can','İzmir');

INSERT INTO orders VALUES
(1,1,4000,'2026-01-15'), (2,1,2500,'2026-03-02'),
(3,1,3000,'2026-06-20'), (4,1,1500,'2026-11-05'),
(5,2,800,'2026-02-10'),  (6,2,1200,'2026-07-18'),
(7,3,6000,'2026-04-25'), (8,3,900,'2025-09-12');

-- 1) Customers who spent more than 10,000 TRY in 2026
SELECT c.name, c.city, SUM(o.amount) AS total_spent
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= '2026-01-01' AND o.order_date < '2027-01-01'
GROUP BY c.id, c.name, c.city
HAVING SUM(o.amount) > 10000
ORDER BY total_spent DESC;

-- 2) Cities with at least 50 orders in 2025
-- Note: returns no rows on this small sample.
SELECT c.city, COUNT(*) AS order_count, AVG(o.amount) AS avg_order
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= '2025-01-01' AND o.order_date < '2026-01-01'
GROUP BY c.city
HAVING COUNT(*) >= 50
ORDER BY avg_order DESC;

-- 3) Istanbul customers with more than 3 orders in 2026
SELECT c.name, COUNT(*) AS order_count, SUM(o.amount) AS total_spent, MAX(o.amount) AS max_order
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= '2026-01-01' AND o.order_date < '2027-01-01'
  AND c.city = 'İstanbul'
GROUP BY c.id, c.name
HAVING COUNT(*) > 3
ORDER BY order_count DESC;

-- 4) Customers who have never placed an order
SELECT c.name, c.city
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;

-- 5) 2026 summary for all customers (0 if no orders)
SELECT c.name, COUNT(o.id) AS order_count, COALESCE(SUM(o.amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o
  ON c.id = o.customer_id
  AND o.order_date >= '2026-01-01' AND o.order_date < '2027-01-01'
GROUP BY c.id, c.name
ORDER BY total_spent DESC;
