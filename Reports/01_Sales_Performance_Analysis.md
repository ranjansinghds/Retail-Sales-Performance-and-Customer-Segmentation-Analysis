**NOTE: THIS REPORT HAD MADE FROM `SQL/03_SALES_ANALYSIS.SQL FILE`**
# Retail Sales Performance Analysis Report

## Project Overview

**Project:** Retail Sales Performance and Customer Segmentation Analysis  
**Database:** PostgreSQL  
**Table:** `public.retail_transactions`  
**Dataset:** UCI Online Retail II  
**Analysis Period:** December 2009 – December 2011  
**Currency:** GBP (£)

### 1. Business Objective

The objective of this analysis is to understand the company's retail sales performance, identify purchasing patterns, evaluate product and country performance, investigate unusual transactions, and generate meaningful business insights.

### 2. Sales Analysis Questions

The analysis focuses on the following business questions:

1. How many valid transaction records are available?
2. What is the total revenue generated?
3. How many orders were placed?
4. What is the average order value?
5. How many products were sold?
6. How many customers purchased from the business?
7. How does revenue change over time?
8. Which countries generate the most revenue?
9. Which products contribute the most revenue?
10. Which products sell the highest quantities?
11. Which countries generate the most orders?
12. How does average order value vary across countries?
13. Which months perform best?
14. Are there unusual sales or quantity patterns?
15. Are unusual transactions genuine bulk orders or potential data-quality issues?

---

# Part 1: Preparing Sales Data

## Query 01: Creating the Valid Sales View

**Objective:** Create a separate view for sales analysis by excluding cancelled invoices and bad-debt adjustment invoices.

**SQL logic:**
- Exclude invoice numbers starting with `C`.
- Exclude invoice numbers starting with `A`.
- Retain the original transaction table.

**Result:** Created `public.valid_sales`.

**Business insight:**

Cancelled invoices and bad-debt accounting adjustments should not be included in ordinary product sales analysis. A separate view allows us to analyze sales without modifying the original dataset.

**Important:** This is a provisional sales view. It still contains some zero-price and negative-quantity transactions.

## Query 02: Verifying Valid Sales Records

**Objective:** Check how many records remain after creating the sales view.

**Result:**

- Original records: 1,067,371
- Cancelled invoice records excluded: 19,494
- Bad-debt adjustment records excluded: 6
- Valid sales view records: **1,047,871**

**Business insight:**

The view contains 1,047,871 records for further analysis. These are not all necessarily normal product sales, so additional transaction-level conditions are needed for specific financial metrics.

---

# Part 2: Key Sales Performance Indicators (KPIs)

## Query 03: Calculating Total Revenue

**Objective:** Calculate the total transaction revenue.

**Formula:**

Revenue = Quantity × Unit Price

**Result:**

**Total Revenue = £20,961,532.49**

**Business insight:**

The business generated approximately £20.96 million in transaction revenue during the available dataset period.

This is the total value calculated from the provisional sales view. It should not automatically be interpreted as fully reconciled net revenue after all financial adjustments.

## Query 04: Calculating Total Orders

**Objective:** Identify the total number of unique orders.

**SQL concept:** `COUNT(DISTINCT invoice)`

**Result:**

**Total Orders = 45,330**

**Business insight:**

The business recorded 45,330 distinct invoices in the sales view.

Using `DISTINCT` prevents multiple product lines belonging to the same invoice from being counted as separate orders.

## Query 05: Calculating Average Order Value (AOV)

**Objective:** Understand how much revenue the business generates per order on average.

**Formula:**

Average Order Value = Total Revenue / Total Orders

**Result:**

**Average Order Value = £462.42**

**Business insight:**

On average, each invoice generated approximately £462.42 in revenue using the selected sales-view definition.

A higher AOV can indicate larger customer purchases, but it does not necessarily mean higher profitability.

## Query 06: Calculating Total Quantity

**Objective:** Calculate the total quantity across the sales view.

**SQL concept:** `SUM(quantity)`

**Result:**

**Total Quantity = 11,099,478 units**

**Business insight:**

The total quantity is the sum of positive and negative quantities in the provisional sales view.

It is therefore a net quantity figure, not the gross number of units sold.

## Query 07: Calculating Total Unique Customers

**Objective:** Identify the number of unique customers.

**SQL concept:** `COUNT(DISTINCT customer_id)`

**Result:**

**Total Unique Customers = 5,881**

**Business insight:**

