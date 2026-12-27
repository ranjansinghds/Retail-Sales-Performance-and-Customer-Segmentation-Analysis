-- 01. Top 20 products by revenue

SELECT stock_code, description, SUM(quantity * price) AS total_revenue,
    SUM(quantity) AS total_quantity_sold, COUNT(DISTINCT invoice) AS total_orders,
    ROUND(
        SUM(quantity * price) / NULLIF(SUM(quantity), 0), 2) AS average_selling_price

FROM public.valid_sales
WHERE quantity > 0
    AND price > 0
    AND stock_code NOT IN ('M', 'DOT', 'POST')

GROUP BY stock_code, description
ORDER BY total_revenue DESC
LIMIT 20;


-- 02. Top 20 products by quantity sold

SELECT stock_code, description, SUM(quantity) AS total_quantity_sold,
    SUM(quantity * price) AS total_revenue, COUNT(DISTINCT invoice) AS total_orders,
    ROUND(
        SUM(quantity * price) / NULLIF(SUM(quantity), 0), 2
    ) AS average_selling_price
FROM public.valid_sales
WHERE quantity > 0
    AND price > 0
    AND stock_code NOT IN ('M', 'DOT', 'POST')

GROUP BY stock_code, description
ORDER BY total_quantity_sold DESC
LIMIT 20;


-- 03. Top 20 products by number of orders

SELECT stock_code, MAX(description) AS product_description,
    COUNT(DISTINCT invoice) AS total_orders, SUM(quantity) AS total_quantity_sold,
    SUM(quantity * price) AS total_revenue,
    ROUND(
        SUM(quantity * price) / NULLIF(SUM(quantity), 0), 2
    ) AS average_selling_price
FROM public.valid_Sales
WHERE quantity > 0
    AND price > 0
    AND stock_code NOT IN ('M', 'DOT', 'POST')
GROUP BY stock_code
ORDER BY total_orders DESC
LIMIT 20;


-- 04. Top 20 products by average selling price

SELECT stock_code, MAX(description) AS product_description,
    SUM(quantity) AS total_quantity_sold, COUNT(DISTINCT invoice) AS total_orders,
    SUM(quantity * price) As total_revenue,
    ROUND(
        SUM(quantity * price) / NULLIF(SUM(quantity), 0), 2
    ) AS average_selling_price
FROM public.valid_sales
WHERE quantity > 0
    AND price > 0
    AND stock_code NOT IN ('M', 'DOT', 'POST')
GROUP BY stock_code
HAVING SUM(quantity) >= 100
ORDER BY average_selling_price DESC
LIMIT 20;


-- 05. Country wise revenue analysis

SELECT country, COUNT(DISTINCT invoice) AS total_orders,
    SUM(quantity) AS total_quantity_sold, 
    SUM(quantity * price) AS total_revenue,
    ROUND(
        SUM(quantity * price) / NULLIF(COUNT(DISTINCT invoice), 0), 2
    ) AS average_order_value
FROM public.valid_sales
WHERE quantity > 0
    AND price > 0
GROUP BY country
ORDER BY total_revenue DESC
LIMIT 20;


-- 06. Country wise product quantity analysis

SELECT country, COUNT(DISTINCT invoice) As total_orders,
    SUM(quantity) AS total_quantity_sold,
    SUM(quantity * price) AS total_revenue,
    ROUND(
        SUM(quantity)::NUMERIC / NULLIF(COUNT(DISTINCT invoice), 0), 2
    ) AS average_quantity_per_order
FROM public.valid_sales
WHERE quantity > 0
    AND price > 0
GROUP BY country
ORDER BY total_quantity_sold DESC
LIMIT 20;


-- 07. Country wise revenue contribution(%)

SELECT country, SUM(quantity * price) AS total_revenue,
    ROUND(
        SUM(quantity * price) * 100.0 / SUM(SUM(quantity * price)) OVER(), 2
    ) AS revenue_contribution_percentage
FROM public.valid_sales
WHERE quantity > 0
    AND price > 0
GROUP BY country
ORDER BY total_revenue DESC
LIMIT 20;


-- 08. Top 5 Products by revenue in each country
-- Excluding adjustment-related transactions

WITH country_product_sales AS (
    SELECT country, stock_code, MAX(description) AS product_description,
    SUM(quantity * price) AS total_revenue,
    SUM(quantity) AS total_quantity_sold,
    COUNT(DISTINCT invoice) AS total_orders

    FROM  public.valid_sales
    WHERE quantity > 0
        AND price > 0
        AND stock_code NOT IN ('M', 'DOT', 'POST', 'ADJUST', 'ADJUST2')
        AND UPPER(COALESCE(description, '')) NOT LIKE '%ADJUST%'
    GROUP BY country, stock_code
),

ranked_products AS (
    SELECT country, stock_code, product_description, total_revenue, total_quantity_sold, total_orders,

    ROW_NUMBER() OVER (
        PARTITION BY country
        ORDER BY total_revenue DESC
    ) AS product_rank
    FROM country_product_sales
)

SELECT country, product_rank, stock_code, product_description, total_revenue, total_quantity_sold, total_orders

FROM ranked_products
WHERE product_rank <= 5
ORDER BY country, product_rank;


-- 09. Investigate Non-Standard product codes

SELECT stock_code, MAX(description) AS product_description,
    COUNT(*) AS total_records, SUM(quantity) AS total_quantity,
    SUM(quantity * price) AS total_value, COUNT(DISTINCT invoice) AS total_invoices
FROM public.valid_sales
WHERE stock_code NOT IN ('M', 'DOT', 'POST')
    AND(
        stock_code = 'ADJUST'
        OR UPPER(description) LIKE '%ADJUST%'
        OR UPPER(description) LIKE '%POSTAGE%'
    )
GROUP BY stock_code
ORDER BY total_value DESC; 