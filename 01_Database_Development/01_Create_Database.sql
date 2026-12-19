/*
========================================================
FILE: 01_Create_Database.sql
PLATFORM: Microsoft SQL Server

PURPOSE:
Create the company database and departmental schemas.
========================================================
*/

-- 1. Create the company database

USE master;
GO

CREATE DATABASE Nova_Retail_DB;
GO

-- 2. Select the company database

USE Nova_Retail_DB;
GO

-- 3. Create departmental schemas

CREATE SCHEMA Sales AUTHORIZATION dbo;
GO

CREATE SCHEMA Inventory AUTHORIZATION dbo;
GO

CREATE SCHEMA HR AUTHORIZATION dbo;
GO

CREATE SCHEMA Finance AUTHORIZATION dbo;
GO

-- 4. Verify database creation

SELECT
    name AS DatabaseName,
    state_desc AS DatabaseStatus
FROM sys.databases
WHERE name = 'Nova_Retail_DB';

-- 5. Verify departmental schemas

SELECT
    name AS SchemaName,
    USER_NAME(principal_id) AS SchemaOwner
FROM sys.schemas
WHERE name IN ('Sales', 'Inventory', 'HR', 'Finance')
ORDER BY name;
GO
