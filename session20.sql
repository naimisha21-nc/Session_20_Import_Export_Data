-- Mini Project 1: Premium Product Identification

-- Q1. Find products priced above category average.
SELECT *
FROM products p
WHERE p.price > (
    SELECT AVG(p2.price)
    FROM products p2
    WHERE p2.category = p.category
);

select * from products;


-- Q2. Segment premium vs normal products.
SELECT
    p.product_id,
    p.product_name,
    p.price,
    CASE
        WHEN p.price > (
            SELECT AVG(p2.price)
            FROM products p2
            WHERE p2.category = p.category
        )
        THEN 'Premium'
        ELSE 'Normal'
    END AS product_segment
FROM products p;



-- Mini Project 2: Active Customer Analysis

-- Q1. Identify customers with orders.
SELECT *
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
);


-- Q2. Find customers without orders.
SELECT *
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
);


-- Q3. Find latest active customers.
SELECT
    c.customer_id,
    c.customer_name,
    MAX(o.order_date) AS latest_order_date
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY latest_order_date DESC;

-- Q1. Create CTE for delivered orders
WITH delivered_orders AS (
    SELECT o.*
    FROM orders o
    JOIN deliveries d
        ON o.order_id = d.order_id
    WHERE d.delivery_status = 'Delivered'
)
SELECT *
FROM delivered_orders;

DESCRIBE orders;
SHOW TABLES;
DESCRIBE deliveries;
select * from deliveries;


-- Q2. Count delivered orders using CTE
WITH delivered_orders AS (
    SELECT o.order_id
    FROM orders o
    JOIN deliveries d
        ON o.order_id = d.order_id
    WHERE d.delivery_status = 'Delivered'
)
SELECT COUNT(*) AS delivered_order_count
FROM delivered_orders;

-- Q3. Orders per payment method using CTE
WITH payment_orders AS (
    SELECT payment_method, order_id
    FROM orders
)
SELECT
    payment_method,
    COUNT(order_id) AS total_orders
FROM payment_orders
GROUP BY payment_method;


-- Q4. Customer order count using CTE
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT *
FROM customer_orders;


-- Q5. Products above average price using CTE
WITH average_price AS (
    SELECT AVG(price) AS avg_price
    FROM products
)
SELECT *
FROM products
WHERE price > (
    SELECT avg_price
    FROM average_price
);


-- Q6. Average delivery days using CTE
WITH payment_orders AS (
    SELECT order_id, payment_method
    FROM orders
)
SELECT
    payment_method,
    COUNT(order_id) AS total_orders
FROM payment_orders
GROUP BY payment_method;
DESCRIBE deliveries;


-- Q7. Multiple CTEs in one query
WITH customer_counts AS (
    SELECT COUNT(*) AS total_customers
    FROM customers
),
order_counts AS (
    SELECT COUNT(*) AS total_orders
    FROM orders
)
SELECT
    customer_counts.total_customers,
    order_counts.total_orders
FROM customer_counts
CROSS JOIN order_counts;


-- Q8. Replace subquery using CTE
WITH average_price AS (
    SELECT AVG(price) AS avg_price
    FROM products
)
SELECT p.*
FROM products p
CROSS JOIN average_price a
WHERE p.price > a.avg_price;


-- Q9. Sort CTE result
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(order_id) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT *
FROM customer_orders
ORDER BY total_orders DESC;


-- Q10. Join inside CTE
WITH customer_order_details AS (
    SELECT
        c.customer_id,
        c.customer_name,
        o.order_id
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
)
SELECT *
FROM customer_order_details;


-- Q11. Create KPI report using CTE
WITH
customer_kpi AS (
    SELECT COUNT(*) AS total_customers
    FROM customers
),
order_kpi AS (
    SELECT COUNT(*) AS total_orders
    FROM orders
),
delivery_kpi AS (
    SELECT COUNT(DISTINCT order_id) AS delivered_orders
    FROM deliveries
    WHERE delivery_status = 'Delivered'
)
SELECT
    customer_kpi.total_customers,
    order_kpi.total_orders,
    delivery_kpi.delivered_orders
FROM customer_kpi
CROSS JOIN order_kpi
CROSS JOIN delivery_kpi;


