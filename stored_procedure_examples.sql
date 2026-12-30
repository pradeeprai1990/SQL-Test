-- =====================================================
-- Stored Procedures : 10 SIMPLE EXAMPLES
-- Run nystorecart_dataset.sql first, then run this file example by example.
-- Tables : customers, products, orders
-- "Sales" always means orders with status = 'Delivered'
-- =====================================================
USE nyStoreCart;


-- -----------------------------------------------------
-- Ex 1. Your first procedure  (No parameters)
-- -----------------------------------------------------
-- The manager asks for the 5 biggest orders every morning. Save the query once, then
-- just CALL it.
DROP PROCEDURE IF EXISTS top_orders;

DELIMITER //
CREATE PROCEDURE top_orders()
BEGIN
    SELECT order_id, city, amount
    FROM orders
    ORDER BY amount DESC, order_id
    LIMIT 5;
END //
DELIMITER ;

CALL top_orders();
-- Output:
-- +----------+---------+--------+
-- | order_id | city    | amount |
-- +----------+---------+--------+
-- |       81 | Indore  |  11997 |
-- |      166 | Jaipur  |  11997 |
-- |        9 | Jaipur  |  10497 |
-- |       72 | Lucknow |   7998 |
-- |      175 | Jaipur  |   7998 |
-- +----------+---------+--------+
-- Tip: Brackets () are needed even when there are no parameters.


-- -----------------------------------------------------
-- Ex 2. Save a sales report  (GROUP BY report)
-- -----------------------------------------------------
-- Every Monday the team needs delivered sales by city. A procedure can hold any SELECT,
-- including GROUP BY.
DROP PROCEDURE IF EXISTS city_sales;

DELIMITER //
CREATE PROCEDURE city_sales()
BEGIN
    SELECT city,
           COUNT(*)    AS orders,
           SUM(amount) AS sales
    FROM orders
    WHERE status = 'Delivered'
    GROUP BY city
    ORDER BY sales DESC;
END //
DELIMITER ;

CALL city_sales();
-- Output:
-- +---------+--------+--------+
-- | city    | orders | sales  |
-- +---------+--------+--------+
-- | Jaipur  |     62 | 170712 |
-- | Surat   |     49 | 100633 |
-- | Lucknow |     24 |  68313 |
-- | Patna   |     21 |  46167 |
-- | Indore  |     11 |  34183 |
-- +---------+--------+--------+
-- Tip: New data comes in, the same CALL gives the fresh report.


-- -----------------------------------------------------
-- Ex 3. Pending orders of a city  (One parameter)
-- -----------------------------------------------------
-- Each city lead wants only their own pending orders. Pass the city name in, and one
-- procedure serves every city.
DROP PROCEDURE IF EXISTS pending_by_city;

DELIMITER //
CREATE PROCEDURE pending_by_city(
    p_city VARCHAR(20)
)
BEGIN
    SELECT order_id, order_date, amount
    FROM orders
    WHERE city = p_city
      AND status = 'Pending';
END //
DELIMITER ;

CALL pending_by_city('Jaipur');
-- Output:
-- +----------+------------+--------+
-- | order_id | order_date | amount |
-- +----------+------------+--------+
-- |      193 | 2026-11-26 |    899 |
-- |      194 | 2026-11-27 |    799 |
-- |      196 | 2026-11-28 |   3499 |
-- |      198 | 2026-11-29 |   3999 |
-- |      199 | 2026-11-29 |    699 |
-- +----------+------------+--------+
-- Tip: Change 'Jaipur' to 'Lucknow' and run the CALL again.


-- -----------------------------------------------------
-- Ex 4. Report between two dates  (Two parameters + JOIN)
-- -----------------------------------------------------
-- Finance asks for sales by category, but for different dates each time. Here we check
-- the Diwali week.
DROP PROCEDURE IF EXISTS sales_between;

DELIMITER //
CREATE PROCEDURE sales_between(
    p_start DATE,
    p_end   DATE
)
BEGIN
    SELECT p.category, SUM(o.amount) AS sales
    FROM orders o
    JOIN products p ON p.product_id = o.product_id
    WHERE o.order_date BETWEEN p_start AND p_end
      AND o.status = 'Delivered'
    GROUP BY p.category
    ORDER BY sales DESC;
END //
DELIMITER ;

CALL sales_between(
  '2026-11-01', '2026-11-08');
-- Output:
-- +-------------+-------+
-- | category    | sales |
-- +-------------+-------+
-- | Fashion     | 62475 |
-- | Electronics | 47676 |
-- | Home        | 26782 |
-- | Grocery     | 14682 |
-- +-------------+-------+
-- Tip: Pass values in the same order as the parameters.


-- -----------------------------------------------------
-- Ex 5. Top N customers  (LIMIT with a parameter + JOIN)
-- -----------------------------------------------------
-- Marketing wants the top 3 today and maybe the top 10 tomorrow. Let the caller choose
-- the number.
DROP PROCEDURE IF EXISTS top_customers;

DELIMITER //
CREATE PROCEDURE top_customers(
    p_n INT
)
BEGIN
    SELECT c.customer_name,
           SUM(o.amount) AS total_spent
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_id, c.customer_name
    ORDER BY total_spent DESC
    LIMIT p_n;
END //
DELIMITER ;

CALL top_customers(3);
-- Output:
-- +----------------+-------------+
-- | customer_name  | total_spent |
-- +----------------+-------------+
-- | Diya Patel     |       34286 |
-- | Lata Choudhary |       26189 |
-- | Yash Agarwal   |       25483 |
-- +----------------+-------------+
-- Tip: LIMIT accepts an INT parameter inside a procedure.


