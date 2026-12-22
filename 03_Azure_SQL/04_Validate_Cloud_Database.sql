
/*========================================================
  FILE: 04_Validate_Cloud_Database.sql

  PURPOSE:
  Validate the successful migration of Nova Retail
  from local SQL Server to Azure SQL Database.

  DATABASE: Nova_Retail_DB
  PLATFORM: Microsoft Azure SQL Database
========================================================*/


-- =====================================================
-- SECTION 1: VERIFY AZURE DATABASE CONNECTION
-- =====================================================

SELECT
    DB_NAME() AS DatabaseName,
    SERVERPROPERTY('EngineEdition') AS EngineEdition,
    SERVERPROPERTY('Edition') AS DatabaseEdition;

-- Expected EngineEdition: 5 (Azure SQL Database)


-- =====================================================
-- SECTION 2: VALIDATE DATABASE STRUCTURE
-- =====================================================

-- Expected: 4 business schemas

SELECT COUNT(*) AS TotalBusinessSchemas
FROM sys.schemas
WHERE name IN ('Sales', 'Inventory', 'HR', 'Finance');


-- Expected: 8 business tables

SELECT COUNT(*) AS TotalBusinessTables
FROM sys.tables
WHERE SCHEMA_NAME(schema_id)
IN ('Sales', 'Inventory', 'HR', 'Finance');


-- Expected: 8 primary keys

SELECT COUNT(*) AS TotalPrimaryKeys
FROM sys.key_constraints
WHERE type = 'PK'
AND SCHEMA_NAME(schema_id)
IN ('Sales', 'Inventory', 'HR', 'Finance');


-- Expected: 7 foreign keys

SELECT COUNT(*) AS TotalForeignKeys
FROM sys.foreign_keys
WHERE SCHEMA_NAME(schema_id)
IN ('Sales', 'Inventory', 'HR', 'Finance');


-- =====================================================
-- SECTION 3: VALIDATE TABLE RECORD COUNTS
-- =====================================================

SELECT 'Categories' AS TableName,
       COUNT(*) AS TotalRecords
FROM Inventory.Categories

UNION ALL

SELECT 'Products', COUNT(*)
FROM Inventory.Products

UNION ALL

SELECT 'Customers', COUNT(*)
FROM Sales.Customers

UNION ALL

SELECT 'Departments', COUNT(*)
FROM HR.Departments

UNION ALL

SELECT 'Employees', COUNT(*)
FROM HR.Employees

UNION ALL

SELECT 'Orders', COUNT(*)
FROM Sales.Orders

UNION ALL

SELECT 'OrderDetails', COUNT(*)
FROM Sales.OrderDetails

UNION ALL

SELECT 'Payments', COUNT(*)
FROM Finance.Payments;


/*
EXPECTED RECORD COUNTS:

Categories:       8
Products:        24
Customers:       30
Departments:      7
Employees:      120
Orders:         600
OrderDetails: 1,200
Payments:       600

Total:        2,589
*/


-- =====================================================
-- SECTION 4: VALIDATE TOTAL BUSINESS RECORDS
-- =====================================================

SELECT
    (SELECT COUNT(*) FROM Inventory.Categories) +
    (SELECT COUNT(*) FROM Inventory.Products) +
    (SELECT COUNT(*) FROM Sales.Customers) +
    (SELECT COUNT(*) FROM HR.Departments) +
    (SELECT COUNT(*) FROM HR.Employees) +
    (SELECT COUNT(*) FROM Sales.Orders) +
    (SELECT COUNT(*) FROM Sales.OrderDetails) +
    (SELECT COUNT(*) FROM Finance.Payments)
    AS TotalBusinessRecords;

-- Expected: 2589


-- =====================================================
-- SECTION 5: VALIDATE FOREIGN KEY RELATIONSHIPS
-- =====================================================

SELECT
    name AS ForeignKeyName,
    OBJECT_SCHEMA_NAME(parent_object_id) AS ChildSchema,
    OBJECT_NAME(parent_object_id) AS ChildTable,
    OBJECT_SCHEMA_NAME(referenced_object_id) AS ParentSchema,
    OBJECT_NAME(referenced_object_id) AS ParentTable,
    CASE
        WHEN is_disabled = 0 AND is_not_trusted = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS ValidationStatus
FROM sys.foreign_keys
WHERE SCHEMA_NAME(schema_id)
IN ('Sales', 'Inventory', 'HR', 'Finance');

-- Expected: 7 relationships, all PASS


-- =====================================================
-- SECTION 6: VALIDATE DATA INTEGRITY
-- =====================================================

-- Check for duplicate customer emails

