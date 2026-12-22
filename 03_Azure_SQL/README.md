# Azure SQL Database Migration

This stage demonstrates the migration of the Nova Retail database from local Microsoft SQL Server to Microsoft Azure SQL Database.

## Objectives

- Configure an Azure SQL Database.
- Establish a connection using SSMS.
- Migrate database structures and business data.
- Validate data integrity and reconcile business KPIs.

## Migration Summary

| Component | Total |
|---|---:|
| Business schemas | 4 |
| Business tables | 8 |
| Records | 2,589 |
| Primary keys | 8 |
| Foreign keys | 7 |

## Project Files

| File | Description |
|---|---|
| 02_Migrate_Database.sql | Complete database schema and data migration script |
| 04_Validate_Cloud_Database.sql | Business KPI validation queries |
| Cloud_KPI_Validation.csv | Local and Azure KPI comparison |

## Tools Used

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Microsoft Azure SQL Database
- T-SQL
