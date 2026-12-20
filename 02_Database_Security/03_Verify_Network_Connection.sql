-- =====================================================
-- FILE: 03_Verify_Network_Connection.sql
-- PURPOSE: Verify SQL Server Network Connectivity
-- PLATFORM: Microsoft SQL Server
-- =====================================================

-- CONNECTION METHODS:
-- tcp:localhost,1433
-- tcp:<HOSTNAME>,1433
-- tcp:<PRIVATE_IPV4>,1433

-- AUTHENTICATION:
-- SQL Server Authentication
-- Login: Nova_Analyst_Login
-- Database: Nova_Retail_DB

-- SECURITY NOTE:
-- Actual passwords, hostnames and IP addresses are excluded from this portfolio script.
-- Network connectivity was tested on one computer.
-- This is a simulated remote connectivity exercise.

USE Nova_Retail_DB;
GO

-- =====================================================
-- SECTION 1: VERIFY NETWORK CONNECTION
-- =====================================================

SELECT
    DB_NAME() AS DatabaseName,

    CONNECTIONPROPERTY('net_transport')
        AS NetworkProtocol,

    CONNECTIONPROPERTY('auth_scheme')
        AS AuthenticationScheme,

    CONNECTIONPROPERTY('local_net_address')
        AS ServerIPAddress,

    CONNECTIONPROPERTY('local_tcp_port')
        AS ServerPort,

    CONNECTIONPROPERTY('client_net_address')
        AS ClientIPAddress;


-- =====================================================
-- SECTION 2: VERIFY BUSINESS DATA ACCESS
-- =====================================================

SELECT
    (SELECT COUNT(*) FROM Sales.Customers)
        AS TotalCustomers,

    (SELECT COUNT(*) FROM Sales.Orders)
        AS TotalOrders,

    (SELECT COUNT(*) FROM Inventory.Products)
        AS TotalProducts;


-- =====================================================
-- ANALYST CONNECTION SAFEGUARD
-- =====================================================

IF ORIGINAL_LOGIN() <> 'Nova_Analyst_Login'
   OR USER_NAME() <> 'Nova_Analyst'
   OR ISNULL(IS_SRVROLEMEMBER('sysadmin'), 1) <> 0
   OR ISNULL(IS_ROLEMEMBER('Nova_Analyst_Role'), 0) <> 1
   OR ISNULL(
       CAST(CONNECTIONPROPERTY('net_transport')
       AS VARCHAR(40)), ''
   ) <> 'TCP'
   OR ISNULL(
       CAST(CONNECTIONPROPERTY('local_tcp_port')
       AS INT), 0
   ) <> 1433
BEGIN
    THROW 50001,
    'Connect using the authorised analyst account over TCP port 1433.',
    1;
END;


-- =====================================================
-- SECTION 3: VERIFY ANALYST NETWORK IDENTITY
-- =====================================================

SELECT
    DB_NAME() AS DatabaseName,

    ORIGINAL_LOGIN() AS ServerLogin,

    USER_NAME() AS DatabaseUser,

    CONNECTIONPROPERTY('net_transport')
        AS NetworkProtocol,

    CONNECTIONPROPERTY('auth_scheme')
        AS AuthenticationScheme,

    CONNECTIONPROPERTY('local_tcp_port')
        AS ServerPort,

    IS_SRVROLEMEMBER('sysadmin')
        AS IsServerAdmin,

    IS_ROLEMEMBER('Nova_Analyst_Role')
        AS IsAnalystRoleMember;


-- =====================================================
-- SECTION 4: VERIFY AUTHORISED DATA ACCESS
-- =====================================================

SELECT
    (SELECT COUNT(*) FROM Sales.Customers)
        AS TotalCustomers,

    (SELECT COUNT(*) FROM Sales.Orders)
        AS TotalOrders,

    (SELECT COUNT(*) FROM Sales.OrderDetails)
        AS TotalOrderDetails,

    (SELECT COUNT(*) FROM Inventory.Products)
        AS TotalProducts,

    (SELECT COUNT(*) FROM Inventory.Categories)
        AS TotalCategories;


-- =====================================================
-- SECTION 5: VERIFY EFFECTIVE PERMISSIONS
-- =====================================================

SELECT
    ORIGINAL_LOGIN() AS ServerLogin,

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
-- SECTION 6: VERIFY RESTRICTED DATA ACCESS
-- =====================================================

-- Intentional negative security tests.
-- Expected result: SELECT permission denied.
-- Uncomment and execute separately when required.

-- SELECT TOP (5) *
-- FROM HR.Employees;

-- SELECT TOP (5) *
-- FROM Finance.Payments;


-- =====================================================
-- SECTION 7: NETWORK-BASED BUSINESS ANALYSIS
-- =====================================================

-- Revenue is calculated using delivered orders only.
-- Shipping charges are excluded from sales revenue.
-- Historical order-line prices and costs are used.

;WITH SalesSummary AS
(
    SELECT
        COUNT(DISTINCT o.OrderID)
            AS DeliveredOrders,

        SUM(od.Quantity)
            AS UnitsSold,

        SUM(
            od.Quantity * od.UnitPrice -
            ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
        ) AS NetSalesRevenue,

        SUM(
            od.Quantity * od.UnitCost
        ) AS CostOfGoodsSold

    FROM Sales.Orders o

    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID

    WHERE o.OrderStatus = 'Delivered'
)

SELECT
    DeliveredOrders,

    UnitsSold,

    CAST(
        NetSalesRevenue AS DECIMAL(18,2)
    ) AS NetSalesRevenue,

    CAST(
        CostOfGoodsSold AS DECIMAL(18,2)
    ) AS CostOfGoodsSold,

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

GO