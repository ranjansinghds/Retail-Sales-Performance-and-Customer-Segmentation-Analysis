-- 01. Create a view for valid sales transactions

CREATE OR REPLACE VIEW public.valid_sales AS
SELECT *
FROM public.retail_transactions
WHERE invoice NOT LIKE 'C%'
  AND invoice NOT LIKE 'A%'


-- 02. Check valid sales records

SELECT COUNT(*) AS valid_sales_records
FROM public.valid_sales;


-- 03. Calculate total sales revenue

SELECT SUM(quantity * price) AS total_revenue
FROM public.valid_sales;


-- 04. Calculate total orders

SELECT COUNT(DISTINCT invoice) AS total_orders
FROM public.valid_sales;


-- 05. Calculate Average Order Values (AOV)

SELECT SUM(quantity * price) / COUNT(DISTINCT invoice) AS average_order_value
FROM public.valid_sales;


-- 06. Calculate total quantity sold

SELECT SUM(quantity) AS total_quantity
FROM public.valid_sales;


-- 07. Calculate total unique customers

SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM public.valid_sales;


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


-- 10. Checking revenue by country

SELECT country, SUM(quantity * price) AS total_revenue
FROM public.valid_sales
GROUP BY country
ORDER BY total_revenue DESC
LIMIT 10;