SELECT Email, COUNT(*) AS DuplicateCount
FROM Sales.Customers
GROUP BY Email
HAVING COUNT(*) > 1;


-- Check for duplicate product SKUs

SELECT SKU, COUNT(*) AS DuplicateCount
FROM Inventory.Products
GROUP BY SKU
HAVING COUNT(*) > 1;


-- Check for duplicate order numbers

SELECT OrderNumber, COUNT(*) AS DuplicateCount
FROM Sales.Orders
GROUP BY OrderNumber
HAVING COUNT(*) > 1;


-- Check for invalid sales quantities and prices

SELECT *
FROM Sales.OrderDetails
WHERE Quantity <= 0
   OR UnitPrice <= 0
   OR UnitCost < 0
   OR DiscountPct < 0
   OR DiscountPct > 100;


-- Check for orders without order details

SELECT o.OrderID
FROM Sales.Orders o
LEFT JOIN Sales.OrderDetails od
    ON o.OrderID = od.OrderID
WHERE od.OrderID IS NULL;


-- Check for orders without payment records

SELECT o.OrderID
FROM Sales.Orders o
LEFT JOIN Finance.Payments p
    ON o.OrderID = p.OrderID
WHERE p.OrderID IS NULL;

-- Expected: No records returned by these checks


-- =====================================================
-- SECTION 7: VALIDATE BUSINESS KPIs
-- =====================================================

-- Revenue calculations include delivered orders only.
-- Discounts are rounded at individual order-line level.
-- Product sales revenue excludes shipping charges.

SELECT
    COUNT(DISTINCT o.OrderID) AS DeliveredOrders,

    SUM(od.Quantity) AS TotalUnitsSold,

    SUM(od.Quantity * od.UnitPrice) AS GrossSales,

    SUM(ROUND(
        od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2
    )) AS TotalDiscounts,

    SUM(
        od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)
    ) AS NetSalesRevenue,

    SUM(od.Quantity * od.UnitCost) AS COGS

FROM Sales.Orders o
INNER JOIN Sales.OrderDetails od
    ON o.OrderID = od.OrderID
WHERE o.OrderStatus = 'Delivered';


-- =====================================================
-- SECTION 8: LOCAL VS AZURE KPI RECONCILIATION
-- =====================================================

WITH AzureKPIs AS
(
    SELECT
        COUNT(DISTINCT o.OrderID) AS DeliveredOrders,

        SUM(od.Quantity) AS TotalUnitsSold,

        SUM(od.Quantity * od.UnitPrice) AS GrossSales,

        SUM(ROUND(
            od.Quantity * od.UnitPrice
            * od.DiscountPct / 100.0, 2
        )) AS TotalDiscounts,

        SUM(
            od.Quantity * od.UnitPrice -
            ROUND(od.Quantity * od.UnitPrice
            * od.DiscountPct / 100.0, 2)
        ) AS NetSalesRevenue,

        SUM(od.Quantity * od.UnitCost) AS COGS

    FROM Sales.Orders o
    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID
    WHERE o.OrderStatus = 'Delivered'
),

KPIComparison AS
(
    SELECT
        KPI,
        CAST(LocalValue AS DECIMAL(18,2)) AS LocalValue,
        CAST(AzureValue AS DECIMAL(18,2)) AS AzureValue

    FROM AzureKPIs

    CROSS APPLY
    (
        VALUES
        ('Delivered Orders', 420, DeliveredOrders),
        ('Total Units Sold', 2515, TotalUnitsSold),
        ('Gross Sales', 271301.00, GrossSales),
        ('Total Discounts', 2428.80, TotalDiscounts),
        ('Net Sales Revenue', 268872.20, NetSalesRevenue),
        ('COGS', 146816.00, COGS)

    ) AS KPIs(KPI, LocalValue, AzureValue)
)

SELECT
    KPI,
    LocalValue,
    AzureValue,
    AzureValue - LocalValue AS Difference,

    CASE
        WHEN AzureValue = LocalValue THEN 'PASS'
        ELSE 'FAIL'
    END AS ValidationStatus

FROM KPIComparison;


/*========================================================
  EXPECTED VALIDATION RESULTS

  Business Schemas:       4
  Business Tables:        8
  Total Records:          2589
  Primary Keys:           8
  Foreign Keys:           7

  Delivered Orders:       420
  Total Units Sold:       2515
  Gross Sales:            GBP 271301.00
  Total Discounts:        GBP 2428.80
  Net Sales Revenue:      GBP 268872.20
  Cost of Goods Sold:     GBP 146816.00

  All KPI differences should equal zero.
  All KPI validation statuses should be PASS.

  END OF VALIDATION SCRIPT
========================================================*/
