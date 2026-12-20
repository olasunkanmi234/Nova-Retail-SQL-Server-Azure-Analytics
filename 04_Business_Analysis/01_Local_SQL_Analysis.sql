/*
=========================================================
DATABASE: Nova_Retail_DB
PLATFORM: Microsoft SQL Server
REPORTING YEAR: 2025
DATA SOURCE: Synthetic Retail Business Dataset

OBJECTIVES:
- Analyse sales revenue and profitability
- Evaluate monthly sales trends
- Assess product and category performance
- Analyse customer purchasing behaviour
- Evaluate regional and sales channel performance
- Assess order fulfilment and delivery efficiency
- Analyse inventory and payment performance

BUSINESS RULES:
- Product sales revenue is based on delivered orders.
- Revenue excludes shipping charges.
- Discounts are deducted from gross product sales.
- Gross profit excludes operating expenses.
- Payments received are analysed separately from revenue.
=========================================================
*/

USE Nova_Retail_DB;
GO


USE Nova_Retail_DB;
GO

-- Company overview

SELECT
    (SELECT COUNT(*) FROM Sales.Customers)
        AS TotalCustomers,

    (SELECT COUNT(*) FROM Inventory.Products)
        AS TotalProducts,

    (SELECT COUNT(*) FROM Sales.Orders)
        AS TotalOrders,

    (SELECT COUNT(*) FROM Sales.OrderDetails)
        AS TotalOrderLines,

    (SELECT MIN(OrderDate) FROM Sales.Orders)
        AS FirstOrderDate,

    (SELECT MAX(OrderDate) FROM Sales.Orders)
        AS LastOrderDate;

-- Order performance by status

SELECT
    OrderStatus,
    COUNT(*) AS TotalOrders,
    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS PercentageOfOrders
FROM Sales.Orders
GROUP BY OrderStatus
ORDER BY TotalOrders DESC;


-- Sales revenue and profitability analysis

WITH SalesData AS
(
    SELECT
        o.OrderID,
        od.Quantity,

        od.Quantity * od.UnitPrice
            AS GrossSales,

        ROUND(
            od.Quantity * od.UnitPrice
            * od.DiscountPct / 100.0, 2
        ) AS DiscountAmount,

        od.Quantity * od.UnitCost
            AS ProductCost

    FROM Sales.Orders o

    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID

    WHERE o.OrderStatus = 'Delivered'
),

SalesSummary AS
(
    SELECT
        COUNT(DISTINCT OrderID) AS DeliveredOrders,
        SUM(Quantity) AS TotalUnitsSold,
        SUM(GrossSales) AS GrossSales,
        SUM(DiscountAmount) AS TotalDiscounts,
        SUM(GrossSales - DiscountAmount)
            AS NetSalesRevenue,
        SUM(ProductCost) AS CostOfGoodsSold
    FROM SalesData
)

SELECT
    DeliveredOrders,
    TotalUnitsSold,

    CAST(GrossSales AS DECIMAL(18,2))
        AS GrossSales,

    CAST(TotalDiscounts AS DECIMAL(18,2))
        AS TotalDiscounts,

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
    ) AS GrossProfitMarginPct,

    CAST(
        NetSalesRevenue /
        NULLIF(DeliveredOrders, 0)
        AS DECIMAL(18,2)
    ) AS AverageOrderValue

FROM SalesSummary;


-- =====================================================
-- SECTION 2: MONTHLY SALES PERFORMANCE
-- =====================================================

SELECT
    YEAR(o.OrderDate) AS SalesYear,
    MONTH(o.OrderDate) AS MonthNumber,
    DATENAME(MONTH, o.OrderDate) AS MonthName,

    COUNT(DISTINCT o.OrderID) AS DeliveredOrders,

    SUM(od.Quantity) AS UnitsSold,

    CAST(
        SUM(
            od.Quantity * od.UnitPrice
            - ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
        ) AS DECIMAL(18,2)
    ) AS NetSalesRevenue,

    CAST(
        SUM(od.Quantity * od.UnitCost)
        AS DECIMAL(18,2)
    ) AS CostOfGoodsSold,

    CAST(
        SUM(
            od.Quantity * od.UnitPrice
            - ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
            - od.Quantity * od.UnitCost
        ) AS DECIMAL(18,2)
    ) AS GrossProfit

FROM Sales.Orders o