-- Q12. Recursive CTE to generate numbers
WITH RECURSIVE numbers AS (
    SELECT 1 AS num

    UNION ALL

    SELECT num + 1
    FROM numbers
    WHERE num < 10
)
SELECT num
FROM numbers;


-- Mini Project 1: Flipkart KPI Layer
WITH
customer_kpi AS (
    SELECT COUNT(*) AS total_customers
    FROM customers
),
order_kpi AS (
    SELECT COUNT(*) AS total_orders
    FROM orders
),
delivery_kpi AS (
    SELECT COUNT(DISTINCT order_id) AS delivered_orders
    FROM deliveries
    WHERE delivery_status = 'Delivered'
)
SELECT
    customer_kpi.total_customers,
    order_kpi.total_orders,
    delivery_kpi.delivered_orders
FROM customer_kpi
CROSS JOIN order_kpi
CROSS JOIN delivery_kpi;

-- Mini Project 2: Customer Activity Segmentation
-- Q1. Customers with orders
WITH customer_orders AS (
    SELECT DISTINCT customer_id
    FROM orders
)
SELECT c.*
FROM customers c
JOIN customer_orders co
    ON c.customer_id = co.customer_id;


-- Q2. Customers without orders
WITH customer_orders AS (
    SELECT DISTINCT customer_id
    FROM orders
)
SELECT c.*
FROM customers c
LEFT JOIN customer_orders co
    ON c.customer_id = co.customer_id
WHERE co.customer_id IS NULL;


-- Q3. Order count per customer
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT
    c.customer_id,
    c.customer_name,
    COALESCE(co.total_orders, 0) AS total_orders
FROM customers c
LEFT JOIN customer_orders co
    ON c.customer_id = co.customer_id;


-- Mini Project 3: Product Price Benchmark
-- Q1. Category average price
WITH category_average AS (
    SELECT
        category,
        AVG(price) AS avg_price
    FROM products
    GROUP BY category
)
SELECT *
FROM category_average;


-- Q2. Products above benchmark
WITH category_average AS (
    SELECT
        category,
        AVG(price) AS avg_price
    FROM products
    GROUP BY category
)
SELECT
    p.*,
    ca.avg_price AS category_avg_price
FROM products p
JOIN category_average ca
    ON p.category = ca.category
WHERE p.price > ca.avg_price;


-- Mini Project 4: Delivery Performance Report
-- Q1. Delivered orders
WITH delivered_orders AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.product_id,
        o.seller_id,
        o.payment_method,
        o.order_date,
        d.delivery_status,
        d.delivery_partner,
        d.delivery_city
    FROM orders o
    JOIN deliveries d
        ON o.order_id = d.order_id
    WHERE d.delivery_status = 'Delivered'
)
SELECT *
FROM delivered_orders;

-- Q2. Average delivery days
WITH delivery_time AS (
    SELECT
        DATEDIFF(delivery_date, order_date) AS delivery_days
    FROM orders
    WHERE status = 'Delivered'
)
SELECT AVG(delivery_days) AS avg_delivery_days
FROM delivery_time;


-- Q3. Fast vs slow delivery classification
WITH delivery_report AS (
    SELECT
        o.order_id,
        o.order_date,
        d.delivery_status,
        d.delivery_partner,
        d.delivery_city
    FROM orders o
    JOIN deliveries d
        ON o.order_id = d.order_id
)
SELECT
    *,
    CASE
        WHEN delivery_status = 'Delivered'
            THEN 'Delivered'
        ELSE 'Not Delivered'
    END AS delivery_category
FROM delivery_report;

-- 1. Show average product price with each product
SELECT
    product_id,
    product_name,
    price,
    AVG(price) OVER () AS average_price
FROM products;

-- 2. Average price per category using window function
SELECT
    product_id,
    product_name,
    category,
    price,
    AVG(price) OVER (
        PARTITION BY category
    ) AS category_avg_price
FROM products;


-- 3. Count products per category using window function
SELECT
    product_id,
    product_name,
    category,
    COUNT(*) OVER (
        PARTITION BY category
    ) AS total_products
FROM products;