The business has 5,881 identifiable customers in the sales view.

SQL's `COUNT(DISTINCT ...)` ignores NULL customer IDs, so transactions without customer identification are not included in this count.

---

# Part 3: Time-Based Sales Analysis

## Query 08: Monthly Revenue Analysis

**Objective:** Understand how revenue changes month by month.

**SQL concepts:**
- `DATE_TRUNC('month', invoice_date)`
- `SUM(quantity * price)`
- `GROUP BY`
- `ORDER BY`

**Result:**

- Number of monthly periods: 25
- Highest monthly revenue: November 2011 — £1,509,496.33
- Lowest monthly revenue: February 2011 — £523,631.89

**Business insight:**

Revenue generally increased during September, October, and November in both years.

November 2011 was the strongest month in the available data.

December 2011 is incomplete because the dataset ends on December 9, so it should not be compared directly with full months.

## Query 09: Yearly Revenue Analysis

**Objective:** Compare revenue across calendar years.

**Result:**

| Year | Revenue |
|---|---:|
| 2009 | £825,685.76 |
| 2010 | £10,303,952.39 |
| 2011 | £9,831,894.34 |

**Business insight:**

Revenue in 2011 was approximately 4.59% lower than in 2010.

However, 2009 only contains December, and 2011 ends on December 9. These incomplete periods should be considered when interpreting annual performance.

## Query 10: Country-Wise Revenue Analysis

**Objective:** Identify the countries generating the highest revenue.

**SQL concepts:**
- `GROUP BY country`
- `SUM(quantity * price)`
- `ORDER BY`
- `LIMIT 10`

**Top 10 Countries:**

| Country | Revenue |
|---|---:|
| United Kingdom | £17,859,915.70 |
| EIRE | £664,431.78 |
| Netherlands | £554,232.34 |
| Germany | £431,262.46 |
| France | £356,944.60 |
| Australia | £169,968.11 |
| Spain | £109,178.53 |
| Switzerland | £101,011.29 |
| Sweden | £91,903.72 |
| Denmark | £69,862.19 |

**Business insight:**

The United Kingdom contributes approximately 85.2% of total revenue.

This indicates that the business is heavily dependent on its domestic market.

The company could investigate opportunities to expand sales in other countries.

---

# Part 4: Product Performance Analysis

## Query 11: Top Products by Revenue — Initial Analysis

**Objective:** Identify products and transaction items generating the highest revenue.

**SQL concepts:**
- `GROUP BY stock_code, description`
- `SUM(quantity * price)`
- `ORDER BY total_revenue DESC`

**Initial findings:**

| Stock Code | Product / Item | Revenue |
|---|---|---:|
| 22423 | REGENCY CAKESTAND 3 TIER | £344,563.25 |
| M | Manual | £340,716.28 |
| DOT | DOTCOM POSTAGE | £322,657.48 |
| 85123A | WHITE HANGING HEART T-LIGHT HOLDER | £262,931.16 |
| 23843 | PAPER CRAFT, LITTLE BIRDIE | £168,469.60 |

**Business insight:**

The initial ranking included service-related items such as Manual and Postage.

These are not ordinary retail products, so a refined product analysis is necessary.

## Query 12: Top Products by Revenue — Refined Analysis

**Objective:** Identify the highest-revenue physical products while excluding known service codes.

**Exclusions:**
- `M`
- `DOT`
- `POST`

**Top 10 Products:**

| Product | Revenue |
|---|---:|
| REGENCY CAKESTAND 3 TIER | £344,563.25 |
| WHITE HANGING HEART T-LIGHT HOLDER | £262,931.16 |
| PAPER CRAFT, LITTLE BIRDIE | £168,469.60 |
| PARTY BUNTING | £149,187.05 |
| JUMBO BAG RED RETROSPOT | £148,823.92 |
| ASSORTED COLOUR BIRD ORNAMENT | £132,187.92 |
| PAPER CHAIN KIT 50'S CHRISTMAS | £123,141.54 |
| CHILLI LIGHTS | £85,489.91 |
| MEDIUM CERAMIC TOP STORAGE JAR | £81,700.92 |
| ROTATING SILVER ANGELS T-LIGHT HLDR | £74,448.92 |

**Business insight:**

REGENCY CAKESTAND 3 TIER generated the highest revenue among the products in this refined ranking.

These products are important contributors to the company's sales performance.

## Query 13: Top Products by Quantity Sold

**Objective:** Identify which products sell the highest number of units.

