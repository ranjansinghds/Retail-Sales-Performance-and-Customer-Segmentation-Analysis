# Product and Country Analysis
## SQL Analysis Notes — Queries 01–09

**SQL file:** `sql/04_product_country_analysis.sql`

**Database:** `retail_sales_db`

**Source table/view:** `public.valid_sales`

### Query 01: Top 20 Products by Revenue

**Business question:** Which products generate the highest revenue?

**Analysis performed:**
- Calculated revenue using `SUM(quantity * price)`.
- Calculated total quantity sold.
- Counted distinct invoices for each product.
- Excluded service codes such as `M`, `DOT`, and `POST`.
- Grouped transactions by product.

**Important SQL concepts:**
- `SUM()` - calculates total revenue and quantity.
- `COUNT(DISTINCT invoice)` - counts unique orders.
- `GROUP BY` - groups transactions by product.
- `ORDER BY ... DESC` - sorts products from highest to lowest revenue.
- `LIMIT 20` - returns the top 20 products.

**Key findings:**
- Regency Cake Stand (22423) generated approximately £344,563.25.
- White Hanging Heart T-Light Holder (85123A) generated approximately £262,931.16.
- Paper Craft, Little Birdie (23843) generated £168,469.60 from one unusual large order.

**Business interpretation:**

Revenue ranking helps identify products that contribute significantly to sales. However, a product's high revenue does not necessarily mean it is profitable because product costs are unavailable.

**Business recommendation:**

Prioritize high-revenue products for inventory monitoring and marketing analysis. Investigate unusually large transactions separately.

---

### Query 02: Top 20 Products by Quantity

**Business question:** Which products are sold in the highest quantities?

**Analysis performed:**
- Summed the quantity sold for each product.
- Grouped transactions by product.
- Sorted products by total quantity in descending order.
- Selected the top 20.

**Important SQL concepts:**
- `SUM(quantity)`
- `GROUP BY`
- `ORDER BY DESC`
- `LIMIT`

**Key findings:**
- World War 2 Gliders (84077) ranked first with 110,138 units.
- White Hanging Heart T-Light Holder (85123A) had 96,086 units.
- Assorted Colour Bird Ornament (84879) had 81,809 units.

**Business interpretation:**

Quantity analysis identifies products with high sales volume. A product can sell many units but generate relatively low revenue because of its selling price.

**Business recommendation:**

Use quantity analysis to understand product demand and support inventory planning.

---

### Query 03: Top 20 Products by Number of Orders

**Business question:** Which products appear in the highest number of distinct orders?

**Analysis performed:**
- Grouped transactions by product stock code.
- Counted distinct invoices for each product.
- Used `MAX(description)` to display a product description.
- Sorted products by order count.

**Important SQL concepts:**
- `COUNT(DISTINCT invoice)`
- `GROUP BY`
- `MAX()`
- `ORDER BY DESC`

**Key findings:**
- White Hanging Heart T-Light Holder appeared in 5,365 orders.
- Red Retrospot Jumbo Bag appeared in 3,989 orders.
- Regency Cake Stand appeared in 3,918 orders.

**Business interpretation:**

This analysis identifies products that are frequently purchased across different orders.

High order frequency can indicate consistent customer demand, even if the product does not have the highest revenue.

**Important note:**

`MAX(description)` returns the alphabetically greatest non-NULL description. It does not necessarily return the most common or official product description.

**Business recommendation:**

Consider frequently ordered products when planning promotions, replenishment, and product availability.

---

### Query 04: Top 20 Products by Average Selling Price

**Business question:** Which products have the highest average selling price?

**Analysis performed:**
- Calculated total revenue for each product.
- Calculated total quantity sold.
- Divided total revenue by total quantity.
- Used `HAVING SUM(quantity) >= 100` to avoid products with extremely small sales volumes.

**Important SQL concepts:**
- `SUM(quantity * price)`
- `NULLIF()` — protects against division by zero.
- `ROUND()` — rounds the result.
- `HAVING` — filters grouped results.
- `GROUP BY`

**Formula:**

Average Selling Price = Total Revenue / Total Quantity Sold

**Key findings:**
- Vintage Post Office Cabinet (21769) had an average selling price of approximately £63.90.
- Carriage (C2) had an average selling price of approximately £50.10.
- White Retro Storage Cubes (84078A) had an average selling price of approximately £38.90.

**Business interpretation:**

This analysis identifies products with higher average selling prices.

A higher average selling price does not automatically mean higher profit.

**Business recommendation:**

Study high-price products alongside their order frequency and revenue to understand their contribution to the business.

---

### Query 05: Country-wise Revenue Analysis

**Business question:** Which countries generate the highest revenue?

**Analysis performed:**
- Grouped sales by country.
- Calculated total orders.
- Calculated total quantity sold.
- Calculated total revenue.
- Calculated average order value.

**Important SQL concepts:**
- `GROUP BY country`
- `SUM()`
- `COUNT(DISTINCT invoice)`
- `NULLIF()`
- `ROUND()`
- `ORDER BY DESC`
- `LIMIT`

**Key findings:**
- United Kingdom generated approximately £17,859,915.70.
- EIRE generated approximately £664,431.78.
- Netherlands generated approximately £554,232.34.
- Germany generated approximately £431,262.46.
- France generated approximately £356,944.60.

**Business interpretation:**

The United Kingdom is the dominant market in this dataset. International countries contribute considerably smaller amounts of revenue.

**Business recommendation:**

