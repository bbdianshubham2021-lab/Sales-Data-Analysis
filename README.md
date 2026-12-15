# Online Retail Sales Analysis

## Project Overview
This project analyzes online retail transaction data using **SQL, Excel, and Power BI** to identify sales trends, customer purchasing behaviour, product performance, and market insights.

## Tools & Technologies
- **MySQL** – Data cleaning, transformation, and analysis
- **Microsoft Excel** – Data review and validation
- **Power BI** – Interactive sales dashboards
- **SQL** – Business analysis and reporting

## Repository Structure
```text
Online-Retail-Sales-Analysis/
│
├── 01_data_quality_checks.sql
├── 02_sales_analysis.sql
├── 03_product_analysis.sql
├── 04_customer_analysis.sql
├── 05_market_analysis.sql
├── sales_analysis_queries.sql
├── sales_data.xlsx
├── Online_Retail_Sales_Analysis.pbix
├── Sales_Data_Analysis.pbix
└── README.md
```

## Analysis Areas
1. **Data Quality:** Identifying cancelled transactions, invalid quantities, invalid prices, and missing customer information.
2. **Sales Analysis:** Revenue trends, monthly performance, and market comparisons.
3. **Product Analysis:** Product revenue, quantity sold, and ABC product classification.
4. **Customer Analysis:** Customer purchasing patterns and repeat purchases.
5. **Market Analysis:** Country-wise sales and international revenue contribution.
6. **Power BI Dashboards:** Visual reporting of retail sales insights.

## Key Findings
- Raw dataset revenue: **9,726,006.95**
- Valid positive-sales revenue before product exclusions: **10,642,110.80**
- Physical product revenue after exclusions: **10,247,219.32**
- Unique physical products analyzed: **3,798**
- ABC product classification:
  - A: 816 products
  - B: 965 products
  - C: 2,017 products

*Note: Revenue figures use different filtering rules. Refer to the SQL scripts for the exact calculations.*

## Data Cleaning
- Reviewed cancelled transactions.
- Excluded non-positive quantities and prices from physical product sales.
- Excluded non-product transactions from physical product analysis.
- Excluded records with invalid customer IDs from relevant customer analysis.
- Reviewed data-import warnings and data quality issues.

## How to Use
1. Download the Excel dataset.
2. Import the data into MySQL.
3. Run the SQL scripts in numerical order.
4. Open the Power BI `.pbix` files using Power BI Desktop.

## Project Objective
The objective is to demonstrate practical skills in SQL querying, data cleaning, business analysis, Excel, and Power BI dashboard development.