**Top 10 Products:**

| Product | Quantity Sold |
|---|---:|
| WORLD WAR 2 GLIDERS ASSTD DESIGNS | 110,138 |
| WHITE HANGING HEART T-LIGHT HOLDER | 96,086 |
| ASSORTED COLOUR BIRD ORNAMENT | 81,809 |
| PAPER CRAFT, LITTLE BIRDIE | 80,995 |
| JUMBO BAG RED RETROSPOT | 78,860 |
| MEDIUM CERAMIC TOP STORAGE JAR | 78,033 |
| BROCADE RING PURSE | 71,430 |
| PACK OF 60 PINK PAISLEY CAKE CASES | 56,794 |
| 60 TEATIME FAIRY CAKE CASES | 54,716 |
| SMALL POPCORN HOLDER | 49,948 |

**Business insight:**

WORLD WAR 2 GLIDERS ASSTD DESIGNS has the highest quantity sold.

However, the product generating the highest quantity is not necessarily the product generating the highest revenue.

This is why revenue-based and quantity-based product analysis should be considered separately.

---

# Part 5: Country-Wise Customer and Order Analysis

## Query 14: Country-Wise Order Count

**Objective:** Identify which countries generate the highest number of orders.

**Top 10 Countries:**

| Country | Orders |
|---|---:|
| United Kingdom | 41,787 |
| Germany | 789 |
| EIRE | 626 |
| France | 622 |
| Netherlands | 229 |
| Spain | 154 |
| Belgium | 149 |
| Sweden | 105 |
| Australia | 95 |
| Portugal | 95 |

**Business insight:**

The United Kingdom contributes approximately 92.2% of the invoices in the sales view.

This confirms that most customer ordering activity comes from the domestic market.

## Query 15: Average Order Value by Country

**Objective:** Compare the average revenue generated per invoice across countries.

**Top 10 Countries:**

| Country | Revenue | Orders | AOV |
|---|---:|---:|---:|
| Netherlands | £554,232.34 | 229 | £2,420.23 |
| Singapore | £25,317.06 | 11 | £2,301.55 |
| Australia | £169,968.11 | 95 | £1,789.14 |
| Denmark | £69,862.19 | 43 | £1,624.70 |
| Hong Kong | £23,894.32 | 15 | £1,592.95 |
| Thailand | £3,070.54 | 2 | £1,535.27 |
| Japan | £47,138.39 | 33 | £1,428.44 |
| Norway | £60,109.62 | 45 | £1,335.77 |
| Bermuda | £1,253.14 | 1 | £1,253.14 |
| RSA | £4,804.32 | 4 | £1,201.08 |

**Business insight:**

The Netherlands has the highest AOV among these countries.

However, some countries have very few orders. For example, Bermuda has only one order.

A high AOV based on a small number of orders should be interpreted carefully.

## Query 16: Monthly Order Count

**Objective:** Understand how the number of orders changes over time.

**Results:**

- Highest monthly order count: November 2010 — 3,093 orders.
- November 2011: 3,021 orders.
- Lowest monthly order count: December 2011 — 869 orders.

**Business insight:**

November consistently has a high number of orders in both years.

December 2011 is incomplete, so its lower order count is not evidence of a full-month decline.

## Query 17: Monthly Average Order Value

**Objective:** Analyze monthly revenue per invoice.

**Formula:**

Monthly AOV = Monthly Revenue / Monthly Orders

**Key results:**

- Highest AOV: December 2010 — £743.14.
- December 2011: £735.11.
- Lowest AOV: February 2010 — £320.03.

**Business insight:**

December shows a relatively high AOV in both years.

This may indicate larger average purchases during the holiday shopping period.

However, December 2011 is incomplete, and AOV should be interpreted alongside order counts and sales activity.

---

# Part 6: Transaction and Data-Quality Investigation

## Query 18: Investigating Negative Quantity Transactions

**Objective:** Identify transactions with negative quantities and determine whether they represent financial returns.

**Result:**

| Metric | Result |
|---|---:|
| Negative quantity records | 3,457 |
| Total absolute transaction value | £0.00 |
| Records with positive price | 0 |
| Records with zero or negative price | 3,457 |

**Business insight:**

All negative-quantity transactions in the provisional sales view have zero or negative prices.

The total financial value of these records is zero.

This suggests that they may represent inventory corrections or other adjustments rather than ordinary customer refunds.

## Query 19: Inspecting Negative Quantity Records

