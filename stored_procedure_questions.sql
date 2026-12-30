-- =====================================================
-- Stored Procedures : 10 PRACTICE QUESTIONS
-- Run nystorecart_dataset.sql again before you start, so the outputs match.
-- Q1-Q5 : Basic      Q6-Q10 : Business problems
-- Tables : customers, products, orders
-- "Sales" always means orders with status = 'Delivered'
-- Write DELIMITER // before and DELIMITER ; after each procedure.
-- =====================================================
USE nyStoreCart;


-- =====================================================
-- PART A : BASIC
-- =====================================================

-- -----------------------------------------------------
-- Q1. Premium products list  (No parameters)
-- -----------------------------------------------------
-- Manish, Catalogue Manager: "I want the list of our costly products, 2500 rupees and
-- above, any time I need it."
-- Task:
--   - Create premium_products with no parameters
--   - Show product_name, category, price
--   - Keep products with price 2500 or more
--   - Sort by price, highest first
-- Hint: Same shape as Example 1. Use the products table.
-- Test it with:
--   CALL premium_products();
-- Expected output:
-- +---------------+-------------+-------+
-- | product_name  | category    | price |
-- +---------------+-------------+-------+
-- | Silk Saree    | Fashion     |  3999 |
-- | Smart Watch   | Electronics |  3499 |
-- | Mixer Grinder | Home        |  3299 |
-- +---------------+-------------+-------+

-- Write your answer here:



-- -----------------------------------------------------
-- Q2. Sales by category  (JOParameter + GROUP BY)
-- -----------------------------------------------------
-- Farah, Category Head: "Which category brings in the most money? I ask this every
-- week."
-- Task:
--   - Create category_sales with no parameters
--   - Show category and sales (total amount)
--   - Count delivered orders only
--   - Sort by sales, highest first
-- Hint: category is in products, so JOIN orders with products on product_id.
-- Test it with:
--   CALL category_sales();
-- Expected output:
-- +-------------+--------+
-- | category    | sales  |
-- +-------------+--------+
-- | Electronics | 152830 |
-- | Fashion     | 147833 |
-- | Home        |  77445 |
-- | Grocery     |  41900 |
-- +-------------+--------+

-- Write your answer here:



-- -----------------------------------------------------
-- Q3. Products of one category  (One parameter)
-- -----------------------------------------------------
-- Sneha, Website Team: "When a visitor opens a category page, we need only that
-- category's products."
-- Task:
--   - Create products_by_category
--   - Take one parameter: p_category
--   - Show product_id, product_name, price
--   - Sort by price, lowest first
-- Hint: Example 3, with p_category VARCHAR(20).
-- Test it with:
--   CALL products_by_category('Electronics');
-- Expected output:
-- +------------+-------------------+-------+
-- | product_id | product_name      | price |
-- +------------+-------------------+-------+
-- |          8 | Power Bank        |  1299 |
-- |          5 | Wireless Earbuds  |  1999 |
-- |          7 | Bluetooth Speaker |  2299 |
-- |          6 | Smart Watch       |  3499 |
-- +------------+-------------------+-------+

-- Write your answer here:



-- -----------------------------------------------------
-- Q4. Orders above an amount  (Number parameter)
-- -----------------------------------------------------
-- Sameer, Customer Care: "I call customers with big orders first. The cut-off amount
-- changes every day."
-- Task:
--   - Create orders_above
--   - Take one parameter: p_min (INT)
--   - Show order_id, city, amount
--   - Keep delivered orders with amount p_min or more
--   - Sort by amount (highest first), then order_id
-- Hint: Use amount >= p_min in the WHERE.
-- Test it with:
--   CALL orders_above(6500);
-- Expected output:
-- +----------+--------+--------+
-- | order_id | city   | amount |
-- +----------+--------+--------+
-- |       81 | Indore |  11997 |
-- |      166 | Jaipur |  11997 |
-- |        9 | Jaipur |  10497 |
-- |      175 | Jaipur |   7998 |
-- |       40 | Patna  |   6998 |
-- |       69 | Indore |   6998 |
-- +----------+--------+--------+

-- Write your answer here:



-- -----------------------------------------------------
-- Q5. Count a city's orders  (COUNT with a parameter)
-- -----------------------------------------------------
-- Ankita, City Lead: "Give me just one number: how many orders did my city get, in any
-- status?"
-- Task:
--   - Create count_orders
--   - Take one parameter: p_city
--   - Count all orders of that city
--   - Name the output column total_orders
-- Hint: Use COUNT(*) and WHERE city = p_city. No GROUP BY needed.
-- Test it with:
--   CALL count_orders('Indore');
-- Expected output:
-- +--------------+
-- | total_orders |
-- +--------------+
-- |           14 |
-- +--------------+

