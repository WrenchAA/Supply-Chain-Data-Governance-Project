USE Seafood_supply_chain;

# Overview tables
SELECT * FROM fact_sales_retail LIMIT 5;
SELECT * FROM fact_sales_b2b LIMIT 5;
SELECT * FROM fact_purchase LIMIT 5;
SELECT * FROM dim_location LIMIT 5;

SELECT SUM(amount) FROM fact_sales_retail
WHERE MONTH(order_date) = 1;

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
    
# Product Sales Top 10 (B2C)
WITH ranked AS (
SELECT
    product_id,
    product_name,
    ROUND(SUM(amount), 2) AS total_amount,
    SUM(quantity) AS total_quantity,
    ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY SUM(total_amount) DESC) AS amount_rank,
    ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY SUM(total_quantity) DESC) AS quantity_rank
FROM fact_sales_retail
GROUP BY product_id
)
SELECT product_id, product_name, total_amount, total_quantity
FROM ranked
WHERE amount_rank <= 10;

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
ORDER BY a.sales_type;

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