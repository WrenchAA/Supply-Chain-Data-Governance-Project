# Supply Chain Data Governance Project

## 1. Project Background

This project uses data from a seafood supply chain company and focuses on managing and analyzing real business data issues. Some problems include messy data, inconsistent units (over a dozen types), irregular product naming, and a complex structure with multiple suppliers and stores. We reconstructed the business model from the messy raw data, anonymized the original data for confidentiality, and simulated data partially. Finally, we created a business process flowchart, did an initial database design, set up a product coding system, performed data analysis, built dashboards, and shared business insights. Tools used include EXCEL, Python, MySQL, and Power BI.

Limitations of this project:

1) Since this project is based on data obtained from online part-time work, it doesn't involve offline warehouse inventory work, so it lacks warehouse management data. As a result, the project can't show real calculations and analysis of goods loss, returns and exchanges, or turnover rates.

2) The company mainly focuses on offline seafood retail and store supply, so it doesn't include data analysis related to customer membership management.



## 2. Business Understanding

Our company uses a business model that combines B2B (channel distribution) and B2C (end retail). The supply chain system adopts a hybrid procurement strategy, and suppliers are classified into three types based on the scale and depth of cooperation: regular suppliers, bulk procurement suppliers, and self-operated suppliers.

- Channel 1: B2B Direct Delivery Model (Supplier → Store/Channel Store)

Some products, due to freshness technology and logistics distance, are purchased at a markup by leveraging the resources of bulk procurement suppliers and regular suppliers, and then delivered directly according to the needs of partner stores and channel stores.

- Channel 2: B2B Central Warehouse Distribution Model (Supplier → Main Warehouse → Store)

For some products, due to warehouse conditions for freshness and storage, logistics distance, or the need for repackaging, suppliers send goods to the company’s main warehouse. After the warehouse inspects and stocks them, they are picked and delivered to stores.

- Channel 3: B2C End Retail Model (Supply Guarantee for Retail Stores)

The main sources of products for retail stores come from the main warehouse and self-operated suppliers, ensuring a stable supply.



## 3. Business Process

![Business Process](images/Business Process-1786502085895-2.png)

The original transaction data was maintained independently by different departments in Excel files. Descriptive fields such as `product_name` and `supplier_name` were therefore present directly in the original transaction records.

During the analytical modeling process, standardized dimension tables were introduced to provide consistent master-data references across the fact tables.

Some descriptive fields were retained in the fact tables for **traceability to the original business records**, while the dimension tables provide standardized reference data for analytical use.



## 4. Data Governance

### (1) Data cleaning & Standardization.

- Standardized product names and specifications and developed a product coding system, consolidating approximately 300 raw product records into 314 standardized products. Example: SN-CAT-001, consisting of a category abbreviation, unit code, and sequential product ID.
- Classified products into 14 preliminary categories and assigned category abbreviations.
- Standardized product units into four categories: CAS, CAT, PCS, and PKG.
- Consolidated approximately 40 procurement spreadsheets into a standardized procurement dataset.
- Consolidated approximately 30 sales spreadsheets into standardized sales datasets and assigned anonymized location codes.
- Standardization Examples: To improve consistency across procurement and sales data, equivalent raw expressions were mapped to a standardized unit system based on their business meaning rather than literal translation.

| Standardization Area   | Raw Values / Patterns                         | Standardized Value         |
| ---------------------- | --------------------------------------------- | -------------------------- |
| Unit                   | 条 / 只 / 个 (piece, strip, individual)       | PCS                        |
| Product naming         | Inconsistent names / abbreviations / typos    | Standardized Product Name  |
| Product category       | Inconsistent category descriptions            | 14 Standardized Categories |
| Product identification | Duplicate / inconsistent product descriptions | Product ID                 |

For example, "条"、"只" and "个" were treated as individual countable items and standardized to PCS.

### (2) Dimension Tables

Created 4 basic dimension tables:

- dim_product;
- dim_supplier;
- dim_location;
- dim_date;

