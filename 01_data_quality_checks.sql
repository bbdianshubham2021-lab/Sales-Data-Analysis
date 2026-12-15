/*
Project Name: Online Retail Sales Analysis
Database: online_retail_analysis
Tool: MySQL 8.0.46

Purpose:
Data cleaning, data quality checks,
sales analysis, customer analysis,
product analysis and market analysis.
*/

USE online_retail_analysis;

-- 1. Check total records
SELECT COUNT(*) AS Total_Records
FROM online_retail;

-- 2. Check unique products
SELECT COUNT(DISTINCT StockCode) AS Unique_Products
FROM online_retail;

-- 3. Check unique countries
SELECT COUNT(DISTINCT Country) AS Unique_Countries
FROM online_retail;

-- 4. Check missing descriptions
SELECT COUNT(*) AS Missing_Descriptions
FROM online_retail
WHERE Description IS NULL
   OR TRIM(Description) = '';

-- 5. Check missing Customer IDs
SELECT COUNT(*) AS Missing_Customer_IDs
FROM online_retail
WHERE CustomerID IS NULL
   OR TRIM(CustomerID) = ''
   OR CustomerID = '0';

-- 6. Check duplicate records
SELECT COUNT(*) AS Duplicate_Groups
FROM (
    SELECT
        InvoiceNo,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country
    FROM online_retail
    GROUP BY
        InvoiceNo,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        UnitPrice,
        CustomerID,
        Country
    HAVING COUNT(*) > 1
) AS duplicates;

-- 7. Check invalid or missing invoice dates
SELECT
    COUNT(*) AS Invalid_Date_Records
FROM online_retail
WHERE InvoiceDate IS NULL
   OR STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i') IS NULL;

-- 8. Check invalid prices
SELECT
    COUNT(*) AS Invalid_Price_Records
FROM online_retail
WHERE UnitPrice IS NULL
   OR UnitPrice <= 0;

-- 9. Check negative quantities
SELECT
    COUNT(*) AS Negative_Quantity_Records
FROM online_retail
WHERE Quantity < 0;

-- 10. Check total raw sales revenue
SELECT
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Raw_Revenue
FROM online_retail;