**Objective:** Examine individual negative-quantity transactions to understand their descriptions and values.

**Findings:**

Some descriptions included:
- Short
- Lost
- Damages
- Sold as gold
- Invoice-related adjustment notes
- NULL descriptions

All 3,457 negative-quantity records had zero price.

**Business insight:**

The descriptions and zero-price values provide evidence that these records may represent stock or inventory adjustments.

They should not automatically be classified as financial returns.

The original records should be retained.

## Query 20: Grouping Negative Quantity Transactions

**Objective:** Categorize negative-quantity transactions based on their unit prices.

**Categories examined:**
- Negative quantity with positive price
- Negative quantity with zero price
- Negative quantity with negative price

**Result:**

| Transaction Type | Records | Total Quantity | Transaction Value |
|---|---:|---:|---:|
| Negative quantity with zero price | 3,457 | -573,085 | £0.00 |

**Business insight:**

All identified negative-quantity records belong to the zero-price category.

This reinforces the possibility that these transactions represent inventory-related adjustments rather than financial returns.

## Query 21: Calculating Gross Positive Sales

**Objective:** Calculate sales using only transactions with positive quantities and positive prices.

**Conditions:**
- `quantity > 0`
- `price > 0`

**Results:**

| Metric | Result |
|---|---:|
| Positive sales records | 1,041,651 |
| Gross quantity sold | 11,420,286 |
| Gross sales | £20,961,532.49 |
| Sales invoices | 40,076 |

**Business insight:**

This gives a more focused view of ordinary positive-value sales.

The gross sales value is the same as the revenue calculated earlier because the negative-quantity records have zero price.

For financial sales analysis, this positive-sales definition is more appropriate than summing all quantities in the provisional view.

---

# Part 7: Monthly Sales and Inventory Adjustment Analysis

## Query 22: Monthly Sales and Inventory Adjustment Summary

**Objective:** Compare monthly gross sales with negative-quantity inventory adjustments.

**Metrics calculated:**
- Monthly gross sales
- Inventory adjustment units
- Number of adjustment records
- Number of positive-sales invoices

**Key results:**

| Metric | Finding |
|---|---|
| Highest gross sales | November 2011 — £1,509,496.33 |
| Lowest gross sales | February 2011 — £523,631.89 |
| Highest adjustment units | August 2010 — 64,298 |
| Highest adjustment records | February 2010 — 448 |

**Business insight:**

Monthly sales and inventory adjustments do not always move together.

For example, August 2010 recorded the highest number of adjustment units, while November 2011 recorded the highest gross sales.

This suggests that sales performance and inventory adjustments should be monitored separately.

---

# Part 8: Daily Sales Performance

## Query 23: Daily Sales Performance Analysis

**Objective:** Analyze daily revenue, order count, and quantities sold.

**Metrics:**
- Daily sales revenue
- Daily number of orders
- Daily quantity sold

**Result:**

- Total dates with activity: 604
- First date: December 1, 2009
- Last date: December 9, 2011
- Highest daily sales: December 9, 2011 — £200,938.60
- Highest daily order count: November 25, 2010 — 153 orders
- Highest daily quantity: September 27, 2010 — 125,534 units

**Business insight:**

Daily sales performance can vary significantly.

Some dates show unusually high revenue or quantities, which may be influenced by large individual orders.

Further investigation is necessary before deciding whether these values are unusual business activity or data-quality problems.

## Query 24: Investigating Unusual Daily Sales

**Objective:** Identify which individual invoices contributed to unusually high daily sales and quantities.

**Dates investigated:**
- December 9, 2011
- February 15, 2010
- August 9, 2010
- September 27, 2010

**Key findings:**

| Date | Important Invoice | Finding |
|---|---|---|
| 2011-12-09 | 581483 | One very large product transaction |
| 2010-02-15 | 497946 | Large multi-product order |
| 2010-08-09 | 518505 | Large multi-product order |
| 2010-09-27 | 524174 and 524181 | Large orders from different customers |

**Business insight:**

Some unusually high daily sales figures are caused by a small number of large invoices.

This demonstrates why daily-level analysis should be followed by invoice-level investigation.

---

# Part 9: Investigating Large Invoices

## Query 25: Inspecting Unusually Large Invoices

**Objective:** Investigate the individual product lines of five unusually large invoices.

**Invoices investigated:**

