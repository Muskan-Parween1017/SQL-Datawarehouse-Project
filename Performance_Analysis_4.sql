/*
===============================================================================
Performance Analysis (Year-over-Year, Month-over-Month)
===============================================================================
Purpose:
    - To measure the performance of products, customers, or regions over time.
    - For benchmarking and identifying high-performing entities.
    - To track yearly trends and growth.

SQL Functions Used:
    - LAG(): Accesses data from previous rows.
    - AVG() OVER(): Computes average values within partitions.
    - CASE: Defines conditional logic for trend analysis.
===============================================================================
*/

/* Analyze the yearly performance of products by comparing their sales 
to both the average sales performance of the product and the previous year's sales */
SELECT * FROM gold.dim_customers;
SELECT * FROM gold.dim_products;
SELECT * FROM gold.fact_sales;

WITH YearlyProduct_sales AS(
SELECT EXTRACT(Year FROM  f.order_date) AS Order_Year, p.product_name, 
             SUM(f.sales_amount) AS Current_sales
FROM gold.fact_sales f
LEFT JOIN  gold.dim_products p ON p.product_key = f.product_key
WHERE f.order_date IS NOT NULL
GROUP BY EXTRACT(Year FROM  f.order_date), p.product_name)

-- Year OVER Year Changes

SELECT Order_year, product_name, Current_sales,
AVG(current_sales) OVER (PARTITION BY product_name) AS Avg_sales,
current_sales - AVG(current_sales) OVER (PARTITION BY product_name) AS Diff_Avg,
CASE WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0 THEN 'Above_Avg'
     WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0 THEN 'Below_Avg'
	 ELSE 'Avg'
	 END Avg_Change,
	 LAG (Current_sales) OVER (PARTITION BY Product_name Order by Order_Year) AS PY_Sales,
	 Current_sales - LAG (Current_sales) OVER (PARTITION BY Product_name Order by Order_Year) AS Diff_PY,

	 CASE WHEN current_sales - LAG (Current_sales) OVER (PARTITION BY Product_name Order by Order_Year) > 0 THEN 'Increase'
     WHEN current_sales - LAG (Current_sales) OVER (PARTITION BY Product_name Order by Order_Year) < 0 THEN 'Decrease'
	 ELSE 'No_Change'
	 END PY_Change
FROM YearlyProduct_sales
ORDER BY Order_year, product_name;

