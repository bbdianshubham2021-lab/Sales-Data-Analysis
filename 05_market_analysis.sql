
/*
Project Name: Online Retail Sales Analysis
File: 05_market_analysis.sql
Purpose: Country, domestic and international market analysis.
Database: online_retail_analysis
*/

USE online_retail_analysis;


-- 1. Overall country-wise sales
SELECT
    Country,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    COUNT(DISTINCT CustomerID) AS Unique_Customers,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY Country
ORDER BY Total_Revenue DESC;


-- 2. Domestic vs international sales
SELECT
    CASE
        WHEN Country = 'United Kingdom' THEN 'Domestic'
        ELSE 'International'
    END AS Market,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    COUNT(DISTINCT CustomerID) AS Unique_Customers,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY Market
ORDER BY Total_Revenue DESC;


-- 3. Revenue contribution by country
SELECT
    Country,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue,
    ROUND(
        SUM(Quantity * UnitPrice) /
        (SELECT SUM(Quantity * UnitPrice)
         FROM physical_product_sales) * 100,
        2
    ) AS Revenue_Percentage
FROM physical_product_sales
GROUP BY Country
ORDER BY Total_Revenue DESC;


-- 4. Average order value by country
SELECT
    Country,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(
        SUM(Quantity * UnitPrice) /
        COUNT(DISTINCT InvoiceNo),
        2
    ) AS Average_Order_Value
FROM physical_product_sales
GROUP BY Country
ORDER BY Average_Order_Value DESC;


-- 5. Monthly sales by market
SELECT
    CASE
        WHEN Country = 'United Kingdom' THEN 'Domestic'
        ELSE 'International'
    END AS Market,
    DATE_FORMAT(
        STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i'),
        '%Y-%m'
    ) AS Sales_Month,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY Market, Sales_Month
ORDER BY Sales_Month, Market;


-- 6. Top 10 international countries by revenue
SELECT
    Country,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    COUNT(DISTINCT CustomerID) AS Unique_Customers,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
WHERE Country <> 'United Kingdom'
GROUP BY Country
ORDER BY Total_Revenue DESC
LIMIT 10;


-- 7. Product performance by market
SELECT
    CASE
        WHEN Country = 'United Kingdom' THEN 'Domestic'
        ELSE 'International'
    END AS Market,
    StockCode,
    MAX(Description) AS Product_Name,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
GROUP BY Market, StockCode
ORDER BY Market, Total_Revenue DESC;


-- 8. Repeat customers by market
SELECT
    Market,
    COUNT(*) AS Total_Customers,
    SUM(CASE WHEN Total_Orders > 1 THEN 1 ELSE 0 END)
        AS Repeat_Customers,
    ROUND(
        SUM(CASE WHEN Total_Orders > 1 THEN 1 ELSE 0 END)
        / COUNT(*) * 100,
        2
    ) AS Repeat_Customer_Percentage
FROM (
    SELECT
        CustomerID,
        CASE
            WHEN Country = 'United Kingdom' THEN 'Domestic'
            ELSE 'International'
        END AS Market,
        COUNT(DISTINCT InvoiceNo) AS Total_Orders
    FROM physical_product_sales
    WHERE CustomerID IS NOT NULL
      AND TRIM(CustomerID) <> ''
      AND CustomerID <> '0'
    GROUP BY CustomerID, Market
) AS Customer_Market_Summary
GROUP BY Market;


-- 9. Quantity and average selling price by market
SELECT
    CASE
        WHEN Country = 'United Kingdom' THEN 'Domestic'
        ELSE 'International'
    END AS Market,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue,
    ROUND(
        SUM(Quantity * UnitPrice) / SUM(Quantity),
        2
    ) AS Average_Selling_Price
FROM physical_product_sales
GROUP BY Market;


-- 10. Country-wise monthly revenue growth
WITH Monthly_Country_Sales AS (
    SELECT
        Country,
        DATE_FORMAT(
            STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i'),
            '%Y-%m'
        ) AS Sales_Month,
        SUM(Quantity * UnitPrice) AS Total_Revenue
    FROM physical_product_sales
    GROUP BY Country, Sales_Month
),
Revenue_Growth AS (
    SELECT
        Country,
        Sales_Month,
        Total_Revenue,
        LAG(Total_Revenue) OVER (
            PARTITION BY Country
            ORDER BY Sales_Month
        ) AS Previous_Month_Revenue
    FROM Monthly_Country_Sales
)
SELECT
    Country,
    Sales_Month,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    ROUND(Previous_Month_Revenue, 2) AS Previous_Month_Revenue,
    ROUND(
        (Total_Revenue - Previous_Month_Revenue) /
        NULLIF(Previous_Month_Revenue, 0) * 100,
        2
    ) AS Revenue_Growth_Percentage
FROM Revenue_Growth
ORDER BY Country, Sales_Month;