INNER JOIN Sales.OrderDetails od
    ON o.OrderID = od.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY
    YEAR(o.OrderDate),
    MONTH(o.OrderDate),
    DATENAME(MONTH, o.OrderDate)

ORDER BY
    SalesYear,
    MonthNumber;


-- =====================================================
-- SECTION 3: MONTHLY REVENUE GROWTH AND RANKING
-- =====================================================

;WITH MonthlySales AS
(
    SELECT
        DATEFROMPARTS(
            YEAR(o.OrderDate),
            MONTH(o.OrderDate),
            1
        ) AS SalesMonth,

        CAST(
            SUM(
                od.Quantity * od.UnitPrice
                - ROUND(
                    od.Quantity * od.UnitPrice
                    * od.DiscountPct / 100.0, 2
                )
            ) AS DECIMAL(18,2)
        ) AS NetSalesRevenue,

        CAST(
            SUM(
                od.Quantity * od.UnitPrice
                - ROUND(
                    od.Quantity * od.UnitPrice
                    * od.DiscountPct / 100.0, 2
                )
                - od.Quantity * od.UnitCost
            ) AS DECIMAL(18,2)
        ) AS GrossProfit

    FROM Sales.Orders o

    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY
        YEAR(o.OrderDate),
        MONTH(o.OrderDate)
),

MonthlyComparison AS
(
    SELECT
        SalesMonth,
        NetSalesRevenue,
        GrossProfit,

        LAG(NetSalesRevenue) OVER (
            ORDER BY SalesMonth
        ) AS PreviousMonthRevenue

    FROM MonthlySales
)

