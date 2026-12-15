
# Online Retail Sales Analysis

## Project Overview
This project analyzes an online retail dataset using MySQL and Microsoft Excel to identify sales trends, product performance, customer purchasing behaviour, and market performance.

## Project Objectives
- Analyze overall sales and revenue.
- Identify top-performing products.
- Understand customer purchasing behaviour.
- Measure repeat customer rates.
- Analyze domestic and international markets.
- Perform ABC product classification.
- Identify monthly sales and revenue trends.
- Perform data quality checks.

## Tools and Technologies
- MySQL 8.0
- Microsoft Excel
- SQL
- GitHub

## Dataset
The project uses the Online Retail dataset containing transaction-level information, including:

- Invoice Number
- Stock Code
- Product Description
- Quantity
- Invoice Date
- Unit Price
- Customer ID
- Country

## Project Structure

```text
Online_Retail_Sales_Analysis/
│
├── 01_data_quality_checks.sql
├── 02_sales_analysis.sql
├── 03_product_analysis.sql
├── 04_customer_analysis.sql
├── 05_market_analysis.sql
└── README.md
```

## SQL Analysis

### 1. Data Quality Checks
- Total records
- Missing values
- Duplicate records
- Invalid prices
- Negative quantities
- Invoice date validation

### 2. Sales Analysis
- Overall sales summary
- Monthly sales trends
- Country-wise revenue
- Top 10 products
- Top 10 customers
- Repeat purchase analysis
- Month-over-month revenue growth

### 3. Product Analysis
- Product-wise revenue
- Top products by quantity
- Revenue contribution
- ABC classification
- Monthly product performance
- Product performance by country

### 4. Customer Analysis
- Customer revenue
- Repeat and one-time customers
- Average order value
- Monthly customer activity
- Purchase frequency
- Customer revenue contribution

### 5. Market Analysis
- Country-wise sales
- Domestic vs international sales
- Revenue contribution
- Average order value
- International market performance
- Repeat customers by market

## Key Findings

- Total raw dataset revenue: 9,726,006.95
- Valid positive sales revenue before product exclusions: 10,642,110.80
- Physical product revenue: 10,247,219.32
- Unique physical products: 3,798
- ABC classification:
  - Category A: 816 products
  - Category B: 965 products
  - Category C: 2,017 products

## Important Data Notes
- Cancelled transactions and non-positive sales quantities/prices are excluded from the physical product sales analysis.
- Non-product transactions such as postage, fees, and gift vouchers are excluded from the physical product view.
- Customer analysis excludes missing and invalid customer IDs.
- The original dataset is retained separately from the cleaned analysis view.
- CSV import warnings were observed and require further validation before treating every imported field as fully reliable.

## Project Status
SQL analysis scripts and project documentation have been prepared. Further validation and dashboard development are planned.
