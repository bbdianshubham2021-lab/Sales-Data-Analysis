
/*
Project Name: Online Retail Sales Analysis
File: 04_customer_analysis.sql
Purpose: Customer behaviour, retention and purchase analysis.
Database: online_retail_analysis
*/

USE online_retail_analysis;


-- 1. Overall customer summary
SELECT
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
WHERE CustomerID IS NOT NULL
  AND TRIM(CustomerID) <> ''
  AND CustomerID <> '0';


-- 2. Top 10 customers by revenue
SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
WHERE CustomerID IS NOT NULL
  AND TRIM(CustomerID) <> ''
  AND CustomerID <> '0'
GROUP BY CustomerID
ORDER BY Total_Revenue DESC
LIMIT 10;


-- 3. Customer repeat-purchase analysis
WITH Customer_Orders AS (
    SELECT
        CustomerID,
        COUNT(DISTINCT InvoiceNo) AS Total_Orders
    FROM physical_product_sales
    WHERE CustomerID IS NOT NULL
      AND TRIM(CustomerID) <> ''
      AND CustomerID <> '0'
    GROUP BY CustomerID
)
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
FROM Customer_Orders;


-- 4. Customer-wise average order value
SELECT
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(
        SUM(Quantity * UnitPrice) /
        COUNT(DISTINCT InvoiceNo),
        2
    ) AS Average_Order_Value,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
WHERE CustomerID IS NOT NULL
  AND TRIM(CustomerID) <> ''
  AND CustomerID <> '0'
GROUP BY CustomerID
ORDER BY Average_Order_Value DESC
LIMIT 10;


-- 5. Monthly customer activity
SELECT
    DATE_FORMAT(
        STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i'),
        '%Y-%m'
    ) AS Sales_Month,
    COUNT(DISTINCT CustomerID) AS Active_Customers,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
WHERE CustomerID IS NOT NULL
  AND TRIM(CustomerID) <> ''
  AND CustomerID <> '0'
GROUP BY Sales_Month
ORDER BY Sales_Month;


-- 6. First and last purchase date for each customer
SELECT
    CustomerID,
    MIN(
        STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i')
    ) AS First_Purchase_Date,
    MAX(
        STR_TO_DATE(InvoiceDate, '%d-%m-%Y %H:%i')
    ) AS Last_Purchase_Date,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
WHERE CustomerID IS NOT NULL
  AND TRIM(CustomerID) <> ''
  AND CustomerID <> '0'
GROUP BY CustomerID
ORDER BY Total_Revenue DESC;


-- 7. Customer purchase frequency
SELECT
    CASE
        WHEN Total_Orders = 1 THEN 'One-time Customer'
        WHEN Total_Orders BETWEEN 2 AND 5 THEN '2-5 Orders'
        WHEN Total_Orders BETWEEN 6 AND 10 THEN '6-10 Orders'
        ELSE 'More than 10 Orders'
    END AS Customer_Group,
    COUNT(*) AS Customer_Count
FROM (
    SELECT
        CustomerID,
        COUNT(DISTINCT InvoiceNo) AS Total_Orders
    FROM physical_product_sales
    WHERE CustomerID IS NOT NULL
      AND TRIM(CustomerID) <> ''
      AND CustomerID <> '0'
    GROUP BY CustomerID
) AS Customer_Summary
GROUP BY Customer_Group
ORDER BY Customer_Count DESC;


-- 8. Customer revenue contribution
SELECT
    CustomerID,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Customer_Revenue,
    ROUND(
        SUM(Quantity * UnitPrice) /
        (
            SELECT SUM(Quantity * UnitPrice)
            FROM physical_product_sales
            WHERE CustomerID IS NOT NULL
              AND TRIM(CustomerID) <> ''
              AND CustomerID <> '0'
        ) * 100,
        2
    ) AS Revenue_Contribution_Percentage
FROM physical_product_sales
WHERE CustomerID IS NOT NULL
  AND TRIM(CustomerID) <> ''
  AND CustomerID <> '0'
GROUP BY CustomerID
ORDER BY Customer_Revenue DESC
LIMIT 20;


-- 9. Customers with the highest purchase quantity
SELECT
    CustomerID,
    SUM(Quantity) AS Total_Quantity_Purchased,
    COUNT(DISTINCT InvoiceNo) AS Total_Orders,
    ROUND(SUM(Quantity * UnitPrice), 2) AS Total_Revenue
FROM physical_product_sales
WHERE CustomerID IS NOT NULL
  AND TRIM(CustomerID) <> ''
  AND CustomerID <> '0'
GROUP BY CustomerID
ORDER BY Total_Quantity_Purchased DESC
LIMIT 10;


-- 10. Average revenue per customer
SELECT
    COUNT(*) AS Total_Customers,
    ROUND(AVG(Customer_Revenue), 2) AS Average_Revenue_Per_Customer
FROM (
    SELECT
        CustomerID,
        SUM(Quantity * UnitPrice) AS Customer_Revenue
    FROM physical_product_sales
    WHERE CustomerID IS NOT NULL
      AND TRIM(CustomerID) <> ''
      AND CustomerID <> '0'
    GROUP BY CustomerID
) AS Customer_Summary;
