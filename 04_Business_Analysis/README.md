# Local SQL Business Analysis
 
## Overview

This analysis evaluates the 2025 business performance of Nova Retail UK Ltd using Microsoft SQL Server and a relational database containing 2,589 synthetic business records.

## Tools and SQL Techniques

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Joins and subqueries
- Common Table Expressions (CTEs)
- Window functions
- Conditional aggregation
- Date and time functions
- Business KPI calculations

## Analysis Areas

- Sales revenue and profitability
- Monthly sales trends
- Product and category performance
- Customer purchasing behaviour
- Regional and sales channel performance
- Order fulfilment and delivery performance
- Inventory valuation and restocking
- Payment performance

## Key Business Results

| KPI | Result |
|---|---:|
| Total Customers | 30 |
| Total Products | 24 |
| Total Orders | 600 |
| Delivered Orders | 420 |
| Units Sold | 2,515 |
| Gross Sales | £271,301.00 |
| Total Discounts | £2,428.80 |
| Net Sales Revenue | £268,872.20 |
| Cost of Goods Sold | £146,816.00 |
| Gross Profit | £122,056.20 |
| Gross Profit Margin | 45.40% |
| Average Order Value | £640.17 |
| Cancellation Rate | 10% |
| Average Monthly Revenue | £22,406.02 |

## Key Findings

- Delivered orders generated £268,872.20 in net product sales revenue.
- The business achieved a gross profit margin of 45.40%.
- Revenue was generated across all 12 months of 2025.
- Standard customers contributed approximately 62.60% of total revenue.
- Yorkshire generated the highest reported regional revenue of £65,267.20.
- All 30 registered customers completed repeat purchases.
- 10% of orders were cancelled, while 20% remained in processing or shipped status.

## Business Recommendations

- Investigate the causes of order cancellations.
- Monitor outstanding orders and improve fulfilment efficiency.
- Review product profitability to support pricing and purchasing decisions.
- Develop customer retention and cross-selling strategies.
- Monitor inventory reorder thresholds to reduce stock shortages.
- Track outstanding payments to support cash flow management.

## Business Rules

Revenue calculations include delivered orders only and exclude shipping charges. Gross profit represents product revenue less product costs, before operating expenses.

Payments received are analysed separately from sales revenue.

This project uses synthetic data for educational and portfolio demonstration purposes.

## Files

- [Consolidated business analysis queries](./01_Local_SQL_Analysis.sql)
- [Executive KPI summary](./Business_KPI_Results.csv)

## Azure SQL Business Analysis

Business analysis was performed directly on Microsoft Azure SQL Database using secure, read-only analyst access.

### Analysis Areas

- Sales performance
- Profitability analysis
- Monthly sales trends
- Product category performance
- Regional sales performance
- Top five products by revenue
- Inventory and stock management
- Customer segmentation

### Key Business Results

| KPI | Result |
|---|---:|
| Delivered Orders | 420 |
| Units Sold | 2,515 |
| Gross Sales | £271,301.00 |
| Total Discounts | £2,428.80 |
| Net Sales Revenue | £268,872.20 |
| Cost of Goods Sold | £146,816.00 |
| Gross Profit | £122,056.20 |
| Gross Profit Margin | 45.40% |
| Average Order Value | £640.17 |

The confirmed business KPIs match the local SQL Server results.

### SQL Scripts

- [Local SQL Analysis](./01_Local_SQL_Analysis.sql)
- [Azure SQL Analysis](./02_Cloud_SQL_Analysis.sql)
