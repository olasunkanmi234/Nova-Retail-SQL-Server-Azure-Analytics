# Power BI Business Analysis

## Overview

An interactive business intelligence report developed for Nova Retail UK Ltd using synthetic retail data imported from Azure SQL Database.

## Technical Implementation

- Azure SQL Database connectivity using a restricted analyst account.
- Power Query data preparation and quality checks.
- Relational data modelling with six tables and five active relationships.
- DAX (Data Analysis Expressions) measures and calculations.
- Interactive dashboards and slicers.
- KPI validation against SQL Server.

## 1. Executive Overview

| KPI | Result |
|---|---:|
| Net Sales Revenue | £268,872.20 |
| Gross Profit | £122,056.20 |
| Gross Profit Margin | 45.40% |
| Delivered Orders | 420 |
| Total Units Sold | 2,515 |
| Average Order Value | £640.17 |

![Executive Overview](Executive_Overview.png)

## 2. Sales & Customer Analysis

- 30 ordering customers.
- 600 total orders.
- 60 cancelled orders.
- 10% order cancellation rate.
- Revenue analysis by customer segment, region and product.

![Sales and Customer Analysis](Sales_Customer_Analysis.png)

## 3. Inventory Analysis

| KPI | Result |
|---|---:|
| Total Products | 24 |
| Total Stock Quantity | 1,249 |
| Inventory Value | £40,640.00 |
| Products Requiring Restock | 5 |

![Inventory Analysis](Inventory_Analysis.png)

## Data Validation

Dashboard KPIs were cross-checked against the local SQL Server database. Inventory figures represent a stock snapshot rather than historical stock movements.

## Tools Used

- Microsoft Power BI Desktop
- Power Query
- DAX (Data Analysis Expressions)
- Azure SQL Database
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
