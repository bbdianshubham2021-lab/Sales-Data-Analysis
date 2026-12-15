
/*
Project Name: Online Retail Sales Analysis
File: 02_sales_analysis.sql
Purpose: Sales, revenue, customer and market analysis.
Database: online_retail_analysis
*/

USE online_retail_analysis;

-- 1. Create a cleaned view for physical product sales
CREATE OR REPLACE VIEW physical_product_sales AS
SELECT *
FROM online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0
  AND StockCode NOT IN (
      'DOT', 'POST', 'C2',
      'AMAZONFEE', 'B', 'BANK CHARGES', 'M', 'S'
  )
  AND LEFT(StockCode, 5) <> 'gift_';


-- 2. Overall physical product sales summary
SELECT
    COUNT(DISTINCT StockCode) AS Unique_Products,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue,
    ROUND(AVG(UnitPrice), 2) AS Average_Unit_Price
FROM physical_product_sales;


-- 3. Monthly sales analysis
SELECT
    DATE_FORMAT(
        STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i'),
        '%Y-%m'
    ) AS Sales_Month,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY Sales_Month
ORDER BY Sales_Month;


-- 4. Country-wise sales analysis
SELECT
    Country,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY Country
ORDER BY Total_Revenue DESC;


-- 5. Top 10 products by revenue
SELECT
    StockCode,
    MAX(Description) AS Product_Name,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders
FROM physical_product_sales
GROUP BY StockCode
ORDER BY Total_Revenue DESC
LIMIT 10;


-- 6. Top 10 customers by revenue
SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
WHERE CustomerID IS NOT NULL
  AND TRIM(CustomerID) <> ''
  AND CustomerID <> '0'
GROUP BY CustomerID
ORDER BY Total_Revenue DESC
LIMIT 10;


-- 7. Customer repeat-purchase analysis
SELECT
    COUNT(*) AS Total_Customers,
    SUM(CASE WHEN Total_Orders > 1 THEN 1 ELSE 0 END)
        AS Repeat_Customers,
    SUM(CASE WHEN Total_Orders = 1 THEN 1 ELSE 0 END)
        AS One_Time_Customers,
    ROUND(
        SUM(CASE WHEN Total_Orders > 1 THEN 1 ELSE 0 END)
        / COUNT(*) * 100,
        2
    ) AS Repeat_Customer_Percentage
FROM (
    SELECT
        CustomerID,
        COUNT(DISTINCT InvoiceNo) AS Total_Orders
    FROM physical_product_sales
    WHERE CustomerID IS NOT NULL
      AND TRIM(CustomerID) <> ''
      AND CustomerID <> '0'
    GROUP BY CustomerID
) AS Customer_Summary;


-- 8. Month-over-month revenue growth
WITH Monthly_Sales AS (
    SELECT
        DATE_FORMAT(
            STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i'),
            '%Y-%m'
        ) AS Sales_Month,
        ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
    FROM physical_product_sales
    GROUP BY Sales_Month
)
SELECT
    Sales_Month,
    Total_Revenue,
    LAG(Total_Revenue) OVER (
        ORDER BY Sales_Month
    ) AS Previous_Month_Revenue,
    ROUND(
        (Total_Revenue - LAG(Total_Revenue) OVER (
            ORDER BY Sales_Month
        )) /
        NULLIF(LAG(Total_Revenue) OVER (
            ORDER BY Sales_Month
        ), 0) * 100,
        2
    ) AS Revenue_Growth_Percentage
FROM Monthly_Sales
ORDER BY Sales_Month;


-- 9. Revenue by product category
SELECT
    CASE
        WHEN StockCode IN (
            'DOT', 'POST', 'C2',
            'AMAZONFEE', 'B', 'BANK CHARGES', 'M', 'S'
        ) OR LEFT(StockCode, 5) = 'gift_'
        THEN 'Non-Product'
        ELSE 'Physical Product'
    END AS Product_Category,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM online_retail
WHERE InvoiceNo NOT LIKE 'C%'
  AND Quantity > 0
  AND UnitPrice > 0
GROUP BY Product_Category;
