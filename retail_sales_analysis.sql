-- Retail Sales Analysis (PostgreSQL)

-- ============================================================
-- SETUP AND CLEANING
-- Run once, right after importing retail_sales.csv,
-- with sale_date imported as text (DD-MM-YYYY).
-- ============================================================

ALTER TABLE retail_sales
ALTER COLUMN sale_date TYPE DATE
USING TO_DATE(sale_date, 'DD-MM-YYYY');

-- Merge the two sets of gender labels
UPDATE retail_sales
SET gender = CASE gender
                 WHEN 'M' THEN 'Male'
                 WHEN 'F' THEN 'Female'
                 ELSE gender
             END;

-- Rows with no sale amount are kept in the table.
-- Sales counts below use COUNT(total_sale), which skips them.

-- ============================================================
-- ANALYSIS
-- ============================================================

-- Q1. All sales made on 5 November 2022
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';

-- Q2. Clothing sales with quantity above 2 in November 2022
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantiy > 2
  AND sale_date >= '2022-11-01'
  AND sale_date <  '2022-12-01';

-- Q3. Revenue and transactions by category
SELECT category,
       SUM(total_sale)   AS total_sales,
       COUNT(total_sale) AS total_orders
FROM retail_sales
GROUP BY category
ORDER BY total_sales DESC;

-- Q4. Average age per Beauty transaction
SELECT ROUND(AVG(age), 2) AS avg_beauty_age
FROM retail_sales
WHERE category = 'Beauty';

-- Q5. Transactions above 1000
SELECT *
FROM retail_sales
WHERE total_sale > 1000
ORDER BY total_sale DESC;

-- Q6. Transactions by category and gender
SELECT category,
       gender,
       COUNT(total_sale) AS total_transactions
FROM retail_sales
GROUP BY category, gender
ORDER BY category, gender;

-- Q7. Best-selling month in each year
WITH monthly_sales AS (
    SELECT EXTRACT(YEAR FROM sale_date)  AS year,
           EXTRACT(MONTH FROM sale_date) AS month,
           SUM(total_sale)               AS total_sales,
           RANK() OVER (PARTITION BY EXTRACT(YEAR FROM sale_date)
                        ORDER BY SUM(total_sale) DESC) AS ranking
    FROM retail_sales
    GROUP BY 1, 2
)
SELECT *
FROM monthly_sales
WHERE ranking = 1
ORDER BY year;

-- Q8. Top 5 customer IDs by total sales
SELECT customer_id,
       SUM(total_sale) AS total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY total_sales DESC NULLS LAST
LIMIT 5;

-- Q9. Unique customer IDs per category
SELECT category,
       COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales
GROUP BY category;

-- Q10. Transactions by shift
SELECT CASE
           WHEN sale_time::time < '12:00' THEN 'Morning'
           WHEN sale_time::time < '18:00' THEN 'Afternoon'
           ELSE 'Evening'
       END AS shift,
       COUNT(total_sale) AS total_orders
FROM retail_sales
GROUP BY shift
ORDER BY total_orders DESC;

-- Q11. Yearly KPIs
SELECT EXTRACT(YEAR FROM sale_date)       AS year,
       SUM(total_sale)                    AS revenue,
       COUNT(total_sale)                  AS transactions,
       SUM(quantiy)                       AS units_sold,
       ROUND(AVG(total_sale)::numeric, 2) AS avg_order_value
FROM retail_sales
GROUP BY year
ORDER BY year;

-- Q12. Year-over-year percentage change
WITH yearly AS (
    SELECT EXTRACT(YEAR FROM sale_date) AS year,
           SUM(total_sale)::numeric     AS revenue,
           COUNT(total_sale)            AS transactions,
           AVG(total_sale)::numeric     AS avg_order_value
    FROM retail_sales
    GROUP BY year
)
SELECT year,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY year))
             / LAG(revenue) OVER (ORDER BY year), 1) AS revenue_pct_change,
       ROUND(100.0 * (transactions - LAG(transactions) OVER (ORDER BY year))
             / LAG(transactions) OVER (ORDER BY year), 1) AS transactions_pct_change,
       ROUND(100.0 * (avg_order_value - LAG(avg_order_value) OVER (ORDER BY year))
             / LAG(avg_order_value) OVER (ORDER BY year), 1) AS aov_pct_change
FROM yearly
ORDER BY year;