-- 4. Show total orders per customer (row-level)
SELECT
    order_id,
    customer_id,
    order_date,
    COUNT(*) OVER (
        PARTITION BY customer_id
    ) AS total_orders
FROM orders;


-- 5. Compare price vs category average
SELECT
    product_id,
    product_name,
    category,
    price,
    AVG(price) OVER (
        PARTITION BY category
    ) AS category_avg_price,
    price - AVG(price) OVER (
        PARTITION BY category
    ) AS price_difference
FROM products;


-- 6. Show average delivery days per partner
DESCRIBE deliveries;


SELECT
    delivery_partner,
    delivery_id,
    delivery_city,
    AVG(delivery_city) OVER (
        PARTITION BY delivery_partner
    ) AS avg_delivery_city
FROM deliveries;


-- 7. Show category stock value
SELECT
    product_id,
    product_name,
    category,
    price,
    stock,
    price * stock_quantity AS stock_value,
    SUM(price * stock) OVER (
        PARTITION BY category
    ) AS category_stock_value
FROM products;


-- 8. Window function without PARTITION BY
SELECT
    product_id,
    product_name,
    price,
    AVG(price) OVER () AS overall_avg_price
FROM products;

-- 9. Use window function with JOIN
SELECT
    o.order_id,
    o.customer_id,
    o.payment_method,
    d.delivery_status,
    COUNT(*) OVER (
        PARTITION BY o.customer_id
    ) AS customer_total_orders
FROM orders o
LEFT JOIN deliveries d
    ON o.order_id = d.order_id;


-- 10. Filter rows using window output
WITH product_analysis AS (
    SELECT
        product_id,
        product_name,
        price,
        AVG(price) OVER () AS avg_price
    FROM products
)
SELECT *
FROM product_analysis
WHERE price > avg_price;


-- 11. Window function vs GROUP BY example
-- Window Function:
SELECT
    product_id,
    category,
    price,
    AVG(price) OVER (
        PARTITION BY category
    ) AS avg_price
FROM products;


-- GROUP BY:
SELECT
    category,
    AVG(price) AS avg_price
FROM products
GROUP BY category;



-- 12. Create inventory analytics query
SELECT
    product_id,
    product_name,
    category,
    price,
    stock_quantity,
    price * stock_quantity AS stock_value,
    SUM(stock_quantity) OVER (
        PARTITION BY category
    ) AS category_total_stock,
    AVG(price) OVER (
        PARTITION BY category
    ) AS category_avg_price
FROM products;

select * from products;

-- Mini Project 1: Product Price Intelligence
-- Requirements:
-- Show product price
-- Category average price
--  Difference from average
SELECT
    product_id,
    product_name,
    category,
    price,
    AVG(price) OVER (
        PARTITION BY category
    ) AS category_avg_price,
    price - AVG(price) OVER (
        PARTITION BY category
    ) AS difference_from_average
FROM products;


-- Mini Project 2: Customer Order Strength
-- A. Order count per customer (row-level)
SELECT
    order_id,
    customer_id,
    order_date,
    COUNT(*) OVER (
        PARTITION BY customer_id
    ) AS customer_order_count
FROM orders;


-- B. Identify repeat customers
WITH customer_activity AS (
    SELECT
        customer_id,
        COUNT(*) OVER (
            PARTITION BY customer_id
        ) AS total_orders
    FROM orders
)
SELECT DISTINCT
    customer_id,
    total_orders
FROM customer_activity
WHERE total_orders >= 2;

-- 1. Rank products by price
SELECT
    product_id,
    product_name,
    price,
    RANK() OVER (ORDER BY price DESC) AS product_rank
FROM products;


-- 2. Dense rank products by price
SELECT
    product_id,
    product_name,
    price,
    DENSE_RANK() OVER (
        ORDER BY price DESC
    ) AS dense_rank_value
FROM products;

-- 3. Assign row number to products
SELECT
    product_id,
    product_name,
    price,
    ROW_NUMBER() OVER (ORDER BY price DESC) AS row_num
FROM products;


-- 4. Rank products per category
SELECT
    product_id,
    product_name,
    category,
    price,
    RANK() OVER (
        PARTITION BY category
        ORDER BY price DESC
    ) AS category_rank
FROM products;


