
/*
Project Name: Online Retail Sales Analysis
File: 03_product_analysis.sql
Purpose: Product performance, ranking and ABC analysis.
Database: online_retail_analysis
*/

USE online_retail_analysis;


-- 1. Product-wise sales performance
SELECT
    StockCode,
    MAX(Description) AS Product_Name,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity_Sold,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue,
    ROUND(AVG(UnitPrice), 2) AS Average_Unit_Price
FROM physical_product_sales
GROUP BY StockCode
ORDER BY Total_Revenue DESC;


-- 2. Top 10 products by revenue
SELECT
    StockCode,
    MAX(Description) AS Product_Name,
    SUM(Quantity) AS Total_Quantity,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY StockCode
ORDER BY Total_Revenue DESC
LIMIT 10;


-- 3. Top 10 products by quantity sold
SELECT
    StockCode,
    MAX(Description) AS Product_Name,
    SUM(Quantity) AS Total_Quantity_Sold,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY StockCode
ORDER BY Total_Quantity_Sold DESC
LIMIT 10;


-- 4. Product revenue contribution percentage
SELECT
    StockCode,
    MAX(Description) AS Product_Name,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue,
    ROUND(
        SUM(Quantity * UnitPrice) /
        (SELECT SUM(Quantity * UnitPrice)
         FROM physical_product_sales) * 100,
        2
    ) AS Revenue_Contribution_Percentage
FROM physical_product_sales
GROUP BY StockCode
ORDER BY Total_Revenue DESC;


-- 5. ABC product classification
WITH Product_Revenue AS (
    SELECT
        StockCode,
        MAX(Description) AS Product_Name,
        SUM(Quantity * UnitPrice) AS Total_Revenue
    FROM physical_product_sales
    GROUP BY StockCode
),
Product_Ranking AS (
    SELECT
        StockCode,
        Product_Name,
        Total_Revenue,
        SUM(Total_Revenue) OVER (
            ORDER BY Total_Revenue DESC, StockCode
        ) AS Cumulative_Revenue
    FROM Product_Revenue
),
ABC_Analysis AS (
    SELECT
        StockCode,
        Product_Name,
        Total_Revenue,
        ROUND(
            Cumulative_Revenue /
            SUM(Total_Revenue) OVER () * 100,
            2
        ) AS Cumulative_Revenue_Percentage
    FROM Product_Ranking
)
SELECT
    StockCode,
    Product_Name,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Cumulative_Revenue_Percentage,
    CASE
        WHEN Cumulative_Revenue_Percentage <= 80 THEN 'A'
        WHEN Cumulative_Revenue_Percentage <= 95 THEN 'B'
        ELSE 'C'
    END AS ABC_Category
FROM ABC_Analysis
ORDER BY Total_Revenue DESC;


-- 6. Product count by ABC category
WITH Product_Revenue AS (
    SELECT
        StockCode,
        SUM(Quantity * UnitPrice) AS Total_Revenue
    FROM physical_product_sales
    GROUP BY StockCode
),
Product_Ranking AS (
    SELECT
        StockCode,
        Total_Revenue,
        SUM(Total_Revenue) OVER (
            ORDER BY Total_Revenue DESC, StockCode
        ) AS Cumulative_Revenue
    FROM Product_Revenue
),
ABC_Analysis AS (
    SELECT
        StockCode,
        Total_Revenue,
        Cumulative_Revenue /
        SUM(Total_Revenue) OVER () * 100
            AS Cumulative_Revenue_Percentage
    FROM Product_Ranking
)
SELECT
    CASE
        WHEN Cumulative_Revenue_Percentage <= 80 THEN 'A'
        WHEN Cumulative_Revenue_Percentage <= 95 THEN 'B'
        ELSE 'C'
    END AS ABC_Category,
    COUNT(*) AS Product_Count,
    ROUND(SUM(Total_Revenue), 2) AS Category_Revenue
FROM ABC_Analysis
GROUP BY ABC_Category
ORDER BY ABC_Category;


-- 7. Monthly product sales trend
SELECT
    StockCode,
    MAX(Description) AS Product_Name,
    DATE_FORMAT(
        STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i'),
        '%Y-%m'
    ) AS Sales_Month,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY StockCode, Sales_Month
ORDER BY StockCode, Sales_Month;


-- 8. Products with the highest average order value
SELECT
    StockCode,
    MAX(Description) AS Product_Name,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(
        SUM(Quantity * UnitPrice) /
        COUNT(DISTINCT InvoiceNo),
        2
    ) AS Average_Revenue_Per_Order
FROM physical_product_sales
GROUP BY StockCode
HAVING COUNT(DISTINCT InvoiceNo) >= 5
ORDER BY Average_Revenue_Per_Order DESC
LIMIT 10;


-- 9. Product performance by country
SELECT
    Country,
    StockCode,
    MAX(Description) AS Product_Name,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY Country, StockCode
ORDER BY Country, Total_Revenue DESC;


-- 10. Products with repeat purchases
SELECT
    StockCode,
    MAX(Description) AS Product_Name,
    COUNT(DISTINCT CustomerID) AS Unique_Customers,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
WHERE CustomerID IS NOT NULL
  AND TRIM(CustomerID) <> ''
  AND CustomerID <> '0'
GROUP BY StockCode
HAVING COUNT(DISTINCT CustomerID) >= 2
ORDER BY Total_Orders DESC;
