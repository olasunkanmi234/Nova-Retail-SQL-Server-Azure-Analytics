/*
FILE: 04_Validate_Database.sql
PURPOSE: Read-only quality checks for the synthetic retail dataset.
PREREQUISITE: Execute scripts 01, 02 and corrected 03.
*/
USE Nova_Retail_DB;
GO
SET NOCOUNT ON;
-- 1. Expected versus actual record counts.
SELECT TableName, ExpectedCount, ActualCount,
 CASE WHEN ExpectedCount=ActualCount THEN 'PASS' ELSE 'FAIL' END AS Result
FROM (
 SELECT 'Inventory.Categories' AS TableName, 8 AS ExpectedCount, COUNT(*) AS ActualCount FROM Inventory.Categories
 UNION ALL SELECT 'Inventory.Products',24,COUNT(*) FROM Inventory.Products
 UNION ALL SELECT 'Sales.Customers',30,COUNT(*) FROM Sales.Customers
 UNION ALL SELECT 'HR.Departments',7,COUNT(*) FROM HR.Departments
 UNION ALL SELECT 'HR.Employees',120,COUNT(*) FROM HR.Employees
 UNION ALL SELECT 'Sales.Orders',600,COUNT(*) FROM Sales.Orders
 UNION ALL SELECT 'Sales.OrderDetails',1200,COUNT(*) FROM Sales.OrderDetails
 UNION ALL SELECT 'Finance.Payments',600,COUNT(*) FROM Finance.Payments
) r ORDER BY TableName;

-- 2. Quality checks: each count should be zero.
;WITH OrderTotals AS (
 SELECT OrderID, COUNT(*) AS LineCount,
 SUM(ROUND(Quantity*UnitPrice*(1-DiscountPct/100.0),2)) AS NetAmount
 FROM Sales.OrderDetails GROUP BY OrderID
), Checks AS (
 SELECT 'Duplicate customer emails' AS CheckName, COUNT(*) AS Issues FROM (SELECT Email FROM Sales.Customers GROUP BY Email HAVING COUNT(*)>1) d
 UNION ALL SELECT 'Duplicate product SKUs',COUNT(*) FROM (SELECT SKU FROM Inventory.Products GROUP BY SKU HAVING COUNT(*)>1) d
 UNION ALL SELECT 'Duplicate order numbers',COUNT(*) FROM (SELECT OrderNumber FROM Sales.Orders GROUP BY OrderNumber HAVING COUNT(*)>1) d
 UNION ALL SELECT 'Duplicate order-product pairs',COUNT(*) FROM (SELECT OrderID,ProductID FROM Sales.OrderDetails GROUP BY OrderID,ProductID HAVING COUNT(*)>1) d
 UNION ALL SELECT 'Duplicate payment order IDs',COUNT(*) FROM (SELECT OrderID FROM Finance.Payments GROUP BY OrderID HAVING COUNT(*)>1) d
 UNION ALL SELECT 'Missing or blank customer emails',COUNT(*) FROM Sales.Customers WHERE Email IS NULL OR LTRIM(RTRIM(Email))=''
 UNION ALL SELECT 'Missing or blank product names',COUNT(*) FROM Inventory.Products WHERE ProductName IS NULL OR LTRIM(RTRIM(ProductName))=''
 UNION ALL SELECT 'Orders before registration or hire',COUNT(*) FROM Sales.Orders o JOIN Sales.Customers c ON c.CustomerID=o.CustomerID JOIN HR.Employees e ON e.EmployeeID=o.EmployeeID WHERE o.OrderDate<c.RegistrationDate OR o.OrderDate<e.HireDate
 UNION ALL SELECT 'Invalid order lifecycle dates',COUNT(*) FROM Sales.Orders WHERE (ShippedDate<OrderDate OR DeliveredDate<ShippedDate OR CancelledDate<OrderDate) OR NOT (
 (OrderStatus='Delivered' AND ShippedDate IS NOT NULL AND DeliveredDate IS NOT NULL AND CancelledDate IS NULL) OR
 (OrderStatus='Shipped' AND ShippedDate IS NOT NULL AND DeliveredDate IS NULL AND CancelledDate IS NULL) OR
 (OrderStatus='Processing' AND ShippedDate IS NULL AND DeliveredDate IS NULL AND CancelledDate IS NULL) OR
 (OrderStatus='Cancelled' AND ShippedDate IS NULL AND DeliveredDate IS NULL AND CancelledDate IS NOT NULL))
 UNION ALL SELECT 'Invalid quantities, prices or discounts',COUNT(*) FROM Sales.OrderDetails WHERE Quantity<=0 OR UnitPrice<=0 OR UnitCost<0 OR DiscountPct NOT BETWEEN 0 AND 100
 UNION ALL SELECT 'Orders without exactly two lines',COUNT(*) FROM Sales.Orders o LEFT JOIN OrderTotals t ON t.OrderID=o.OrderID WHERE ISNULL(t.LineCount,0)<>2
 UNION ALL SELECT 'Missing payment records',COUNT(*) FROM Sales.Orders o LEFT JOIN Finance.Payments p ON p.OrderID=o.OrderID WHERE p.PaymentID IS NULL
 UNION ALL SELECT 'Payment amount mismatches',COUNT(*) FROM Sales.Orders o JOIN Finance.Payments p ON p.OrderID=o.OrderID LEFT JOIN OrderTotals t ON t.OrderID=o.OrderID WHERE t.OrderID IS NULL OR p.PaymentAmount<>CASE WHEN o.OrderStatus='Cancelled' THEN 0 ELSE t.NetAmount+o.ShippingCost END
 UNION ALL SELECT 'Payment status or date mismatches',COUNT(*) FROM Sales.Orders o JOIN Finance.Payments p ON p.OrderID=o.OrderID WHERE p.PaymentStatus<>CASE WHEN o.OrderStatus='Cancelled' THEN 'Cancelled' WHEN o.OrderStatus='Processing' THEN 'Pending' ELSE 'Paid' END OR (p.PaymentStatus='Paid' AND (p.PaymentDate IS NULL OR p.PaymentDate<o.OrderDate)) OR (p.PaymentStatus<>'Paid' AND p.PaymentDate IS NOT NULL)
 UNION ALL SELECT 'Disabled or untrusted foreign keys',COUNT(*) FROM sys.foreign_keys WHERE SCHEMA_NAME(schema_id) IN ('Sales','Inventory','HR','Finance') AND (is_disabled=1 OR is_not_trusted=1)
)
SELECT CheckName, Issues, CASE WHEN Issues=0 THEN 'PASS' ELSE 'FAIL' END AS Result FROM Checks ORDER BY CheckName;

-- 3. Check existing foreign key and CHECK constraint violations.
-- Expected: no violation rows.
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;

-- 4. Business distributions for review.
SELECT OrderStatus,COUNT(*) AS TotalOrders FROM Sales.Orders GROUP BY OrderStatus ORDER BY OrderStatus;
SELECT PaymentStatus,COUNT(*) AS TotalPayments FROM Finance.Payments GROUP BY PaymentStatus ORDER BY PaymentStatus;
GO