-- 5. Top 3 products per category
WITH ranked_products AS (
    SELECT
        product_id,
        product_name,
        category,
        price,
        RANK() OVER (
            PARTITION BY category
            ORDER BY price DESC
        ) AS product_rank
    FROM products
)
SELECT *
FROM ranked_products
WHERE product_rank <= 3;


-- 6. Rank customers by order count
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT
    customer_id,
    total_orders,
    RANK() OVER (
        ORDER BY total_orders DESC
    ) AS customer_rank
FROM customer_orders;


-- 7. Rank deliveries by speed
SELECT
    delivery_id,
    order_id,
    delivery_partner,
    delivery_city,
    RANK() OVER (
        ORDER BY delivery_city ASC
    ) AS speed_rank
FROM deliveries;

select * from deliveries;

-- 8. Ranking without PARTITION BY
SELECT
    product_id,
    product_name,
    price,
    DENSE_RANK() OVER (
        ORDER BY price DESC
    ) AS overall_rank
FROM products;


-- 9. Ranking with JOIN
SELECT
    o.order_id,
    o.customer_id,
    o.payment_method,
    d.delivery_status,
    RANK() OVER (
        PARTITION BY o.customer_id
        ORDER BY o.order_date DESC
    ) AS customer_order_rank
FROM orders o
LEFT JOIN deliveries d
    ON o.order_id = d.order_id;


-- 10. Compare RANK vs DENSE_RANK output
SELECT
    product_id,
    product_name,
    price,
    RANK() OVER (
        ORDER BY price DESC
    ) AS rank_value,
    DENSE_RANK() OVER (
        ORDER BY price DESC
    ) AS dense_rank_value
FROM products;


-- 11. Create leaderboard query
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT
    customer_id,
    total_orders,
    DENSE_RANK() OVER (
        ORDER BY total_orders DESC
    ) AS leaderboard_rank
FROM customer_orders
ORDER BY leaderboard_rank, customer_id;



-- Mini Project 1: Category Leaderboard
WITH category_leaderboard AS (
    SELECT
        product_id,
        product_name,
        category,
        price,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY price DESC
        ) AS price_rank
    FROM products
)
SELECT *
FROM category_leaderboard
WHERE price_rank <= 3
ORDER BY category, price_rank;


-- Mini Project 2: Customer Power Users
-- A. Rank customers by number of orders
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT
    customer_id,
    total_orders,
    DENSE_RANK() OVER (
        ORDER BY total_orders DESC
    ) AS customer_rank
FROM customer_orders
ORDER BY customer_rank;


-- B. Identify top buyers
WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY customer_id
),
ranked_customers AS (
    SELECT
        customer_id,
        total_orders,
        DENSE_RANK() OVER (
            ORDER BY total_orders DESC
        ) AS customer_rank
    FROM customer_orders
)
SELECT *
FROM ranked_customers
WHERE customer_rank <= 3
ORDER BY customer_rank;


-- Mini Project 3: Delivery Performance Ranking
-- A. Fastest delivery partners
WITH partner_speed AS (
    SELECT
        delivery_partner,
        AVG(delivery_city) AS avg_delivery_city
    FROM deliveries
    GROUP BY delivery_partner
)
SELECT
    delivery_partner,
    avg_delivery_city,
    RANK() OVER (
        ORDER BY avg_delivery_city ASC
    ) AS speed_rank
FROM partner_speed
ORDER BY speed_rank;


-- B. Order-wise delivery ranking
SELECT
    delivery_id,
    order_id,
    delivery_partner,
    delivery_city,
    RANK() OVER (
        PARTITION BY delivery_partner
        ORDER BY delivery_city ASC
    ) AS partner_delivery_rank
FROM deliveries;

-- 1. Extract year from orders
SELECT
    order_id,
    order_date,
    YEAR(order_date) AS order_year
FROM orders;


-- 2. Extract month from orders
SELECT
    order_id,
    order_date,
    MONTH(order_date) AS order_month
FROM orders;


SELECT
    order_id,
    order_date,
    MONTHNAME(order_date) AS month_name
FROM orders;


-- 3. Show today's date
SELECT CURDATE() AS today_date;


