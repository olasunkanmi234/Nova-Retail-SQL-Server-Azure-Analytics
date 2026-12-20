-- =====================================================
-- PROJECT: Nova Retail UK Ltd
-- SECTION 1: VERIFY ANALYST CONNECTION
-- =====================================================

USE Nova_Retail_DB;
GO

SELECT
    DB_NAME() AS DatabaseName,
    ORIGINAL_LOGIN() AS ServerLogin,
    USER_NAME() AS DatabaseUser,
    IS_SRVROLEMEMBER('sysadmin') AS IsServerAdmin,
    IS_ROLEMEMBER('Nova_Analyst_Role')
        AS IsAnalystRoleMember;

-- =====================================================
-- SECTION 2: VERIFY AUTHORISED READ ACCESS
-- =====================================================

SELECT TOP (5) *
FROM Sales.Customers;

SELECT TOP (5) *
FROM Sales.Orders;

SELECT TOP (5) *
FROM Sales.OrderDetails;

SELECT TOP (5) *
FROM Inventory.Products;

SELECT TOP (5) *
FROM Inventory.Categories;

-- =====================================================
-- SECTION 3: VERIFY BUSINESS DATA ACCESS
-- =====================================================

SELECT
    (SELECT COUNT(*) FROM Sales.Customers)
        AS TotalCustomers,

    (SELECT COUNT(*) FROM Sales.Orders)
        AS TotalOrders,

    (SELECT COUNT(*) FROM Sales.OrderDetails)
        AS TotalOrderLines,

    (SELECT COUNT(*) FROM Inventory.Products)
        AS TotalProducts,

    (SELECT COUNT(*) FROM Inventory.Categories)
        AS TotalCategories;

-- =====================================================
-- SECTION 4: VERIFY EFFECTIVE PERMISSIONS
-- =====================================================

SELECT
    HAS_PERMS_BY_NAME(
        'Sales', 'SCHEMA', 'SELECT'
    ) AS CanReadSales,

    HAS_PERMS_BY_NAME(
        'Inventory', 'SCHEMA', 'SELECT'
    ) AS CanReadInventory,

    HAS_PERMS_BY_NAME(
        'HR', 'SCHEMA', 'SELECT'
    ) AS CanReadHR,

    HAS_PERMS_BY_NAME(
        'Finance', 'SCHEMA', 'SELECT'
    ) AS CanReadFinance,

    HAS_PERMS_BY_NAME(
        'Sales.Customers', 'OBJECT', 'INSERT'
    ) AS CanInsert,

    HAS_PERMS_BY_NAME(
        'Sales.Customers', 'OBJECT', 'UPDATE'
    ) AS CanUpdate,

    HAS_PERMS_BY_NAME(
        'Sales.Customers', 'OBJECT', 'DELETE'
    ) AS CanDelete,

    HAS_PERMS_BY_NAME(
        DB_NAME(), 'DATABASE', 'CREATE TABLE'
    ) AS CanCreateTable,

    HAS_PERMS_BY_NAME(
        DB_NAME(), 'DATABASE', 'CREATE VIEW'
    ) AS CanCreateView,

    HAS_PERMS_BY_NAME(
        'Sales.Customers', 'OBJECT', 'ALTER'
    ) AS CanAlterTable;


-- =====================================================
-- SECTION 5: ANALYST BUSINESS KPI VALIDATION
-- =====================================================

;WITH SalesSummary AS
(
    SELECT
        COUNT(DISTINCT o.OrderID)
            AS DeliveredOrders,

        SUM(od.Quantity) AS UnitsSold,

        SUM(
            od.Quantity * od.UnitPrice
            - ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
        ) AS NetSalesRevenue,

        SUM(od.Quantity * od.UnitCost)
            AS CostOfGoodsSold

    FROM Sales.Orders o

    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID

    WHERE o.OrderStatus = 'Delivered'
)

SELECT
    DeliveredOrders,
    UnitsSold,

    CAST(NetSalesRevenue AS DECIMAL(18,2))
        AS NetSalesRevenue,

    CAST(CostOfGoodsSold AS DECIMAL(18,2))
        AS CostOfGoodsSold,

    CAST(
        NetSalesRevenue - CostOfGoodsSold
        AS DECIMAL(18,2)
    ) AS GrossProfit,

    CAST(
        (NetSalesRevenue - CostOfGoodsSold)
        * 100.0 / NULLIF(NetSalesRevenue, 0)
        AS DECIMAL(10,2)
    ) AS GrossProfitMarginPct

FROM SalesSummary;

-- =====================================================
-- SECTION 6: NEGATIVE SECURITY TESTS
-- Execute individually when testing restricted access.
-- Expected result: access denied.
-- =====================================================

-- SELECT TOP (5) * FROM HR.Employees;

-- SELECT TOP (5) * FROM Finance.Payments;

-- UPDATE Sales.Customers
-- SET CustomerID = CustomerID
-- WHERE 1 = 0;

-- DELETE FROM Sales.Customers
-- WHERE 1 = 0;