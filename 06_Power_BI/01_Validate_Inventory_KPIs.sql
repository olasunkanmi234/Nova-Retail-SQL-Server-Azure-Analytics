USE Nova_Retail_DB;
GO

-- Final Inventory KPI Validation

SELECT
    COUNT(DISTINCT ProductID) AS TotalProducts,
    SUM(StockQuantity) AS TotalStockQuantity,
    SUM(StockQuantity * UnitCost) AS InventoryValue,
    SUM(
        CASE
            WHEN StockQuantity <= ReorderLevel
                 AND IsActive = 1
            THEN 1
            ELSE 0
        END
    ) AS ProductsRequiringRestock
FROM Inventory.Products;
