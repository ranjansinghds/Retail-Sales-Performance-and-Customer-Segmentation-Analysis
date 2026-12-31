-- 01. Checking top 10 customers by revenue in each country

WITH customer_country_sales AS (
    SELECT country, customer_id, COUNT(DISTINCT invoice) AS total_orders,
        SUM(quantity) AS total_quantity_purchased, SUM(quantity * price) AS total_revenue

        FROM public.valid_sales

        WHERE quantity > 0
            AND price > 0
            AND customer_id IS NOT NULL 

        GROUP BY country, customer_id
),

ranked_customers AS (
    SELECT country, customer_id, total_orders, total_quantity_purchased, total_revenue,

        ROW_NUMBER() OVER(
            PARTITION BY country
            ORDER BY total_revenue DESC
        ) AS customer_rank

    FROM customer_country_sales
    )

SELECT country, customer_rank, customer_id, total_orders, total_quantity_purchased,
    ROUND(total_revenue, 2) AS total_revenue

FROM ranked_customers
WHERE customer_rank <= 10
ORDER BY country, customer_rank;


-- 02. Checking top 20 Customers by revenue overall

SELECT customer_id, COUNT(DISTINCT invoice) AS total_orders,
    SUM(quantity) AS total_quantity_purchased, 
    ROUND(SUM(quantity * price), 2) AS total_revenue

FROM public.valid_sales
WHERE quantity > 0
    AND price > 0
    AND customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY total_revenue DESC
LIMIT 20;


-- 03. Checking top 20 customers by number of orders

SELECT customer_id, COUNT(DISTINCT invoice) AS total_orders,
    SUM(quantity) AS total_quantity_purchased,
    ROUND(SUM(quantity * price), 2) AS total_revenue

FROM public.valid_sales

WHERE quantity > 0
    AND price > 0
    AND customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY total_orders DESC
LIMIT 20;


-- 04. Checking top 20 customer by average order value
-- Which customers spend the most money on average per order? BQ

SELECT customer_id, COUNT(DISTINCT invoice) AS total_orders,
    ROUND(SUM(quantity * price), 2) AS total_revenue,
    ROUND(
        SUM(quantity * price) / NULLIF(COUNT(DISTINCT invoice), 0), 2
    ) AS average_order_value

FROM public.valid_sales
WHERE quantity > 0
    AND price > 0
    AND customer_id IS NOT NULL
GROUP BY customer_id
HAVING COUNT(DISTINCT invoice) >=5
ORDER BY average_order_value DESC
LIMIT 20;


-- 05. Checking top 20 Most recently active customers
-- Which customers have purchased most recently?  BQ

WITH customer_metrics AS (
    SELECT customer_id, MAX(invoice_date) AS last_purchase_date,
        COUNT(DISTINCT invoice) AS total_orders, 
        SUM(quantity * price) AS total_revenue

    FROM public.valid_sales
    WHERE quantity > 0
        AND price > 0
        AND customer_id IS NOT NULL

    GROUP BY customer_id
),
reference_date AS (
    SELECT MAX(invoice_date)::DATE + 1 AS analysis_date
    FROM public.valid_sales
    WHERE quantity > 0
        AND price > 0
)

SELECT customer_id, last_purchase_date::DATE AS last_purchase_Date,
    analysis_date, analysis_date - last_purchase_date::DATE AS recency_days,
    total_orders, ROUND(total_revenue, 2) AS total_revenue

FROM customer_metrics
CROSS JOIN reference_date
ORDER BY recency_days ASC
LIMIT 20;


-- 06. Checking Customer Purchase Frequency and Monetary Value
-- Purchase Frequency: How many different orders a customer has placed.
-- Monetary Value: How much total revenue a customer has generated.

SELECT customer_id, COUNT(DISTINCT invoice) AS purchase_frequency,
    SUM(quantity) AS total_quantity_purchased, 
    ROUND(
        SUM(quantity * price), 2) AS monetary_value

FROM public.valid_sales

WHERE quantity > 0
    AND price > 0
    AND customer_id IS NOT NULL
GROUP BY customer_id
ORDER BY purchase_frequency DESC, 
    monetary_value DESC
LIMIT 20;


-- 07. Analysing cusotmer purchase frequency and revenue segmentation
-- Which customers have high purchase frequency, and which customers generate high revenue? BQ

WITH customer_metrics AS (
    SELECT customer_id, COUNT(DISTINCT invoice) AS purchase_frequency,
        SUM(quantity) AS total_quantity_purchased,
        SUM(quantity * price) AS monetary_value

    FROM public.valid_sales

    WHERE quantity > 0
        AND price > 0
        AND customer_id IS NOT NULL

    GROUP BY customer_id
),
customer_scores AS (
    SELECT customer_id, purchase_frequency, total_quantity_purchased,
        ROUND(monetary_value, 2) AS monetary_value,

        NTILE(5) OVER(
            ORDER BY purchase_frequency
        ) AS frequency_score,

        NTILE(5) OVER (
            ORDER BY monetary_value
        ) AS monetary_score

    FROM customer_metrics
)

SELECT customer_id, purchase_frequency, total_quantity_purchased, monetary_value,
    frequency_score, monetary_score

FROM customer_scores
ORDER BY frequency_Score DESC, monetary_score DESC, purchase_frequency DESC,
    monetary_value DESC
LIMIT 20;


-- 08. Customer RFM Analysis
-- How recently did customers purchase, how frequently do they purchase, and how much revenue do they generate? BQ