-- 4. Add 10 days to order date
SELECT
    order_id,
    order_date,
    DATE_ADD(order_date, INTERVAL 10 DAY) AS date_after_10_days
FROM orders;


-- 5. Find orders from last 15 days
SELECT *
FROM orders
WHERE order_date >= DATE_SUB(CURDATE(), INTERVAL 15 DAY)
  AND order_date <= CURDATE();


-- 6. Calculate days since each order
SELECT
    order_id,
    order_date,
    DATEDIFF(CURDATE(), order_date) AS days_since_order
FROM orders;


-- 7. Count orders per month
SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY order_year, order_month;


-- 8. Find oldest order
SELECT *
FROM orders
WHERE order_date IS NOT NULL
ORDER BY order_date ASC
LIMIT 1;


-- 9. Find most recent order
SELECT *
FROM orders
WHERE order_date IS NOT NULL
ORDER BY order_date DESC
LIMIT 1;


-- 10. Calculate average delivery days
SELECT
    AVG(DATEDIFF(d.delivery_city, o.order_date))
        AS avg_delivery_city
FROM orders o
JOIN deliveries d
    ON o.order_id = d.order_id
WHERE d.delivery_city IS NOT NULL;


-- 11. Show orders in January
SELECT *
FROM orders
WHERE MONTH(order_date) = 1;


SELECT *
FROM orders
WHERE MONTH(order_date) = 1
  AND YEAR(order_date) = 2026;


-- 12. Find orders placed this year
SELECT *
FROM orders
WHERE YEAR(order_date) = YEAR(CURDATE());


-- Mini Project 1: Monthly Order Dashboard
-- A. Orders per month
SELECT
    YEAR(order_date) AS order_year,
    MONTH(order_date) AS order_month,
    COUNT(*) AS total_orders
FROM orders
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY order_year, order_month;


-- B. Latest month sales
SELECT
    YEAR(o.order_date) AS order_year,
    MONTH(o.order_date) AS order_month,
    SUM(p.price) AS estimated_sales
FROM orders o
JOIN products p
    ON o.product_id = p.product_id
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY order_year DESC, order_month DESC
LIMIT 1;


-- C. Growth trend
WITH monthly_orders AS (
    SELECT
        YEAR(order_date) AS order_year,
        MONTH(order_date) AS order_month,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY YEAR(order_date), MONTH(order_date)
)
SELECT
    order_year,
    order_month,
    total_orders,
    LAG(total_orders) OVER (
        ORDER BY order_year, order_month
    ) AS previous_month_orders
FROM monthly_orders
ORDER BY order_year, order_month;


-- Mini Project 2: Delivery SLA Report
-- A. Average delivery days
SELECT
    d.delivery_partner,
    AVG(DATEDIFF(d.delivery_city, o.order_date))
        AS avg_delivery_days
FROM orders o
JOIN deliveries d
    ON o.order_id = d.order_id
WHERE d.delivery_city IS NOT NULL
GROUP BY d.delivery_partner;


-- B. Fast vs slow deliveries
SELECT
    delivery_id,
    order_id,
    delivery_partner,
    DATEDIFF(delivery_city, order_date) AS delivery_days,
    CASE
        WHEN DATEDIFF(delivery_city, order_date) <= 3
            THEN 'Fast'
        ELSE 'Slow'
    END AS delivery_speed
FROM deliveries
JOIN orders USING (order_id)
WHERE delivery_city IS NOT NULL;


-- C. Delay classification
SELECT
    delivery_id,
    order_id,
    delivery_partner,
    DATEDIFF(delivery_city, order_date) AS delivery_days,
    CASE
        WHEN DATEDIFF(delivery_city, order_date) <= 3
            THEN 'On Time'
        ELSE 'Delayed'
    END AS delay_status
FROM deliveries
JOIN orders USING (order_id)
WHERE delivery_city IS NOT NULL;


-- Mini Project 3: Customer Recency Analysis
-- A. Days since last order
SELECT
    c.customer_id,
    MAX(o.order_date) AS last_order_date,
    DATEDIFF(
        CURDATE(),
        MAX(o.order_date)
    ) AS days_since_last_order
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_id;


