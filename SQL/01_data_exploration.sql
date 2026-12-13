CREATE TABLE retail_transactions (
    invoice VARCHAR(20),
    stock_code VARCHAR(20),
    description TEXT,
    quantity INTEGER,
    invoice_date TIMESTAMP,
    price NUMERIC(10, 2),
    customer_id NUMERIC(10, 0),
    country VARCHAR(100)
);



SELECT *
FROM retail_transactions
LIMIT 5;