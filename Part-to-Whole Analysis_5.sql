
/*
===============================================================================
Part-to-Whole Analysis
===============================================================================
Purpose:
    - To compare performance or metrics across dimensions or time periods.
    - To evaluate differences between categories.
    - Useful for A/B testing or regional comparisons.

SQL Functions Used:
    - SUM(), AVG(): Aggregates values for comparison.
    - Window Functions: SUM() OVER() for total calculations.
===============================================================================
*/
-- Which categories contribute the most to overall sales?



SELECT * FROM gold.dim_customers;
SELECT * FROM gold.dim_products;
SELECT * FROM gold.fact_sales;

WITH Category_Sales AS (
SELECT p.category, SUM(f.sales_amount) AS Total_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p on p.product_key = f.product_key
GROUP BY p.category)

SELECT category, Total_sales,
       SUM(Total_sales) OVER () Overall_sales,
	   CONCAT(ROUND((CAST(Total_sales AS NUMERIC) / SUM(Total_sales) OVER ()) * 100, 2), '%') AS Percentage_of_TotalSales
	   FROM Category_Sales;