| Invoice | Date | Customer ID | Country | Finding |
|---|---|---:|---|---|
| 497946 | 2010-02-15 | 13902 | Denmark | 30 product lines |
| 518505 | 2010-08-09 | 14277 | France | 45 product lines |
| 524174 | 2010-09-27 | 13687 | United Kingdom | 45 product lines |
| 524181 | 2010-09-27 | 17450 | United Kingdom | 13 product lines |
| 581483 | 2011-12-09 | 16446 | United Kingdom | One product line |

**Important finding — Invoice 581483:**

| Detail | Value |
|---|---|
| Product | PAPER CRAFT, LITTLE BIRDIE |
| Stock code | 23843 |
| Quantity | 80,995 |
| Unit price | £2.08 |
| Transaction value | £168,469.60 |

This single invoice contributed approximately 83.8% of the daily sales on December 9, 2011.

**Other findings:**

- Invoice 497946 contained large quantities across 30 different products.
- Invoice 518505 contained a large order from a customer in France.
- Invoice 524174 contained a large order from a customer in the United Kingdom.
- Invoice 524181 contained 13 product lines, including several higher-priced products.

**Business insight:**

Large orders can have a significant impact on daily revenue and quantity metrics.

These transactions should be treated as potentially genuine bulk purchases unless further evidence establishes otherwise.

## Query 26: Comparing Two Similar Large Invoices

**Objective:** Determine whether invoices 518505 and 524174 contain identical product-level quantities and transaction values.

**Comparison dimensions:**
- Stock code
- Total quantity per product
- Total transaction value per product
- Number of product lines per stock code

**Result:**

**0 rows returned.**

This means no differences were found in the compared product-level quantities and transaction values.

The two invoices belong to different customers:

| Detail | Invoice 518505 | Invoice 524174 |
|---|---|---|
| Date | August 9, 2010 | September 27, 2010 |
| Customer ID | 14277 | 13687 |
| Country | France | United Kingdom |
| Product lines | 45 | 45 |
| Product quantities and values | Identical | Identical |

**Business insight:**

Two different customers placed orders containing identical product-level quantities and transaction values.

This may represent repeated bulk-order patterns, but the available data does not explain why the orders are identical.

They must not automatically be treated as duplicate invoices because they have different invoice numbers, dates, and customer IDs.

No records were deleted.

---

# Part 10: Overall Business Findings

## 1. Revenue Performance

The business generated £20.96 million in revenue from positive-value sales during the analysis period.

November 2011 was the strongest month, generating £1.51 million.

## 2. Geographic Performance

The United Kingdom contributed approximately 85.2% of total revenue and 92.2% of invoices in the provisional sales view.

The business has a strong dependence on its domestic market.

## 3. Product Performance

REGENCY CAKESTAND 3 TIER was the highest-revenue product in the refined product ranking.

WORLD WAR 2 GLIDERS ASSTD DESIGNS had the highest quantity sold.

Revenue and quantity rankings provide different perspectives on product performance.

## 4. Customer Purchasing Behaviour

The Netherlands had the highest average order value among the countries examined, at £2,420.23.

Some countries had very small order counts, so further analysis is required before drawing strong conclusions.

## 5. Inventory Adjustments

The investigation identified 3,457 negative-quantity transactions with zero price.

These records appear more consistent with inventory-related adjustments than ordinary financial returns.

## 6. Unusual Sales Transactions

Several unusual daily sales values were explained by large bulk orders.

One invoice alone generated £168,469.60 from a single product line.

Two different customers also placed orders with identical product-level quantities and values.

---

# Part 11: Limitations of This Analysis

1. The dataset ends on December 9, 2011, making the final month incomplete.
2. Some transactions have missing customer IDs, limiting customer-level analysis.
3. Negative quantities and zero-price records require careful interpretation.
4. The analysis does not include product costs, so revenue cannot be used to determine profit.
5. Country comparisons can be influenced by differences in order volume.
6. Similar invoices do not necessarily represent duplicate transactions.
7. The sales view excludes cancellation and bad-debt invoice prefixes, but it is not a fully cleaned transaction dataset.

---

# Final Conclusion

This sales analysis provides an understanding of the company's revenue performance, customer orders, product contribution, country-wise sales, and purchasing patterns.

The findings show that the United Kingdom is the company's largest market, November is a strong sales period, and a small number of bulk orders can significantly influence daily sales performance.

The investigation also highlights the importance of data validation. Unusual values should be examined before being removed because they may represent genuine business activity.

The results from this stage will provide a foundation for further customer analysis, RFM segmentation, and K-Means clustering.

