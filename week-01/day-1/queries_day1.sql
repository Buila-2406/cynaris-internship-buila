-- Week 1 Day 1: SQL Fundamentals (SQLite, made-up sample data)
DROP TABLE IF EXISTS sales;
CREATE TABLE sales (
  order_id INTEGER PRIMARY KEY, order_date TEXT, customer TEXT, city TEXT,
  product TEXT, quantity INTEGER, unit_price INTEGER, discount_pct INTEGER
);
INSERT INTO sales VALUES
(1,'2026-01-05','Green Valley School','Bengaluru','Shirt',120,350,5),
(2,'2026-01-12','Sunrise Academy','Mysuru','Trouser',80,520,NULL),
(3,'2026-02-02','City Hospital','Bengaluru','Apron',40,300,NULL),
(4,'2026-02-18','St. Mary School','Mangaluru','Skirt',60,450,10),
(5,'2026-03-03','Green Valley School','Bengaluru','Blazer',30,1400,8),
(6,'2026-03-21','Metro Security','Hubballi','Shirt',50,380,NULL),
(7,'2026-04-09','Sunrise Academy','Mysuru','Tie',200,90,0),
(8,'2026-04-25','Lotus School','Bengaluru','Sports T-Shirt',150,280,5),
(9,'2026-05-14','City Hospital','Bengaluru','Coat',25,900,NULL),
(10,'2026-05-30','St. Mary School','Mangaluru','Shirt',90,340,7),
(11,'2026-06-07','Lotus School','Bengaluru','Trouser',110,500,10),
(12,'2026-06-19','Metro Security','Hubballi','Trouser',45,540,NULL);

-- Q1: All sales
SELECT * FROM sales;
-- Q2: Selected columns
SELECT order_id, customer, product, quantity FROM sales;
-- Q3: Comparison operator
SELECT * FROM sales WHERE quantity >= 100;
-- Q4: AND
SELECT * FROM sales WHERE city = 'Bengaluru' AND unit_price > 300;
-- Q5: OR
SELECT * FROM sales WHERE city = 'Mysuru' OR city = 'Hubballi';
-- Q6: NOT
SELECT * FROM sales WHERE NOT city = 'Bengaluru';
-- Q7: LIKE
SELECT * FROM sales WHERE customer LIKE '%School%';
-- Q8: IN
SELECT * FROM sales WHERE product IN ('Shirt', 'Trouser', 'Blazer');
-- Q9: BETWEEN
SELECT * FROM sales WHERE order_date BETWEEN '2026-02-01' AND '2026-04-30';
-- Q10: IS NULL
SELECT * FROM sales WHERE discount_pct IS NULL;
