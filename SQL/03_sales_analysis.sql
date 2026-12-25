-- Part 1: Preparing Sales Data
-- 01. Create a view for valid sales transactions

CREATE OR REPLACE VIEW public.valid_sales AS
SELECT *
FROM public.retail_transactions
WHERE invoice NOT LIKE 'C%'
  AND invoice NOT LIKE 'A%'


-- 02. Check valid sales records

SELECT COUNT(*) AS valid_sales_records
FROM public.valid_sales;


-- Part 2: Key Sales Performance Indicators (KPIs)
-- 03. Calculating total revenue

SELECT SUM(quantity * price) AS total_revenue
FROM public.valid_sales;


-- 04. Calculating total orders

SELECT COUNT(DISTINCT invoice) AS total_orders
FROM public.valid_sales;


-- 05. Calculating Average Order Values (AOV)

SELECT SUM(quantity * price) / COUNT(DISTINCT invoice) AS average_order_value
FROM public.valid_sales;


-- 06. Calculating total quantity 

SELECT SUM(quantity) AS total_quantity
FROM public.valid_sales;


-- 07. Calculating total unique customers

SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM public.valid_sales;


-- Part 3: Time-Based Sales Analysis
-- 08. Checking monthly revenue analysis

SELECT 
        DATE_TRUNC('month', invoice_date) AS sales_month,
        SUM(quantity * price) AS monthly_revenue
FROM public.valid_sales
GROUP BY DATE_TRUNC('month', invoice_date)
ORDER BY sales_month;


-- 09. Checking yearly revenue analysis

SELECT 
        EXTRACT(YEAR FROM invoice_date) AS sales_year,
        SUM(quantity * price) AS yearly_revenue
FROM public.valid_sales
GROUP BY EXTRACT(YEAR FROM invoice_date)
ORDER BY sales_year;


-- 10. Checking country wise revenue analysis

SELECT country, SUM(quantity * price) AS total_revenue
FROM public.valid_sales
GROUP BY country
ORDER BY total_revenue DESC
LIMIT 10;


-- Part 4: Product Performance Analysis
-- 11. Checking top 10 products by revenue

SELECT stock_code, description, SUM(quantity * price) AS total_revenue
FROM public.valid_sales
WHERE quantity > 0
     AND price > 0
GROUP BY stock_code, description
ORDER BY total_revenue DESC
LIMIT 10;


-- 12. Checking top 10 actual products by revenue

SELECT stock_code, description, SUM(quantity * price) AS total_revenue
FROM public.valid_sales
WHERE quantity > 0
     AND price > 0
     AND stock_code NOT IN ('M', 'DOT', 'POST')
GROUP BY stock_code, description
ORDER BY total_revenue DESC
LIMIT 10;


-- 13. Checking top 10 products by quantity sold

SELECT stock_code, description, SUM(quantity) AS total_quantity_sold
FROM public.valid_sales
WHERE quantity > 0
        AND price > 0
        AND stock_code NOT IN ('M', 'DOT', 'POST')
GROUP BY stock_code, description
ORDER BY total_quantity_sold DESC
LIMIT 10;


-- Part 5: Country Wise Customer and Order Analysis
-- 14. Checking top 10 countries by number of orders

SELECT country, COUNT(DISTINCT invoice) AS total_orders
FROM public.valid_sales
GROUP BY country
ORDER BY total_orders DESC
LIMIT 10;

-- 15. Average order value by country

SELECT country, SUM(quantity * price) AS total_revenue, 
       COUNT(DISTINCT invoice) AS total_orders,
       ROUND(SUM(quantity * price) / NULLIF(COUNT(DISTINCT invoice), 0), 2) AS average_order_value
FROM public.valid_sales
GROUP BY country
ORDER BY average_order_value DESC
LIMIT 10;


-- 16. Checking monthly order count

SELECT DATE_TRUNC('month', invoice_date) As sales_month,
        COUNT(DISTINCT invoice) AS total_orders
FROM public.valid_sales
GROUP BY DATE_TRUNC('month', invoice_date)
ORDER BY sales_month;


-- 17. Checking monthly average order value(AOV) 

SELECT DATE_TRUNC('month', invoice_date) AS sales_month,
        SUM(quantity * price) AS monthly_revenue, 
        COUNT(DISTINCT invoice) AS total_orders,
        ROUND(SUM(quantity * price) / NULLIF(COUNT(DISTINCT invoice), 0), 2) AS average_order_value
FROM public.valid_sales
GROUP BY DATE_TRUNC('month', invoice_date)
ORDER BY sales_month;


-- Part 6: Transaction and Data-Quality Investigation
-- 18. Checking monthly sales and returns analysis

SELECT DATE_TRUNC('month', invoice_date) AS sales_month,
        SUM(CASE
                WHEN quantity > 0 AND price > 0 
                THEN quantity * price
                ELSE 0
            END) AS gross_sales,
        SUM(CASE
                WHEN quantity < 0 AND price < 0
                THEN ABS(quantity * price)
                ELSE 0
        END) AS return_value,
        SUM(quantity * price) AS net_revenue,
        COUNT(*) FILTER (WHERE quantity > 0 AND price > 0) AS return_records
FROM public.valid_sales
GROUP BY DATE_TRUNC('month', invoice_date)
ORDER BY sales_month;


-- 19. Inspecting negative quantity records

