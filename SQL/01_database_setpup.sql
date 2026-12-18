-- Check the current database and user
SELECT
    current_database() AS database_name,
    current_user AS database_user;

-- Create transaction table
CREATE TABLE IF NOT EXISTS public.retail_transactions (
    invoice VARCHAR(20),
    stock_code VARCHAR(20),
    description TEXT,
    quantity INTEGER,
    invoice_date TIMESTAMP,
    price NUMERIC(10, 2),
    customer_id NUMERIC(10, 0),
    country VARCHAR(100)
);

-- Verify table structure
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'retail_transactions'
ORDER BY ordinal_position;

-- Verify table exists
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_name = 'retail_transactions';

-- Checking the number of records in the retail_transactions table
SELECT COUNT(*) AS total_records
FROM public.retail_transactions;

ALTER USER postgres WITH PASSWORD 'Ranjan@#$!123';