### (3) Fact Tables

Combined real transaction flows and simulated flows to generate the final three fact tables.

- Fact_purchase;

- Fact_sales_B2B;
- Fact_sales_retail;

### (4) Data quality checks

A Python-based data quality checking framework was developed to validate the standardized fact and dimension tables before loading them into the analytical model.

The framework performs the following checks:

- **Schema validation:** verifies required columns and data types.
- **Missing value checks:** identifies missing values in key fields.
- **Numeric validity checks:** detects negative or zero values where inappropriate.
- **Amount consistency checks:** validates whether `amount = unit_price × quantity`.
- **Sales price validation:** checks whether selling prices are lower than purchase prices.
- **Foreign key integrity checks:** validates relationships between fact and dimension tables.
- **Exception reporting:** generates summary and detailed reports for records requiring further review.

![image-20260810221715647](images/image-20260810221715647.png)

### (5) Data Issue Handling

- 30 foreign key warnings were identified in the procurement data. Further investigation showed that these records were related to bulk-packaged procurement data and represented a difference in data granularity.
- One amount inconsistency was identified and corrected according to the rule `amount = unit_price × quantity`.



## 5. Data Modeling

- Star Schema

![image-20260812100808023](images/image-20260812100808023.png)

The original transaction records were maintained independently by different departments in Excel files. As a result, descriptive fields such as product names and supplier names were present directly in the transaction-level data.

During the analytical modeling process, standardized dimension tables were introduced to provide consistent master-data references across fact tables. Some descriptive fields were retained in the fact tables for traceability to the original business records.



## 6. Data Simulation

The simulation rules were derived from three months of anonymized real transaction data. After identifying key business patterns, an additional three months of synthetic data were generated based on these patterns. The resulting dataset consists of three fact tables covering procurement, B2B sales, and retail sales.

**Business Rules:** Real / Anonymized Data → Pattern Identification → Business Rule Extraction  → Configuration Tables → Synthetic Data Generation → Data Quality Validation → Final Analytical Dataset

### (1) **Related configuration files**

- Retail_Product_Config: Defines the range of products sold in retail stores, the daily sales volume ratio, and the price fluctuation rules for off-season and peak-season periods; 
- Holiday_Config: Sets holidays and price increases around them based on real market conditions; 
- Supplier_Frequency_Config: Collects and summarizes the number of days and frequency that buyers purchase products; 
- Supplier_Product_self: Scope of products procured and operated by yourself; 
- Supplier_Product_Distribution_Strategy: Distribution strategy for buyer's products; 
- Product_Purchase_Profile: The range of products provided by each supplier

### (2) **Purchase Flow Simulator Process**

(1) Read the existing preliminarily anonymized real purchase records → summarize the frequency and categorize → create the 'Supplier_Frequency_Config';

(2) Summarize the range of products provided by each supplier in the existing purchase records → create the 'Product_Purchase_Profile';

(3) Based on the above auxiliary tables, 'Holiday_Config', and the anonymized real purchase records, simulate the data for the remaining 3 months and finally merge to form 6 months of data.

### (3)**Sales Flow Simulator (B2B) Process：**

There are two types of sales data for deliveries to stores and channel shops: from the central warehouse to stores, and direct delivery from suppliers to stores.

(1) Sales data from the central warehouse to stores: Based on the final purchase list, calculate the store weight, then use pricing rules, purchase quantities, etc., to generate data for the other three months, and finally combine it to form six months of data.

(2) Sales data for direct supplier-to-store deliveries: Based on delivery strategies, the range of products the supplier handles, pricing rules, etc., generate data for the other three months, and then combine it to get six months of data.

(3) Merge the two sets of sales data, "central warehouse to stores" and "direct supplier-to-store," to form the final B2B sales data.

### (4)**Sales Flow Simulator (B2C) Process：**

Generate B2C transaction data based on existing transaction data, 'Retail_Product_Config', and holiday pricing settings.



## 7. SQL Analysis

