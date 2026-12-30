-- 01. Top 10 customers by revenue in each country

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


-- 02. Top 20 Customers by revenue overall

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


-- 03. Top 20 customers by number of orders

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


-- 04. Top 20 customer by average order value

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


-- Top 20 Most recently active customers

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