-- 1. Check totakl number of records in the retail_transactions table
SELECT COUNT(*) AS total_records
FROM public.retail_transactions;


-- 2. Check the first and last transaction dates range in the dataset
SELECT MIN(invoice_date) AS first_transaction,
       MAX(invoice_date) As last_transaction
FROM public.retail_transactions;

-- 3. Checking the missing values
SELECT
        COUNT(*) FILTER (WHERE description IS NULL) AS missing_description,
        COUNT(*) FILTER (WHERE quantity IS NULL) AS missing_quantity,
        COUNT(*) FILTER (WHERE invoice_date IS NULL) AS missing_invoice_date,       
        COUNT(*) FILTER (WHERE price IS NULL) AS missing_price,
        COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
        COUNT(*) FILTER (WHERE country IS NULL) AS missing_country  
FROM public.retail_transactions;


-- 4. Checking the duplicate records

WITH duplicate_groups AS (
    SELECT 
    invoice, stock_code, description, quantity, invoice_date, price, customer_id, country, COUNT(*) AS row_count
    FROM public.retail_transactions
    GROUP BY invoice, stock_code, description, quantity, invoice_date, price, customer_id, country
    HAVING COUNT(*) > 1
)

SELECT COUNT(*) AS duplicate_groups,
       SUM(row_count) AS rows_in_duplicate_groups,
       SUM(row_count - 1) AS duplicate_records
FROM duplicate_groups;


-- 5. Check unusual quantity and price values

SELECT
    COUNT(*) FILTER (WHERE quantity < 0) AS negative_quantity,
    COUNT(*) FILTER (WHERE quantity = 0) AS zero_quantity,
    COUNT(*) FILTER (WHERE price < 0) AS negative_price,
    COUNT(*) FILTER (WHERE price = 0) AS zero_price
FROM public.retail_transactions;


-- 6. Checked cancalled invoices

SELECT 
COUNT(*) AS cancelled_invoices,
COUNT(DISTINCT invoice) AS unique_cancelled_invoices
FROM public.retail_transactions
WHERE invoice LIKE 'C%';


-- 7. Count unique business entities (customers, products, invoices, country)

SELECT
COUNT(DISTINCT  invoice) AS unique_invoices,
COUNT(DISTINCT stock_code) As unique_products,
COUNT(DISTINCT customer_id) AS unique_customers,
COUNT(DISTINCT country) AS unique_countries
FROM public.retail_transactions;


-- 8. Analyze invoice prefixes

SELECT
LEFT(invoice, 1) AS invoice_prefix,
COUNT(*) AS total_records,
COUNT(DISTINCT invoice) AS unique_invoices
FROM public.retail_transactions
GROUP BY LEFT(invoice, 1)
ORDER BY total_records DESC;


-- 9. Investigate A-prefix invoices

SELECT
invoice, stock_code, description, quantity, invoice_date, price, customer_id, country
FROM public.retail_transactions
WHERE invoice LIKE 'A%'
ORDER BY invoice;


--I've investigated:

--1. Total records and date range.
--2. Missing values.
--3. Duplicate records.
--4. Negative and zero quantities.
--5. Negative and zero prices.
--6. Cancelled invoices.
--7. Unique invoices, products, customers and countries.
--8. Invoice prefixes.
--9. A-prefix bad debt adjustments.