### **(1) Monthly Sales Trend**

- **Monthly Sales Trend - B2C**

```mysql
# Monthly Sales Trend - B2C
WITH retail_monthly_data AS (
	SELECT DATE_FORMAT(order_date, '%Y-%m') AS sale_month,
    SUM(amount) AS total_amount
    FROM fact_sales_retail
    WHERE order_date >= DATE_FORMAT(DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH), '%Y-%m-01')
    GROUP BY DATE_FORMAT(order_date, '%Y-%m'))
SELECT
	sale_month, total_amount, 
    total_amount - LAG(total_amount, 1) OVER (ORDER BY sale_month) AS monthly_change_value,
    CONCAT(ROUND(
		(total_amount - LAG(total_amount, 1) OVER (ORDER BY sale_month)) 
		/ LAG(total_amount, 1) OVER (ORDER BY sale_month) * 100, 2), '%') AS monthly_growth_rate
    FROM retail_monthly_data;
```

![image-20260724142123777](images/image-20260724142123777.png)

- **Monthly Sales Trend - B2B**

```mysql
# Monthly Sales Trend - B2B
WITH b2b_monthly_data AS (
	SELECT DATE_FORMAT(sales_date, '%Y-%m') AS sale_month,
    SUM(amount) AS total_amount
    FROM fact_sales_b2b
    WHERE sales_date >= DATE_FORMAT(DATE_SUB(CURRENT_DATE, INTERVAL 6 MONTH), '%Y-%m-01')
    GROUP BY DATE_FORMAT(sales_date, '%Y-%m'))
SELECT
	sale_month, total_amount, 
    total_amount - LAG(total_amount, 1) OVER (ORDER BY sale_month) AS monthly_change_value,
    CONCAT(ROUND(
		(total_amount - LAG(total_amount, 1) OVER (ORDER BY sale_month)) 
		/ LAG(total_amount, 1) OVER (ORDER BY sale_month) * 100, 2), '%') AS monthly_growth_rate
    FROM b2b_monthly_data;
```

![image-20260724142553809](images/image-20260724142553809.png)

### (2) Sales Share - To B / To C

```mysql
# Sales Share - To B / To C
WITH combined_sales AS (
	SELECT "TO_C" AS sales_type, amount, order_date
	FROM fact_sales_retail

	UNION ALL

	SELECT "TO_B" AS sales_type, amount, sales_date
	FROM fact_sales_b2b
),
total_by_type AS (
	SELECT sales_type, ROUND(SUM(amount), 2) AS total_amount
    FROM combined_sales
    GROUP BY sales_type
),
total_by_amount AS (
	SELECT ROUND(SUM(amount), 2) AS total_by_amount
    FROM combined_sales
)
SELECT
	a.sales_type,
    ROUND(a.total_amount, 2) AS total_amount,
    CONCAT(ROUND(a.total_amount / b.total_by_amount * 100, 2), '%') AS percentage
FROM total_by_type a
CROSS JOIN total_by_amount b
ORDER BY a.sales_type
```

![image-20260724152113186](images/image-20260724152113186.png)

### (3) Buyer Purchase Amount Ranking

```mysql
# Buyer Purchase Amount Ranking
SELECT
	supplier_id,
    supplier_name,
    ROUND(SUM(amount), 2) AS total_amount,
	COUNT(*) AS purchase_count,
	ROUND(AVG(amount), 2) AS avg_amount
FROM fact_purchase
GROUP BY supplier_id, supplier_name
ORDER BY total_amount DESC;
```

![image-20260724145933510](images/image-20260724145933510.png)

### (4) Monthly Average Order Value by Store