-- -----------------------------------------------------
-- Ex 6. Sales of one month  (Parameter with MONTH())
-- -----------------------------------------------------
-- The founder asks how a month went. Pass the month number and get total orders and
-- sales.
DROP PROCEDURE IF EXISTS month_sales;

DELIMITER //
CREATE PROCEDURE month_sales(
    p_month INT
)
BEGIN
    SELECT COUNT(*)    AS orders,
           SUM(amount) AS sales
    FROM orders
    WHERE MONTH(order_date) = p_month
      AND status = 'Delivered';
END //
DELIMITER ;

CALL month_sales(11);
-- Output:
-- +--------+--------+
-- | orders | sales  |
-- +--------+--------+
-- |     69 | 179400 |
-- +--------+--------+
-- Tip: 11 is November. Try 9 and 10, then compare.


-- -----------------------------------------------------
-- Ex 7. Add 18% GST to a price  (Calculation, no table)
-- -----------------------------------------------------
-- Billing needs the GST and the final price for any amount. A procedure can calculate
-- without reading a table.
DROP PROCEDURE IF EXISTS add_gst;

DELIMITER //
CREATE PROCEDURE add_gst(
    p_price INT
)
BEGIN
    SELECT p_price AS price,
           ROUND(p_price * 0.18, 2) AS gst,
           ROUND(p_price * 1.18, 2) AS final_price;
END //
DELIMITER ;

CALL add_gst(1000);
-- Output:
-- +-------+--------+-------------+
-- | price | gst    | final_price |
-- +-------+--------+-------------+
-- |  1000 | 180.00 |     1180.00 |
-- +-------+--------+-------------+
-- Tip: A parameter works like a column in a calculation.


-- -----------------------------------------------------
-- Ex 8. Find the cancel rate  (DECLARE variables)
-- -----------------------------------------------------
-- What percent of a city's orders got cancelled? Store the counts in local variables,
-- then calculate.
DROP PROCEDURE IF EXISTS cancel_rate;

DELIMITER //
CREATE PROCEDURE cancel_rate(
    p_city VARCHAR(20)
)
BEGIN
    DECLARE v_total     INT;
    DECLARE v_cancelled INT;

    SELECT COUNT(*), SUM(status = 'Cancelled')
    INTO v_total, v_cancelled
    FROM orders
    WHERE city = p_city;

    SELECT v_total AS total,
           v_cancelled AS cancelled,
           ROUND(v_cancelled * 100 / v_total, 1)
               AS cancel_pct;
END //
DELIMITER ;

CALL cancel_rate('Patna');
-- Output:
-- +-------+-----------+------------+
-- | total | cancelled | cancel_pct |
-- +-------+-----------+------------+
-- |    27 |         5 |       18.5 |
-- +-------+-----------+------------+
-- Tip: DECLARE lines must come first, right after BEGIN.


-- -----------------------------------------------------
-- Ex 9. Did the city hit its target?  (IF ... ELSE)
-- -----------------------------------------------------
-- The sales head wants a plain answer, not just a number. IF lets the procedure make the
-- decision.
DROP PROCEDURE IF EXISTS check_target;

DELIMITER //
CREATE PROCEDURE check_target(
    p_city   VARCHAR(20),
    p_target INT
)
BEGIN
    DECLARE v_sales INT;

    SELECT SUM(amount) INTO v_sales
    FROM orders
    WHERE city = p_city AND status = 'Delivered';

    IF v_sales >= p_target THEN
        SELECT v_sales AS sales, 'Target met' AS result;
    ELSE
        SELECT v_sales AS sales, 'Below target' AS result;
    END IF;
END //
DELIMITER ;

CALL check_target('Jaipur', 100000);
CALL check_target('Patna', 100000);
-- Output:
-- +--------+------------+
-- | sales  | result     |
-- +--------+------------+
-- | 170712 | Target met |
-- +--------+------------+
-- +-------+--------------+
-- | sales | result       |
-- +-------+--------------+
-- | 46167 | Below target |
-- +-------+--------------+
-- Tip: Every IF block closes with END IF;


-- -----------------------------------------------------
-- Ex 10. Add a new customer  (INSERT inside a procedure)
-- -----------------------------------------------------
-- Procedures can change data too. This one adds a customer and then shows the new row.
DROP PROCEDURE IF EXISTS add_customer;

DELIMITER //
CREATE PROCEDURE add_customer(
    p_name   VARCHAR(40),
    p_age    INT,
    p_signup DATE
)
BEGIN
    INSERT INTO customers
        (customer_name, age, signup_date)
    VALUES
        (p_name, p_age, p_signup);

    SELECT *
    FROM customers
    WHERE customer_id = LAST_INSERT_ID();
END //
DELIMITER ;

CALL add_customer(
  'Mohit Arora', 27, '2026-12-01');
-- Output:
-- +-------------+---------------+------+-------------+
-- | customer_id | customer_name | age  | signup_date |
-- +-------------+---------------+------+-------------+
-- |          41 | Mohit Arora   |   27 | 2026-12-01  |
-- +-------------+---------------+------+-------------+
-- Tip: Each CALL adds a row. Run the dataset file to reset.


-- =====================================================
-- MANAGE YOUR PROCEDURES
-- =====================================================
-- See all procedures in this database
SHOW PROCEDURE STATUS WHERE Db = 'nyStoreCart';

-- See the code of one procedure
SHOW CREATE PROCEDURE city_sales;

-- Delete a procedure (remove the -- to run it)
-- DROP PROCEDURE IF EXISTS city_sales;
