-- Calculate the total sales per month 
-- and the running total of sales over time 
SELECT Order_Date, Total_sales,
SUM(Total_sales) OVER (ORDER BY order_date) AS Running_TotalSales,
AVG(AVG_Price) OVER (ORDER BY order_date) AS Running_AVG_Price
FROM (

SELECT CAST (DATE_TRUNC('Month', order_date) AS Date) AS Order_Date, 
SUM(sales_amount) AS Total_sales,
AVG(price) AS AVG_Price
FROM gold.fact_sales
WHERE Order_date IS NOT NULL
GROUP BY CAST (DATE_TRUNC('Month', order_date) AS Date)
ORDER BY Order_Date) t;

SELECT * FROM gold.dim_customers;
SELECT * FROM gold.dim_products;
SELECT * FROM gold.fact_sales;