SELECT
    SalesMonth,

    DATENAME(MONTH, SalesMonth) AS MonthName,

    NetSalesRevenue,

    PreviousMonthRevenue,

    NetSalesRevenue - PreviousMonthRevenue
        AS RevenueChange,

    CAST(
        (NetSalesRevenue - PreviousMonthRevenue)
        * 100.0 /
        NULLIF(PreviousMonthRevenue, 0)
        AS DECIMAL(10,2)
    ) AS MoMGrowthPct,

    SUM(NetSalesRevenue) OVER (
        ORDER BY SalesMonth
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS CumulativeRevenue,

    GrossProfit,

    DENSE_RANK() OVER (
        ORDER BY NetSalesRevenue DESC
    ) AS RevenueRank,

    DENSE_RANK() OVER (
        ORDER BY GrossProfit DESC
    ) AS ProfitRank

FROM MonthlyComparison

ORDER BY SalesMonth;


-- =====================================================
-- SECTION 4: PRODUCT PERFORMANCE AND RANKING
-- =====================================================

;WITH ProductSales AS
(
    SELECT
        p.ProductID,
        p.ProductName,
        c.CategoryName,

        COUNT(DISTINCT o.OrderID) AS DeliveredOrders,

        SUM(od.Quantity) AS UnitsSold,

        CAST(SUM(
            od.Quantity * od.UnitPrice
            - ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
        ) AS DECIMAL(18,2)) AS NetSalesRevenue,

        CAST(SUM(
            od.Quantity * od.UnitCost
        ) AS DECIMAL(18,2)) AS CostOfGoodsSold

    FROM Inventory.Products p

    INNER JOIN Inventory.Categories c
        ON p.CategoryID = c.CategoryID

    INNER JOIN Sales.OrderDetails od
        ON p.ProductID = od.ProductID

    INNER JOIN Sales.Orders o
        ON od.OrderID = o.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY
        p.ProductID,
        p.ProductName,
        c.CategoryName
),

ProductProfit AS
(
    SELECT *,
        NetSalesRevenue - CostOfGoodsSold
            AS GrossProfit
    FROM ProductSales
)

SELECT
    ProductID,
    ProductName,
    CategoryName,
    DeliveredOrders,
    UnitsSold,
    NetSalesRevenue,
    CostOfGoodsSold,
    GrossProfit,

    CAST(
        GrossProfit * 100.0 /
        NULLIF(NetSalesRevenue, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct,

    CAST(
        NetSalesRevenue * 100.0 /
        NULLIF(SUM(NetSalesRevenue) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS RevenueContributionPct,

    DENSE_RANK() OVER (
        ORDER BY NetSalesRevenue DESC
    ) AS RevenueRank,

    DENSE_RANK() OVER (
        ORDER BY UnitsSold DESC
    ) AS UnitsSoldRank,

    DENSE_RANK() OVER (
        ORDER BY GrossProfit DESC
    ) AS ProfitRank

FROM ProductProfit

ORDER BY RevenueRank, ProductID;


-- =====================================================
-- SECTION 5: CATEGORY PERFORMANCE
-- =====================================================

;WITH CategorySales AS
(
    SELECT
        c.CategoryID,
        c.CategoryName,

        COUNT(DISTINCT p.ProductID)
            AS ProductsSold,

        SUM(od.Quantity) AS UnitsSold,

        CAST(SUM(
            od.Quantity * od.UnitPrice
            - ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
        ) AS DECIMAL(18,2)) AS NetSalesRevenue,

        CAST(SUM(
            od.Quantity * od.UnitCost
        ) AS DECIMAL(18,2)) AS CostOfGoodsSold

    FROM Inventory.Categories c

    INNER JOIN Inventory.Products p
        ON c.CategoryID = p.CategoryID

    INNER JOIN Sales.OrderDetails od
        ON p.ProductID = od.ProductID

    INNER JOIN Sales.Orders o
        ON od.OrderID = o.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY
        c.CategoryID,
        c.CategoryName
)

SELECT
    CategoryName,
    ProductsSold,
    UnitsSold,
    NetSalesRevenue,
    CostOfGoodsSold,

    NetSalesRevenue - CostOfGoodsSold
        AS GrossProfit,

    CAST(
        (NetSalesRevenue - CostOfGoodsSold)
        * 100.0 / NULLIF(NetSalesRevenue, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct,

    CAST(
        NetSalesRevenue * 100.0 /
        NULLIF(SUM(NetSalesRevenue) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS RevenueContributionPct,

    DENSE_RANK() OVER (
        ORDER BY NetSalesRevenue DESC
    ) AS RevenueRank,

    DENSE_RANK() OVER (
        ORDER BY
            NetSalesRevenue - CostOfGoodsSold DESC
    ) AS ProfitRank

FROM CategorySales

ORDER BY RevenueRank, CategoryName;


-- =====================================================
-- SECTION 6: PRODUCTS WITHOUT DELIVERED SALES
-- =====================================================

SELECT
    p.ProductID,
    p.ProductName,
    c.CategoryName

FROM Inventory.Products p

INNER JOIN Inventory.Categories c
    ON p.CategoryID = c.CategoryID

WHERE NOT EXISTS
(
    SELECT 1

    FROM Sales.OrderDetails od

    INNER JOIN Sales.Orders o
        ON od.OrderID = o.OrderID

    WHERE od.ProductID = p.ProductID
      AND o.OrderStatus = 'Delivered'
)

ORDER BY p.ProductName;


-- =====================================================
-- SECTION 7: CUSTOMER PERFORMANCE AND RANKING
-- =====================================================

;WITH CustomerSales AS
(
    SELECT
        c.CustomerID,
        c.CustomerType,
        c.Region,

        COUNT(DISTINCT o.OrderID)
            AS DeliveredOrders,

        SUM(od.Quantity) AS UnitsPurchased,

        CAST(SUM(
            od.Quantity * od.UnitPrice
            - ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
        ) AS DECIMAL(18,2)) AS NetSalesRevenue,

        CAST(SUM(
            od.Quantity * od.UnitCost
        ) AS DECIMAL(18,2)) AS CostOfGoodsSold

    FROM Sales.Customers c

    INNER JOIN Sales.Orders o
        ON c.CustomerID = o.CustomerID

    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY
        c.CustomerID,
        c.CustomerType,
        c.Region
)

SELECT
    CustomerID,
    CustomerType,
    Region,
    DeliveredOrders,
    UnitsPurchased,
    NetSalesRevenue,

    NetSalesRevenue - CostOfGoodsSold
        AS GrossProfit,

    CAST(
        NetSalesRevenue /
        NULLIF(DeliveredOrders, 0)
        AS DECIMAL(18,2)
    ) AS AverageOrderValue,

    DENSE_RANK() OVER (
        ORDER BY NetSalesRevenue DESC
    ) AS SpendingRank,

    DENSE_RANK() OVER (
        ORDER BY DeliveredOrders DESC
    ) AS FrequencyRank

FROM CustomerSales

ORDER BY SpendingRank, CustomerID;


-- =====================================================
-- SECTION 8: CUSTOMER RETENTION AND REPEAT PURCHASES
-- =====================================================

;WITH CustomerOrders AS
(
    SELECT
        c.CustomerID,
        COUNT(o.OrderID) AS DeliveredOrders

    FROM Sales.Customers c

    LEFT JOIN Sales.Orders o
        ON c.CustomerID = o.CustomerID
        AND o.OrderStatus = 'Delivered'

    GROUP BY c.CustomerID
)

SELECT
    COUNT(*) AS TotalRegisteredCustomers,

    SUM(CASE
        WHEN DeliveredOrders >= 1 THEN 1
        ELSE 0
    END) AS PurchasingCustomers,

    SUM(CASE
        WHEN DeliveredOrders = 1 THEN 1
        ELSE 0
    END) AS OneTimeCustomers,

    SUM(CASE
        WHEN DeliveredOrders >= 2 THEN 1
        ELSE 0
    END) AS RepeatCustomers,

    SUM(CASE
        WHEN DeliveredOrders = 0 THEN 1
        ELSE 0
    END) AS CustomersWithoutDeliveredOrders,

    CAST(
        SUM(CASE
            WHEN DeliveredOrders >= 2 THEN 1
            ELSE 0
        END) * 100.0
        /
        NULLIF(SUM(CASE
            WHEN DeliveredOrders >= 1 THEN 1
            ELSE 0
        END), 0)
        AS DECIMAL(10,2)
    ) AS RepeatCustomerRatePct

FROM CustomerOrders;


-- =====================================================
-- SECTION 9: CUSTOMER TYPE PERFORMANCE
-- =====================================================

SELECT
    c.CustomerType,

    COUNT(DISTINCT c.CustomerID)
        AS PurchasingCustomers,

    COUNT(DISTINCT o.OrderID)
        AS DeliveredOrders,

    SUM(od.Quantity) AS UnitsSold,

    CAST(SUM(
        od.Quantity * od.UnitPrice
        - ROUND(
            od.Quantity * od.UnitPrice
            * od.DiscountPct / 100.0, 2
        )
    ) AS DECIMAL(18,2)) AS NetSalesRevenue,

    CAST(SUM(
        od.Quantity * od.UnitPrice
        - ROUND(
            od.Quantity * od.UnitPrice
            * od.DiscountPct / 100.0, 2
        )
        - od.Quantity * od.UnitCost
    ) AS DECIMAL(18,2)) AS GrossProfit,

    CAST(
        SUM(
            od.Quantity * od.UnitPrice
            - ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
        )
        / NULLIF(COUNT(DISTINCT c.CustomerID), 0)
        AS DECIMAL(18,2)
    ) AS RevenuePerCustomer

FROM Sales.Customers c

INNER JOIN Sales.Orders o
    ON c.CustomerID = o.CustomerID

INNER JOIN Sales.OrderDetails od
    ON o.OrderID = od.OrderID

WHERE o.OrderStatus = 'Delivered'

GROUP BY c.CustomerType

ORDER BY NetSalesRevenue DESC;


-- =====================================================
-- SECTION 10: REGIONAL SALES PERFORMANCE
-- =====================================================

;WITH RegionalSales AS
(
    SELECT
        c.Region,

        COUNT(DISTINCT c.CustomerID)
            AS PurchasingCustomers,

        COUNT(DISTINCT o.OrderID)
            AS DeliveredOrders,

        SUM(od.Quantity) AS UnitsSold,

        CAST(SUM(
            od.Quantity * od.UnitPrice
            - ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
        ) AS DECIMAL(18,2)) AS NetSalesRevenue,

        CAST(SUM(
            od.Quantity * od.UnitCost
        ) AS DECIMAL(18,2)) AS CostOfGoodsSold

    FROM Sales.Customers c

    INNER JOIN Sales.Orders o
        ON c.CustomerID = o.CustomerID

    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY c.Region
)

SELECT
    Region,
    PurchasingCustomers,
    DeliveredOrders,
    UnitsSold,
    NetSalesRevenue,

    NetSalesRevenue - CostOfGoodsSold
        AS GrossProfit,

    CAST(
        (NetSalesRevenue - CostOfGoodsSold)
        * 100.0 /
        NULLIF(NetSalesRevenue, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct,

    CAST(
        NetSalesRevenue * 100.0 /
        NULLIF(SUM(NetSalesRevenue) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS RevenueContributionPct,

    DENSE_RANK() OVER (
        ORDER BY NetSalesRevenue DESC
    ) AS RevenueRank,

    DENSE_RANK() OVER (
        ORDER BY NetSalesRevenue
                 - CostOfGoodsSold DESC
    ) AS ProfitRank

FROM RegionalSales

ORDER BY RevenueRank, Region;


-- =====================================================
-- SECTION 11: SALES CHANNEL PERFORMANCE
-- =====================================================

;WITH ChannelSales AS
(
    SELECT
        o.SalesChannel,

        COUNT(DISTINCT o.OrderID)
            AS DeliveredOrders,

        SUM(od.Quantity) AS UnitsSold,

        CAST(SUM(
            od.Quantity * od.UnitPrice
            - ROUND(
                od.Quantity * od.UnitPrice
                * od.DiscountPct / 100.0, 2
            )
        ) AS DECIMAL(18,2)) AS NetSalesRevenue,

        CAST(SUM(
            od.Quantity * od.UnitCost
        ) AS DECIMAL(18,2)) AS CostOfGoodsSold

    FROM Sales.Orders o

    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID

    WHERE o.OrderStatus = 'Delivered'

    GROUP BY o.SalesChannel
)

SELECT
    SalesChannel,
    DeliveredOrders,
    UnitsSold,
    NetSalesRevenue,
    CostOfGoodsSold,

    NetSalesRevenue - CostOfGoodsSold
        AS GrossProfit,

    CAST(
        (NetSalesRevenue - CostOfGoodsSold)
        * 100.0 /
        NULLIF(NetSalesRevenue, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMarginPct,

    CAST(
        NetSalesRevenue /
        NULLIF(DeliveredOrders, 0)
        AS DECIMAL(18,2)
    ) AS AverageOrderValue,

    CAST(
        NetSalesRevenue * 100.0 /
        NULLIF(SUM(NetSalesRevenue) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS RevenueContributionPct

FROM ChannelSales

ORDER BY NetSalesRevenue DESC;


-- =====================================================
-- SECTION 12: ORDER PERFORMANCE BY SALES CHANNEL
-- =====================================================

SELECT
    SalesChannel,

    COUNT(*) AS TotalOrders,

    SUM(CASE
        WHEN OrderStatus = 'Delivered' THEN 1
        ELSE 0
    END) AS DeliveredOrders,

    SUM(CASE
        WHEN OrderStatus = 'Shipped' THEN 1
        ELSE 0
    END) AS ShippedOrders,

    SUM(CASE
        WHEN OrderStatus = 'Processing' THEN 1
        ELSE 0
    END) AS ProcessingOrders,

    SUM(CASE
        WHEN OrderStatus = 'Cancelled' THEN 1
        ELSE 0
    END) AS CancelledOrders,

    CAST(
        SUM(CASE
            WHEN OrderStatus = 'Delivered' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS DeliveryRatePct,

    CAST(
        SUM(CASE
            WHEN OrderStatus = 'Cancelled' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS CancellationRatePct

FROM Sales.Orders

GROUP BY SalesChannel

ORDER BY CancellationRatePct DESC;


-- =====================================================
-- SECTION 13: DELIVERY TIME PERFORMANCE
-- =====================================================

SELECT
    COUNT(*) AS DeliveredOrders,

    CAST(AVG(
        CAST(DATEDIFF(
            DAY, OrderDate, ShippedDate
        ) AS DECIMAL(10,2))
    ) AS DECIMAL(10,2))
        AS AvgProcessingDays,

    CAST(AVG(
        CAST(DATEDIFF(
            DAY, ShippedDate, DeliveredDate
        ) AS DECIMAL(10,2))
    ) AS DECIMAL(10,2))
        AS AvgTransitDays,

    CAST(AVG(
        CAST(DATEDIFF(
            DAY, OrderDate, DeliveredDate
        ) AS DECIMAL(10,2))
    ) AS DECIMAL(10,2))
        AS AvgTotalDeliveryDays,

    MIN(DATEDIFF(
        DAY, OrderDate, DeliveredDate
    )) AS FastestDeliveryDays,

    MAX(DATEDIFF(
        DAY, OrderDate, DeliveredDate
    )) AS SlowestDeliveryDays

FROM Sales.Orders

WHERE OrderStatus = 'Delivered';


-- =====================================================
-- SECTION 14: OUTSTANDING ORDERS
-- =====================================================

SELECT
    OrderStatus,
    COUNT(*) AS OutstandingOrders,
    MIN(OrderDate) AS OldestOrderDate,
    MAX(OrderDate) AS LatestOrderDate

FROM Sales.Orders

WHERE OrderStatus IN ('Processing', 'Shipped')

GROUP BY OrderStatus

ORDER BY OutstandingOrders DESC;


-- =====================================================
-- SECTION 16: INVENTORY VALUATION
-- =====================================================

SELECT
    COUNT(*) AS TotalProducts,

    SUM(StockQuantity) AS TotalStockUnits,

    CAST(
        SUM(StockQuantity * UnitCost)
        AS DECIMAL(18,2)
    ) AS TotalInventoryCost,

    CAST(
        SUM(StockQuantity * UnitPrice)
        AS DECIMAL(18,2)
    ) AS PotentialSalesRevenue,

    CAST(
        SUM(StockQuantity * (UnitPrice - UnitCost))
        AS DECIMAL(18,2)
    ) AS PotentialGrossProfit

FROM Inventory.Products;


-- =====================================================
-- SECTION 17: INVENTORY RESTOCKING REQUIREMENTS
-- =====================================================

SELECT
    ProductID,
    ProductName,
    StockQuantity,
    ReorderLevel,

    CASE
        WHEN StockQuantity = 0 THEN 'Out of Stock'
        WHEN StockQuantity <= ReorderLevel
            THEN 'Restock Required'
        ELSE 'Sufficient Stock'
    END AS StockStatus,

    CASE
        WHEN StockQuantity < ReorderLevel
            THEN ReorderLevel - StockQuantity
        ELSE 0
    END AS UnitsBelowReorderLevel

FROM Inventory.Products

ORDER BY StockQuantity ASC, ProductID;


-- =====================================================
-- SECTION 18: INVENTORY VALUE BY CATEGORY
-- =====================================================

SELECT
    c.CategoryName,

    COUNT(p.ProductID) AS TotalProducts,

    SUM(p.StockQuantity) AS TotalStockUnits,

    CAST(
        SUM(p.StockQuantity * p.UnitCost)
        AS DECIMAL(18,2)
    ) AS InventoryCost,

    CAST(
        SUM(p.StockQuantity * p.UnitPrice)
        AS DECIMAL(18,2)
    ) AS PotentialRevenue,

    SUM(CASE
        WHEN p.StockQuantity <= p.ReorderLevel
            THEN 1
        ELSE 0
    END) AS ProductsRequiringRestock

FROM Inventory.Categories c

INNER JOIN Inventory.Products p
    ON c.CategoryID = p.CategoryID

GROUP BY c.CategoryName

ORDER BY InventoryCost DESC;


-- =====================================================
-- SECTION 19: PAYMENT PERFORMANCE
-- =====================================================

SELECT
    COUNT(*) AS TotalPaymentRecords,

    SUM(CASE
        WHEN PaymentStatus = 'Paid' THEN 1
        ELSE 0
    END) AS PaidPayments,

    SUM(CASE
        WHEN PaymentStatus = 'Pending' THEN 1
        ELSE 0
    END) AS PendingPayments,

    SUM(CASE
        WHEN PaymentStatus = 'Cancelled' THEN 1
        ELSE 0
    END) AS CancelledPayments,

    CAST(SUM(CASE
        WHEN PaymentStatus = 'Paid'
            THEN PaymentAmount
        ELSE 0
    END) AS DECIMAL(18,2))
        AS TotalPaymentsReceived,

    CAST(SUM(CASE
        WHEN PaymentStatus = 'Pending'
            THEN PaymentAmount
        ELSE 0
    END) AS DECIMAL(18,2))
        AS TotalOutstandingPayments,

    CAST(
        SUM(CASE
            WHEN PaymentStatus = 'Paid' THEN 1
            ELSE 0
        END) * 100.0
        / NULLIF(SUM(CASE
            WHEN PaymentStatus IN ('Paid', 'Pending')
                THEN 1
            ELSE 0
        END), 0)
        AS DECIMAL(10,2)
    ) AS PaymentCompletionRatePct

FROM Finance.Payments;


-- =====================================================
-- SECTION 20: PAYMENT METHOD PERFORMANCE
-- =====================================================

SELECT
    PaymentMethod,

    COUNT(*) AS SuccessfulPayments,

    CAST(
        SUM(PaymentAmount)
        AS DECIMAL(18,2)
    ) AS TotalPaymentsReceived,

    CAST(
        AVG(PaymentAmount)
        AS DECIMAL(18,2)
    ) AS AveragePaymentAmount,

    CAST(
        COUNT(*) * 100.0
        / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS PaymentFrequencyPct,

    CAST(
        SUM(PaymentAmount) * 100.0
        / NULLIF(SUM(SUM(PaymentAmount)) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS PaymentValueContributionPct

FROM Finance.Payments

WHERE PaymentStatus = 'Paid'

GROUP BY PaymentMethod

ORDER BY TotalPaymentsReceived DESC;


-- =====================================================
-- SECTION 21: OUTSTANDING PAYMENT ANALYSIS
-- =====================================================

SELECT
    o.OrderStatus,

    COUNT(p.PaymentID) AS OutstandingPayments,

    CAST(
        SUM(p.PaymentAmount)
        AS DECIMAL(18,2)
    ) AS OutstandingAmount,

    MIN(o.OrderDate) AS OldestOrderDate,

    MAX(o.OrderDate) AS LatestOrderDate

FROM Finance.Payments p

INNER JOIN Sales.Orders o
    ON p.OrderID = o.OrderID

WHERE p.PaymentStatus = 'Pending'

GROUP BY o.OrderStatus

ORDER BY OutstandingAmount DESC;


-- =====================================================
-- SECTION 22: EXECUTIVE KPI SUMMARY
-- =====================================================

USE Nova_Retail_DB;
GO

;WITH SalesSummary AS
(
    SELECT
        COUNT(DISTINCT o.OrderID) AS DeliveredOrders,
        SUM(od.Quantity) AS UnitsSold,

        SUM(od.Quantity * od.UnitPrice)
            AS GrossSales,

        SUM(ROUND(
            od.Quantity * od.UnitPrice
            * od.DiscountPct / 100.0, 2
        )) AS TotalDiscounts,

        SUM(od.Quantity * od.UnitCost)
            AS CostOfGoodsSold

    FROM Sales.Orders o

    INNER JOIN Sales.OrderDetails od
        ON o.OrderID = od.OrderID

    WHERE o.OrderStatus = 'Delivered'
),

OrderSummary AS
(
    SELECT
        COUNT(*) AS TotalOrders,

        SUM(CASE
            WHEN OrderStatus = 'Cancelled'
            THEN 1 ELSE 0
        END) AS CancelledOrders

    FROM Sales.Orders
)

SELECT
    (SELECT COUNT(*) FROM Sales.Customers)
        AS TotalCustomers,

    (SELECT COUNT(*) FROM Inventory.Products)
        AS TotalProducts,

    o.TotalOrders,
    s.DeliveredOrders,
    s.UnitsSold,

    CAST(s.GrossSales AS DECIMAL(18,2))
        AS GrossSales,

    CAST(s.TotalDiscounts AS DECIMAL(18,2))
        AS TotalDiscounts,

    CAST(
        s.GrossSales - s.TotalDiscounts
        AS DECIMAL(18,2)
    ) AS NetSalesRevenue,

    CAST(s.CostOfGoodsSold AS DECIMAL(18,2))
        AS CostOfGoodsSold,

    CAST(
        s.GrossSales - s.TotalDiscounts
        - s.CostOfGoodsSold
        AS DECIMAL(18,2)
    ) AS GrossProfit,

    CAST(
        (s.GrossSales - s.TotalDiscounts
        - s.CostOfGoodsSold) * 100.0
        / NULLIF(s.GrossSales - s.TotalDiscounts, 0)
        AS DECIMAL(10,2)
    ) AS GrossProfitMarginPct,

    CAST(
        (s.GrossSales - s.TotalDiscounts)
        / NULLIF(s.DeliveredOrders, 0)
        AS DECIMAL(18,2)
    ) AS AverageOrderValue,

    CAST(
        o.CancelledOrders * 100.0
        / NULLIF(o.TotalOrders, 0)
        AS DECIMAL(10,2)
    ) AS CancellationRatePct

FROM SalesSummary s
CROSS JOIN OrderSummary o;