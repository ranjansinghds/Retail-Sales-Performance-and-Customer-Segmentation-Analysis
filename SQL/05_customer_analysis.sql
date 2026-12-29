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

SELECT customer_id, COUNT()