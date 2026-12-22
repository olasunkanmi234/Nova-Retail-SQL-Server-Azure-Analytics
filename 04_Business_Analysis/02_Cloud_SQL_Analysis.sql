
/*========================================================
  FILE: 02_Cloud_SQL_Analysis.sql

  PLATFORM: Microsoft Azure SQL Database
  DATABASE: Nova_Retail_DB
  USER: Nova_Cloud_Analyst

  PURPOSE:
  Analyse business performance using secure, read-only
  access to a cloud-hosted retail database.

  BUSINESS AREAS:
  - Sales performance
  - Profitability
  - Monthly trends
  - Product performance
  - Regional performance
  - Inventory management
  - Customer segmentation

  METHODOLOGY:
  - Sales calculations include delivered orders only.
  - Discounts are rounded at order-line level.
  - Product sales revenue excludes shipping charges.
========================================================*/


-- =====================================================
-- SECTION 1: SALES PERFORMANCE OVERVIEW
-- =====================================================

SELECT
    COUNT(DISTINCT o.OrderID) AS DeliveredOrders,
    SUM(od.Quantity) AS TotalUnitsSold,

    SUM(od.Quantity * od.UnitPrice) AS GrossSales,

    SUM(ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)) AS TotalDiscounts,

    SUM(od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)) AS NetSalesRevenue,

    SUM(od.Quantity * od.UnitCost) AS COGS

FROM Sales.Orders o

INNER JOIN Sales.OrderDetails od
    ON o.OrderID = od.OrderID

WHERE o.OrderStatus = 'Delivered';


-- =====================================================
-- SECTION 2: PROFITABILITY ANALYSIS
-- =====================================================

;WITH SalesPerformance AS
(
    SELECT
        COUNT(DISTINCT o.OrderID) AS DeliveredOrders,

        SUM(od.Quantity * od.UnitPrice -
            ROUND(od.Quantity * od.UnitPrice
            * od.DiscountPct / 100.0, 2)) AS NetRevenue,

        SUM(od.Quantity * od.UnitCost) AS COGS

    FROM Sales.Orders o

    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID

    WHERE o.OrderStatus = 'Delivered'
)

SELECT
    NetRevenue,
    COGS,
    NetRevenue - COGS AS GrossProfit,

    ROUND((NetRevenue - COGS) * 100.0 /
        NULLIF(NetRevenue, 0), 2) AS GrossProfitMargin,

    ROUND(NetRevenue /
        NULLIF(DeliveredOrders, 0), 2) AS AverageOrderValue

FROM SalesPerformance;


-- =====================================================
-- SECTION 3: MONTHLY SALES PERFORMANCE
-- =====================================================

SELECT
    FORMAT(o.OrderDate, 'yyyy-MM') AS SalesMonth,

    COUNT(DISTINCT o.OrderID) AS DeliveredOrders,

    SUM(od.Quantity) AS UnitsSold,

    SUM(od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)) AS NetRevenue,

    SUM(od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)
        - od.Quantity * od.UnitCost) AS GrossProfit

FROM Sales.Orders o

INNER JOIN Sales.OrderDetails od
    ON o.OrderID = od.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY FORMAT(o.OrderDate, 'yyyy-MM')

ORDER BY SalesMonth;


-- =====================================================
-- SECTION 4: SALES PERFORMANCE BY CATEGORY
-- =====================================================

SELECT
    c.CategoryName,

    SUM(od.Quantity) AS UnitsSold,

    SUM(od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)) AS NetRevenue,

    SUM(od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)
        - od.Quantity * od.UnitCost) AS GrossProfit

FROM Sales.OrderDetails od

INNER JOIN Sales.Orders o
    ON od.OrderID = o.OrderID

INNER JOIN Inventory.Products p
    ON od.ProductID = p.ProductID

INNER JOIN Inventory.Categories c
    ON p.CategoryID = c.CategoryID

WHERE o.OrderStatus = 'Delivered'

GROUP BY c.CategoryName

ORDER BY NetRevenue DESC;


-- =====================================================
-- SECTION 5: SALES PERFORMANCE BY REGION
-- =====================================================

SELECT
    c.Region,

    COUNT(DISTINCT o.CustomerID) AS TotalCustomers,

    COUNT(DISTINCT o.OrderID) AS DeliveredOrders,

    SUM(od.Quantity) AS UnitsSold,

    SUM(od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)) AS NetRevenue

FROM Sales.Customers c

INNER JOIN Sales.Orders o
    ON c.CustomerID = o.CustomerID

INNER JOIN Sales.OrderDetails od
    ON o.OrderID = od.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY c.Region

ORDER BY NetRevenue DESC;


-- =====================================================
-- SECTION 6: TOP 5 PRODUCTS BY REVENUE
-- =====================================================

SELECT TOP 5
    p.ProductName,
    c.CategoryName,

    SUM(od.Quantity) AS UnitsSold,

    SUM(od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)) AS NetRevenue,

    SUM(od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)
        - od.Quantity * od.UnitCost) AS GrossProfit

FROM Sales.OrderDetails od

INNER JOIN Sales.Orders o
    ON od.OrderID = o.OrderID

INNER JOIN Inventory.Products p
    ON od.ProductID = p.ProductID

INNER JOIN Inventory.Categories c
    ON p.CategoryID = c.CategoryID

WHERE o.OrderStatus = 'Delivered'

GROUP BY p.ProductID, p.ProductName, c.CategoryName

ORDER BY NetRevenue DESC, p.ProductID;


-- =====================================================
-- SECTION 7: INVENTORY AND STOCK ANALYSIS
-- =====================================================

SELECT
    p.ProductName,
    c.CategoryName,
    p.StockQuantity,
    p.ReorderLevel,

    p.StockQuantity * p.UnitCost AS InventoryValue,

    CASE
        WHEN p.StockQuantity = 0 THEN 'Out of Stock'

        WHEN p.StockQuantity <= p.ReorderLevel
            THEN 'Restock Required'

        ELSE 'Sufficient Stock'

    END AS StockStatus

FROM Inventory.Products p

INNER JOIN Inventory.Categories c
    ON p.CategoryID = c.CategoryID

WHERE p.IsActive = 1

ORDER BY p.StockQuantity ASC;


-- =====================================================
-- SECTION 8: CUSTOMER SEGMENT ANALYSIS
-- =====================================================

SELECT
    c.CustomerType,

    COUNT(DISTINCT c.CustomerID) AS TotalCustomers,

    COUNT(DISTINCT o.OrderID) AS DeliveredOrders,

    SUM(od.Quantity * od.UnitPrice -
        ROUND(od.Quantity * od.UnitPrice
        * od.DiscountPct / 100.0, 2)) AS NetRevenue

FROM Sales.Customers c

INNER JOIN Sales.Orders o
    ON c.CustomerID = o.CustomerID

INNER JOIN Sales.OrderDetails od
    ON o.OrderID = od.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY c.CustomerType

ORDER BY NetRevenue DESC;


/*========================================================
  CONFIRMED BUSINESS KPI RESULTS

  Delivered Orders:       420
  Total Units Sold:       2,515
  Gross Sales:            GBP 271,301.00
  Total Discounts:        GBP 2,428.80
  Net Sales Revenue:      GBP 268,872.20
  Cost of Goods Sold:     GBP 146,816.00
  Gross Profit:           GBP 122,056.20
  Gross Profit Margin:    45.40%
  Average Order Value:    GBP 640.17

  SECURITY:
  All analysis performed using authorised read-only
  access to the Sales and Inventory schemas.

  END OF CLOUD BUSINESS ANALYSIS
========================================================*/