Study international markets to identify potential growth opportunities. Consider shipping, operating, and marketing costs before making expansion decisions.

---

### Query 06: Country-wise Product Quantity Analysis

**Business question:** Which countries purchase the highest quantities of products?

**Analysis performed:**
- Grouped transactions by country.
- Calculated total quantity sold.
- Counted distinct orders.
- Calculated average quantity per order.

**Formula:**

Average Quantity per Order = Total Quantity Sold / Total Orders

**Important SQL concepts:**
- `GROUP BY country`
- `SUM(quantity)`
- `COUNT(DISTINCT invoice)`
- `NULLIF()`
- `ORDER BY DESC`

**Key findings:**
- UK had 9,383,226 units sold.
- Netherlands had 383,977 units.
- EIRE had 340,289 units.
- Denmark had 237,925 units.
- Denmark had an unusually high average quantity per order because its total quantity was spread across only 43 orders.

**Business interpretation:**

This analysis shows differences in purchasing volume between countries.

A country with fewer orders can still have a high average purchase quantity.

**Business recommendation:**

Investigate markets with unusually high quantities per order to understand bulk purchasing patterns and customer requirements.

---

### Query 07: Country-wise Revenue Contribution

**Business question:** What percentage of total revenue comes from each country?

**Analysis performed:**
- Calculated total revenue for each country.
- Used a window function to calculate each country's percentage contribution to total revenue.
- Sorted countries by revenue.

**Formula:**

Revenue Contribution (%) = (Country Revenue / Total Revenue) × 100

**Important SQL concepts:**
- `SUM()`
- `GROUP BY`
- Window functions.
- `OVER()`
- `SUM(SUM(...)) OVER ()`
- Percentage calculations.

**Key findings:**
- UK contributed approximately 85.20% of total revenue.
- EIRE contributed approximately 3.17%.
- Netherlands contributed approximately 2.64%.
- Germany contributed approximately 2.06%.
- France contributed approximately 1.70%.

The top five countries contributed approximately 94.77% of total revenue.

**Business interpretation:**

The business depends heavily on the UK market. This creates a concentration risk because a large portion of revenue comes from one country.

**Business recommendation:**

Explore opportunities to grow international markets and reduce excessive dependence on a single market.

---

### Query 08: Top 5 Products by Revenue in Each Country

**Business question:** Which five products generate the highest revenue in each country?

**Analysis performed:**
- Aggregated revenue by country and product.
- Calculated quantity sold and distinct orders.
- Excluded service codes and adjustment-related transactions.
- Used `ROW_NUMBER()` to rank products separately within each country.
- Selected the top five products.

**Important SQL concepts:**
- CTEs using `WITH`.
- `GROUP BY country, stock_code`.
- `MAX(description)`.
- Window functions.
- `ROW_NUMBER()`.
- `PARTITION BY country`.
- `WHERE product_rank <= 5`.

**Key findings:**
- Rabbit Night Light led Australia's product ranking.
- Regency Cake Stand led Germany.
- Round Snack Boxes led the Netherlands.
- Small Fairy Cake Fridge Magnets led Denmark.
- Regency Cake Stand appeared among the top five products in several countries.

The final query returned 215 rows, representing five products for each of 43 countries.

**Business interpretation:**

Product preferences vary across countries. Products that perform well in one market may not have the same demand in another market.

**Business recommendation:**

Develop country-specific marketing strategies based on local product preferences.

**Important observation:**

Some products rank highly because of a single unusually large order. Always examine order counts alongside revenue.

---

### Query 09: Investigate Non-Standard Product Codes

**Business question:** Are there non-standard product codes or adjustment-related transactions that could distort product analysis?

**Analysis performed:**
- Investigated special stock codes such as `ADJUST` and `ADJUST2`.
- Searched descriptions containing adjustment-related terms.
- Calculated record counts, quantities, transaction values, and invoice counts.
- Identified transactions that were not ordinary retail product sales.

**Important SQL concepts:**
- `WHERE`
- `AND` and `OR`
- `NOT IN`
- `UPPER()`
- `LIKE`
- `GROUP BY`
- `COUNT()`
- `SUM()`

**Key findings:**
- `ADJUST` had a transaction value of approximately £8,897.93.
- `ADJUST2` had a transaction value of approximately £731.05.
- Several other records contained adjustment-related descriptions.
- Many adjustment-related records had zero prices and represented inventory corrections or reversals.

**Business interpretation:**

Not every transaction in a retail dataset represents a normal product sale. Accounting adjustments and inventory corrections can distort product rankings if they are treated as ordinary sales.

**Business recommendation:**

Exclude adjustment-related transactions from relevant product sales analysis, but preserve the original raw dataset.

**Important data-handling decision:**

We did not delete adjustment records from the original table. Instead, we applied appropriate filters in analytical queries.

---

## Overall Conclusion: Queries 01–09

These nine queries provide a deeper understanding of product and country performance.

The analysis identified:
- Products generating the highest revenue.
- Products selling in the highest quantities.
- Products appearing in the most orders.
- Products with higher average selling prices.
- Countries contributing the most revenue.
- Differences in product purchasing volumes across countries.
- The percentage of revenue contributed by each country.
- Top-performing products within individual countries.
- Non-standard transactions that could affect analytical results.

**Overall business conclusion:**

The UK is the dominant market, while product demand varies across international markets. Several products perform consistently across countries, and unusual transactions must be investigated before drawing business conclusions.

These findings can support inventory planning, product marketing, and international market analysis.

