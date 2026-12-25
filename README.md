## Local SQL Business Analysis

Completed comprehensive business performance analysis using Microsoft SQL Server, covering sales, profitability, customer behaviour, product performance, regional trends, order fulfilment, inventory and payments.

### Key Results

- Net Sales Revenue: £268,872.20
- Gross Profit: £122,056.20
- Gross Profit Margin: 45.40%
- Total Orders: 600
- Delivered Orders: 420
- Average Order Value: £640.17
- Cancellation Rate: 10%

[View SQL Business Analysis and Results](./04_Business_Analysis)

## Database Security and Analyst Access

Implemented role-based access control (RBAC) using Microsoft SQL Server logins, database users, custom roles and schema-level permissions.

### Key Achievements

- Established a dedicated analyst connection.
- Granted read-only access to Sales and Inventory.
- Restricted access to HR and Finance.
- Prevented unauthorised data modification and structural changes.
- Configured 10 explicit permissions: 2 granted and 8 denied.
- Validated analyst access and reconciled business KPIs.

[View Database Security Configuration](./02_Database_Security)

## SQL Server Network Connectivity

Configured and validated TCP/IP connectivity to simulate enterprise database access.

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

### Key Achievements

- Configured static TCP port 1433.
- Verified localhost, hostname and private IPv4 connections.
- Tested TCP port availability using PowerShell.
- Established secure, restricted analyst database access.
- Validated role-based permissions over TCP/IP.
- Reconciled business KPIs across database connections.

Network connectivity was simulated within a single-computer training environment.

[View Network Connectivity Documentation](./02_Database_Security/Network_Connectivity.md)

## Stage 5 — Azure SQL Database Migration

- Configured Microsoft Azure SQL Database.
- Established cloud database connectivity using SSMS.
- Migrated 4 business schemas, 8 tables and 2,589 records.
- Validated primary keys, foreign keys and data integrity.
- Reconciled business KPIs between local SQL Server and Azure SQL Database.

### Migration Results

| KPI | Value |
|---|---:|
| Delivered Orders | 420 |
| Units Sold | 2,515 |
| Gross Sales | £271,301.00 |
| Net Sales Revenue | £268,872.20 |
| Gross Profit | £122,056.20 |

### Project Files

[Azure SQL Migration and Validation](./03_Azure_SQL/)

## Azure Database Security

Implemented role-based access control (RBAC) using a contained database user and a custom database role.

- Analyst user: `Nova_Cloud_Analyst`
- Database role: `Nova_Cloud_Analyst_Role`
- Authentication: SQL Server Authentication

### Access Permissions

| Schema | Access |
|---|---|
| Sales | Read-only |
| Inventory | Read-only |
| HR | SELECT denied |
| Finance | SELECT denied |

### Security Validation

- Analyst authentication and role membership — PASS
- Authorised access to five business tables — PASS
- Access to HR and Finance restricted — PASS
- Sales and Inventory data modification restricted — PASS
- Table and view creation restricted — PASS

### Security Script

[03_Configure_Cloud_Security.sql](./03_Configure_Cloud_Security.sql)

Passwords are excluded from the repository.

## Azure Database Security and Business Analysis

Implemented secure, role-based analyst access to Microsoft Azure SQL Database.

- Configured a contained database user and custom security role.
- Granted read-only access to Sales and Inventory.
- Restricted access to sensitive HR and Finance data.
- Verified analyst permissions and authentication.
- Performed eight business analyses directly against the cloud database.
- Reconciled key business performance metrics with local SQL Server results.

## Project Workflow

1. Database development in Microsoft SQL Server.
2. Data generation and quality validation.
3. Business analysis using T-SQL.
4. Role-based database security.
5. TCP/IP connectivity and network configuration.
6. Migration to Microsoft Azure SQL Database.
7. Cloud security and business analysis.
8. Power BI data modelling and dashboard development — upcoming.