-- Write your answer here:



-- =====================================================
-- PART B : BUSINESS PROBLEMS
-- =====================================================

-- -----------------------------------------------------
-- Q6. City report card  (Parameter + JOParameter + GROUP BY)
-- -----------------------------------------------------
-- Karan, Regional Manager: "Before each city meeting, I need that city's sales split by
-- category."
-- Task:
--   - Create city_report with parameter p_city
--   - Show category, orders (count), sales
--   - Count delivered orders only
--   - Sort by sales, highest first
-- Hint: Take the JOIN from Example 4 and add WHERE city = p_city.
-- Test it with:
--   CALL city_report('Indore');
-- Expected output:
-- +-------------+--------+-------+
-- | category    | orders | sales |
-- +-------------+--------+-------+
-- | Electronics |      4 | 15493 |
-- | Fashion     |      3 | 14395 |
-- | Grocery     |      4 |  4295 |
-- +-------------+--------+-------+

-- Write your answer here:



-- -----------------------------------------------------
-- Q7. Festival discount  (Two parameters + calculation)
-- -----------------------------------------------------
-- Priya, Marketing: "Each sale has a different discount. Give me the discount and the
-- final price."
-- Task:
--   - Create apply_discount
--   - Take two parameters: p_price INT, p_percent INT
--   - Show price, discount and final_price
--   - Round discount and final_price to 2 decimals
-- Hint: Discount = p_price * p_percent / 100. See Example 7.
-- Test it with:
--   CALL apply_discount(2000, 15);
-- Expected output:
-- +-------+----------+-------------+
-- | price | discount | final_price |
-- +-------+----------+-------------+
-- |  2000 |   300.00 |     1700.00 |
-- +-------+----------+-------------+

-- Write your answer here:



-- -----------------------------------------------------
-- Q8. Money lost to cancellations  (DECLARE variables)
-- -----------------------------------------------------
-- Vikas, Finance Head: "How much order value did a city lose to cancelled orders, and
-- what percent is that?"
-- Task:
--   - Create lost_sales with parameter p_city
--   - DECLARE v_total: amount of all orders
--   - DECLARE v_lost: amount of cancelled orders
--   - Show total_value, lost_value, lost_pct (1 decimal)
-- Hint: Two SELECT ... INTO queries, one for each variable. See Example 8.
-- Test it with:
--   CALL lost_sales('Patna');
-- Expected output:
-- +-------------+------------+----------+
-- | total_value | lost_value | lost_pct |
-- +-------------+------------+----------+
-- |       64058 |      13293 |     20.8 |
-- +-------------+------------+----------+

-- Write your answer here:



-- -----------------------------------------------------
-- Q9. Gold, Silver or Regular customer  (IF ... ELSEIF)
-- -----------------------------------------------------
-- Neeraj, CRM Manager: "Tag a customer by total spending, so my team knows which gift to
-- send."
-- Task:
--   - Create customer_level with parameter p_customer_id
--   - Add up the customer's delivered orders
--   - 20000 or more: 'Gold'. 5000 or more: 'Silver'
--   - Anything less: 'Regular'
--   - Show total_spent and level
-- Hint: New word: ELSEIF condition THEN. It goes between IF and ELSE.
-- Test it with:
--   CALL customer_level(2);
--   CALL customer_level(17);
-- Expected output:
-- +-------------+-------+
-- | total_spent | level |
-- +-------------+-------+
-- |       34286 | Gold  |
-- +-------------+-------+
-- +-------------+--------+
-- | total_spent | level  |
-- +-------------+--------+
-- |       10142 | Silver |
-- +-------------+--------+

-- Write your answer here:



-- -----------------------------------------------------
-- Q10. Update an order's status  (UPDATE inside a procedure)
-- -----------------------------------------------------
-- Ritu, Delivery Manager: "Order 195 has reached the customer. Let me change a status
-- with one CALL."
-- Task:
--   - Create update_status
--   - Take p_order_id INT and p_status VARCHAR(15)
--   - UPDATE the status of that order
--   - Then show order_id, city, status
-- Hint: Always use WHERE order_id = p_order_id, or every row changes.
-- Test it with:
--   CALL update_status(195, 'Delivered');
-- Expected output:
-- +----------+-------+-----------+
-- | order_id | city  | status    |
-- +----------+-------+-----------+
-- |      195 | Patna | Delivered |
-- +----------+-------+-----------+

-- Write your answer here:


