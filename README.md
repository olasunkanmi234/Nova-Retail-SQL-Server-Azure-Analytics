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
