-- Week 1 Day 2: SQL Joins (SQLite 3.39+, made-up data)
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS payments;
CREATE TABLE customers (customer_id INTEGER, name TEXT, city TEXT);
CREATE TABLE orders (order_id INTEGER, customer_id INTEGER, amount INTEGER);
CREATE TABLE payments (payment_id INTEGER, order_id INTEGER, paid INTEGER);
INSERT INTO customers VALUES
(1,'Asha Stores','Bengaluru'),(2,'Ravi Traders','Mysuru'),
(3,'Kiran Mart','Bengaluru'),(4,'Neha Supplies','Hubballi');
INSERT INTO orders VALUES
(101,1,5000),(102,1,3000),(103,2,7000),(104,9,2000);
INSERT INTO payments VALUES
(1,101,2000),(2,101,3000),(3,103,7000);

-- Q1: INNER JOIN: only orders with a matching customer
SELECT c.name, o.order_id, o.amount
FROM customers AS c
INNER JOIN orders AS o ON c.customer_id = o.customer_id;

-- Q2: LEFT JOIN: all customers, even with no orders
SELECT c.name, o.order_id, o.amount
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id;

-- Q3: RIGHT JOIN: all orders, even with no known customer
SELECT c.name, o.order_id, o.amount
FROM customers AS c
RIGHT JOIN orders AS o ON c.customer_id = o.customer_id;

-- Q4: FULL OUTER JOIN: everything from both tables
SELECT c.name, o.order_id, o.amount
FROM customers AS c
FULL OUTER JOIN orders AS o ON c.customer_id = o.customer_id;

-- Q5: Duplicate problem: order 101 has two payments, so it appears twice
SELECT o.order_id, o.amount, p.paid
FROM orders AS o
LEFT JOIN payments AS p ON o.order_id = p.order_id;

-- Q6: Fix: total the payments per order first, then join
SELECT o.order_id, o.amount, t.total_paid
FROM orders AS o
LEFT JOIN (
  SELECT order_id, SUM(paid) AS total_paid
  FROM payments
  GROUP BY order_id
) AS t ON o.order_id = t.order_id;

-- Q7: Self-join: pairs of customers in the same city
SELECT a.name AS customer_1, b.name AS customer_2, a.city
FROM customers AS a
INNER JOIN customers AS b
  ON a.city = b.city AND a.customer_id < b.customer_id;