```mysql
# Monthly Average Order Value by Store
WITH order_level AS (
	SELECT
		f.store_id,
        l.location_name,
        f.order_id,
        DATE_FORMAT(f.order_date, '%Y-%m') AS sale_month,
        SUM(f.amount) AS order_total
	FROM fact_sales_retail f
    LEFT JOIN dim_location l ON f.store_id = l.location_id
    GROUP BY f.store_id, l.location_name, f.order_id, DATE_FORMAT(f.order_date, '%Y-%m')
)
SELECT
	store_id,
    location_name,
    sale_month,
    COUNT(order_id) AS order_count,
    ROUND(SUM(order_total), 2) AS total_amount,
    ROUND(SUM(order_total) / COUNT(order_id), 2) AS avg_order_value
FROM order_level
GROUP BY store_id, location_name, sale_month
ORDER BY store_id, sale_month;
```

![image-20260724154311844](images/image-20260724154311844.png)

### (5) Top 10 products with the biggest purchase price changes

```
# Top 10 products with the biggest purchase price changes
WITH product_price_stats AS (
	SELECT
		product_id,
        product_name,
        COUNT(*) AS purchase_count,
        ROUND(AVG(unit_price), 2) AS avg_price,
        ROUND(STDDEV(unit_price), 2) AS price_stddev,
        ROUND(MIN(unit_price), 2) AS min_price,
        ROUND(MAX(unit_price), 2) AS max_price,
        ROUND(STDDEV(unit_price) / AVG(unit_price) * 100, 2) AS coefficient_of_variation
	FROM fact_purchase
    GROUP BY product_id, product_name
    HAVING COUNT(*) >= 3
)

SELECT
	product_id,
    product_name,
    purchase_count,
    avg_price,
    price_stddev,
    min_price,
    max_price,
    CONCAT(coefficient_of_variation, '%') AS cv_percentage
FROM product_price_stats
ORDER BY coefficient_of_variation DESC
LIMIT 10;
```

![image-20260807172727841](images/image-20260807172727841.png)



## 8. Power BI Dashboard

#### Page 1.Overview

![Dashboard Page1](../Supply Chain Data Governance Project/images/Dashboard Page1-1786502210968-12.png)

#### Page 2.Procurement

![Dashboard Page2](../Supply Chain Data Governance Project/images/Dashboard Page2-1786502242670-15.png)

#### Page 3.Sales & Product

![Dashboard Page3](../Supply Chain Data Governance Project/images/Dashboard Page3-1786502264030-18.png)



## 9. Business Insights

1. **Sales Channel Structure: B2B contributes a larger share of total sales**, indicating that channel distribution is an important component of the company's current business model.
2. **Sales Trend:** **Monthly sales show noticeable fluctuations during the observed period.**
    The changes are mainly associated with seasonal demand, holidays, and differences in sales activity across B2B and retail channels. However, since the dataset covers only six months, these observations should be treated as short-term business patterns rather than long-term market trends.
3. **Product / Procurement:** **Purchase price volatility varies significantly across products.**
    The coefficient of variation was used to identify products with relatively unstable purchase prices. These products may require closer monitoring of supplier pricing and procurement costs.
4. **Procurement concentration / supplier:** **Procurement volume is concentrated among a subset of suppliers.**
    Ranking suppliers by total purchase amount helps identify key suppliers and provides a basis for monitoring supplier dependency and procurement concentration.

**Data Scope:** All findings are based on six months of data. Since part of the dataset is simulated based on anonymized real business patterns, the findings are intended to demonstrate analytical methodology and business reasoning rather than represent long-term market trends.



## 10. Project Summary

This project demonstrates an end-to-end data workflow for a multi-channel seafood supply chain, from raw data cleaning and standardization to data quality control, dimensional modeling, data simulation, SQL analysis, and Power BI visualization.

The project transformed fragmented and inconsistent operational data into a structured analytical dataset covering procurement, B2B distribution, and retail sales.

The final data model and quality-check framework provide a more consistent foundation for business reporting and analysis, while the SQL and Power BI layers enable analysis of sales trends, channel contribution, supplier procurement, order value, and purchase price volatility.

Due to data confidentiality and the limited six-month observation period, the project is intended to demonstrate data governance, analytical methodology, and business insight generation rather than represent the company's complete historical performance.