SELECT COUNT(*) AS negative_quantity_transactions,
        SUM(ABS(quantity * price)) AS total_return_value,
        COUNT(*) FILTER (WHERE price > 0) AS positive_price_returns,
        COUNT(*) FILTER (WHERE price <= 0) As negative_price_returns
FROM public.valid_sales
WHERE quantity < 0;


SELECT invoice, stock_code, description, quantity, price, quantity * price AS transaction_value, invoice_date
FROM public.valid_sales
WHERE quantity < 0
ORDER BY invoice_date
LIMIT 20;


-- 20. Grouping negative quantity transactions by price

SELECT 
       CASE
           WHEN price > 0 THEN 'Negative quantity with positive price'
           WHEN price = 0 THEN 'Negative quantity with zero price'
           WHEN price < 0 THEN 'Negative quantity with negative price'
        END AS transaction_type,

        COUNT(*) AS total_records,
        SUM(quantity) AS total_quantity,
        SUM(quantity * price) AS total_transaction_value

FROM public.valid_sales
WHERE quantity < 0

GROUP BY 1
ORDER BY total_records DESC;


-- 21. Calculating Gross Positive Sales

SELECT COUNT(*) AS positive_sales_records,
        SUM(quantity) AS gross_quantity_sold,
        SUM(quantity * price) AS gross_sales,
        COUNT(DISTINCT invoice) AS total_sales_invoices
FROM public.valid_sales
WHERE quantity > 0 AND price > 0;


-- Part 7: Monthly Sales and Inventory Adjustment Analysis
-- 22. Checking monthly gross sales and inventory adjustments summary

SELECT DATE_TRUNC('month', invoice_date) AS sales_month,
        SUM(CASE
                WHEN quantity > 0 AND price > 0
                THEN quantity * price
                ELSE 0
            END) AS gross_sales_gbp,

        SUM(CASE
                WHEN quantity < 0 AND price = 0
                THEN ABS(quantity)
                ELSE 0
            END) AS inventory_adjustment_units,
        
        COUNT(CASE
                WHEN quantity < 0 AND price = 0
                THEN 1
             END) AS adjustment_records,

        COUNT(DISTINCT CASE
                WHEN quantity > 0 AND price > 0
                THEN invoice
              END) AS sales_invoices
FROM public.valid_sales
GROUP BY DATE_TRUNC('month', invoice_date)
ORDER BY sales_month;


-- Part 8: Daily Sales Performance
-- 23. Investigating daily sales performance analysis

SELECT DATE(invoice_date) AS sales_date,
     SUM(CASE
            WHEN quantity > 0 AND price > 0
            THEN quantity * price
            ELSE 0
        END) AS daily_sales,

    COUNT(DISTINCT CASE
            WHEN quantity > 0 AND price > 0
            THEN invoice
        END) AS total_orders,

    SUM(CASE
            WHEN quantity > 0 AND price > 0
            THEN quantity
            ELSE 0
        END) AS total_quantity_sold

FROM public.valid_sales
GROUP BY DATE(invoice_date)
ORDER BY sales_date;


-- 24. Investigating unusual daily sales

SELECT
    DATE(invoice_date) AS sales_date,
    invoice,
    COUNT(*) AS total_line_items,
    SUM(quantity) AS total_quantity,
    SUM(quantity * price) AS invoice_sales

FROM public.valid_sales
WHERE DATE(invoice_date) IN ('2011-12-09', '2010-09-27', '2010-08-09','2010-02-15')
AND quantity > 0
AND price > 0

GROUP BY DATE(invoice_date), invoice
ORDER BY sales_date, invoice_sales DESC;


-- Part 9: Investigating Large Invoices
-- 25. Inspecting unusually large invoices

SELECT invoice, invoice_date, stock_code, description, quantity, price, quantity * price AS transaction_value, customer_id, country
FROM public.valid_sales
WHERE invoice IN (
    '581483',
    '497946',
    '518505',
    '524174',
    '524181'
)
AND quantity > 0
AND price > 0
ORDER BY invoice,transaction_value DESC;


-- 26. Comparing two similar large invoices

WITH invoice_518505 AS (SELECT stock_code, SUM(quantity) AS total_quantity,
        SUM(quantity * price) AS total_value,
        COUNT(*) AS line_count
    FROM public.valid_sales
    WHERE invoice = '518505'
      AND quantity > 0
      AND price > 0
    GROUP BY stock_code
),

invoice_524174 AS (SELECT stock_code, SUM(quantity) AS total_quantity,
        SUM(quantity * price) AS total_value,
        COUNT(*) AS line_count
    FROM public.valid_sales
    WHERE invoice = '524174'
      AND quantity > 0
      AND price > 0
    GROUP BY stock_code
)

SELECT COALESCE(a.stock_code, b.stock_code) AS stock_code,

    a.total_quantity AS quantity_invoice_518505,
    b.total_quantity AS quantity_invoice_524174,

    a.total_value AS value_invoice_518505,
    b.total_value AS value_invoice_524174,

    a.line_count AS lines_invoice_518505,
    b.line_count AS lines_invoice_524174

FROM invoice_518505 a

FULL OUTER JOIN invoice_524174 b
    ON a.stock_code = b.stock_code

WHERE a.total_quantity IS DISTINCT FROM b.total_quantity
   OR a.total_value IS DISTINCT FROM b.total_value
   OR a.stock_code IS NULL
   OR b.stock_code IS NULL

ORDER BY stock_code;