-- B. Active vs inactive customers
WITH customer_recency AS (
    SELECT
        c.customer_id,
        MAX(o.order_date) AS last_order_date
    FROM customers c
    LEFT JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_id
)
SELECT
    customer_id,
    last_order_date,
    CASE
        WHEN last_order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
            THEN 'Active'
        ELSE 'Inactive'
    END AS customer_status
FROM customer_recency;

-- 1. Concatenate name & email
SELECT
    customer_id,
    CONCAT(customer_name, ' - ', email) AS customer_details
FROM customers;


-- 2. Convert all product names to uppercase
SELECT
    product_id,
    UPPER(product_name) AS uppercase_name
FROM products;


-- 3. Extract first 4 letters of product name
SELECT
    product_name,
    LEFT(product_name, 4) AS first_four_letters
FROM products;


-- 4. Extract last 3 letters
SELECT
    product_name,
    RIGHT(product_name, 3) AS last_three_letters
FROM products;


-- 5. Replace COD with Cash
SELECT
    order_id,
    payment_method,
    REPLACE(payment_method, 'COD', 'Cash') AS updated_payment
FROM orders;


-- 6. Trim spaces from names
SELECT
    customer_id,
    TRIM(customer_name) AS cleaned_name
FROM customers;


-- 7. Count length of seller names
SELECT
    seller_id,
    seller_name,
    LENGTH(seller_name) AS name_length
FROM sellers;


-- 8. Extract email domain
SELECT
    customer_id,
    email,
    SUBSTRING_INDEX(email, '@', -1) AS email_domain
FROM customers;


-- 9. Create short product code
SELECT
    product_id,
    product_name,
    CONCAT(UPPER(LEFT(product_name, 3)), product_id) AS product_code
FROM products;


-- 10. Combine category + price
SELECT
    product_id,
    CONCAT(category, ' - ₹', price) AS category_price
FROM products;


-- 11. Standardize payment method to lowercase
SELECT
    order_id,
    LOWER(TRIM(payment_method)) AS standardized_payment
FROM orders;


-- 12. Format name properly
SELECT
    customer_id,
    CONCAT(
        UPPER(LEFT(TRIM(customer_name), 1)),
        LOWER(SUBSTRING(TRIM(customer_name), 2))
    ) AS formatted_name
FROM customers;


-- Mini Project 1: Customer Data Cleaning
-- A. Standardize names
SELECT
    customer_id,
    CONCAT(
        UPPER(LEFT(TRIM(customer_name), 1)),
        LOWER(SUBSTRING(TRIM(customer_name), 2))
    ) AS standardized_name
FROM customers;


-- B. Extract email domains
SELECT
    customer_id,
    email,
    SUBSTRING_INDEX(TRIM(email), '@', -1) AS email_domain
FROM customers
WHERE email IS NOT NULL
  AND email LIKE '%@%';


-- C. Remove extra spaces
SELECT
    customer_id,
    customer_name,
    TRIM(customer_name) AS cleaned_name
FROM customers;


-- Mini Project 2: Product Code Generator
SELECT
    product_id,
    product_name,
    price,
    CONCAT(
        UPPER(LEFT(TRIM(product_name), 3)),
        '-',
        CAST(price AS CHAR)
    ) AS product_code
FROM products;

-- Mini Project 3: Marketing Segmentation
-- A. Group customers by email domain
SELECT
    SUBSTRING_INDEX(TRIM(email), '@', -1) AS email_domain,
    COUNT(*) AS total_customers
FROM customers
WHERE email IS NOT NULL
  AND email LIKE '%@%'
GROUP BY SUBSTRING_INDEX(TRIM(email), '@', -1)
ORDER BY total_customers DESC;


-- B. Identify top domain users
WITH domain_counts AS (
    SELECT
        SUBSTRING_INDEX(TRIM(email), '@', -1) AS email_domain,
        COUNT(*) AS total_customers
    FROM customers
    WHERE email IS NOT NULL
      AND email LIKE '%@%'
    GROUP BY SUBSTRING_INDEX(TRIM(email), '@', -1)
)
SELECT
    email_domain,
    total_customers,
    DENSE_RANK() OVER (
        ORDER BY total_customers DESC
    ) AS domain_rank
FROM domain_counts
ORDER BY domain_rank;

