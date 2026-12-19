/*
FILE: 03_Insert_Business_Data.sql
PURPOSE: Populate the eight empty tables with reproducible synthetic data.
PREREQUISITE: Run scripts 01 and 02 on local SQL Server.
All people are fictional; example.invalid email addresses are non-deliverable.
Amounts are GBP; VAT is not modelled. Stock is a snapshot, not a stock ledger.
*/
USE Nova_Retail_DB;
GO
SET XACT_ABORT ON;
SET NOCOUNT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    -- Refuse to append to an existing dataset.
    IF EXISTS (SELECT 1 FROM Inventory.Categories) OR EXISTS (SELECT 1 FROM Inventory.Products)
       OR EXISTS (SELECT 1 FROM Sales.Customers) OR EXISTS (SELECT 1 FROM HR.Departments)
       OR EXISTS (SELECT 1 FROM HR.Employees) OR EXISTS (SELECT 1 FROM Sales.Orders)
       OR EXISTS (SELECT 1 FROM Sales.OrderDetails) OR EXISTS (SELECT 1 FROM Finance.Payments)
        THROW 50002, 'Expected eight empty tables. Do not rerun on populated data.', 1;

    -- A reusable sequence of integers, independent of system table sizes.
    CREATE TABLE #Numbers (n INT PRIMARY KEY);
    ;WITH Digits AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) d(n))
    INSERT #Numbers SELECT a.n + 10*b.n + 100*c.n + 1
    FROM Digits a CROSS JOIN Digits b CROSS JOIN Digits c;

    -- 1. Categories
    INSERT Inventory.Categories (CategoryName) VALUES
    ('Electronics'),('Furniture'),('Clothing'),('Homeware'),('Sports'),('Office Supplies'),('Beauty'),('Garden');

    -- 2. Products: three products per category.
    INSERT Inventory.Products (CategoryID, SKU, ProductName, UnitPrice, UnitCost, StockQuantity, ReorderLevel)
    SELECT c.CategoryID, v.SKU, v.ProductName, v.Price, v.Cost, v.Stock, 15
    FROM (VALUES
    ('Electronics','E01','Laptop',699.00,420.00,35),('Electronics','E02','Monitor',189.00,105.00,42),('Electronics','E03','Headphones',79.00,35.00,12),
    ('Furniture','F01','Office Chair',159.00,80.00,30),('Furniture','F02','Desk',249.00,130.00,9),('Furniture','F03','Bookshelf',89.00,45.00,40),
    ('Clothing','C01','Jacket',65.00,28.00,65),('Clothing','C02','Shirt',29.00,12.00,90),('Clothing','C03','Jeans',45.00,20.00,75),
    ('Homeware','H01','Kettle',39.00,18.00,55),('Homeware','H02','Cookware Set',99.00,48.00,11),('Homeware','H03','Lamp',35.00,15.00,60),
    ('Sports','S01','Yoga Mat',25.00,10.00,80),('Sports','S02','Dumbbell Set',89.00,42.00,25),('Sports','S03','Football',22.00,9.00,70),
    ('Office Supplies','O01','Notebook',8.00,3.00,150),('Office Supplies','O02','Printer',129.00,75.00,8),('Office Supplies','O03','Desk Organiser',19.00,7.00,95),
    ('Beauty','B01','Skincare Set',49.00,20.00,60),('Beauty','B02','Hair Dryer',59.00,27.00,40),('Beauty','B03','Hand Cream',12.00,4.00,120),
    ('Garden','G01','Garden Tools',45.00,21.00,35),('Garden','G02','Planter',24.00,10.00,14),('Garden','G03','Garden Chair',79.00,39.00,28)
    ) v(CategoryName,SKU,ProductName,Price,Cost,Stock)
    JOIN Inventory.Categories c ON c.CategoryName=v.CategoryName;

    -- 3. Customers: fictional labels and reserved email domain.
    INSERT Sales.Customers (FirstName,LastName,Email,City,Region,CustomerType,RegistrationDate)
    SELECT 'Customer', CONCAT('Demo ',n), CONCAT('customer',n,'@example.invalid'),
      CHOOSE(1+(n-1)%6,'London','Manchester','Birmingham','Leeds','Bristol','Northampton'),
      CHOOSE(1+(n-1)%6,'London','North West','West Midlands','Yorkshire','South West','East Midlands'),
      CASE WHEN n%7=0 THEN 'Business' WHEN n%3=0 THEN 'Premium' ELSE 'Standard' END,
      DATEADD(day,n*7,CONVERT(date,'20240101'))
    FROM #Numbers WHERE n<=30;

    -- 4. Departments
    INSERT HR.Departments (DepartmentName,OfficeLocation,AnnualBudget,TargetHeadcount) VALUES
    ('Sales','London',1100000,35),('Operations','Northampton',1200000,30),('Finance','London',500000,12),
    ('HR','Northampton',350000,10),('IT','Manchester',650000,15),('Marketing','London',500000,13),('Customer Service','Manchester',400000,10);

    -- Stable ordinal mappings avoid assuming identity values start at 1.
    SELECT DepartmentID, ROW_NUMBER() OVER (ORDER BY DepartmentName) AS rn INTO #Departments FROM HR.Departments;
    INSERT HR.Employees (DepartmentID,FirstName,LastName,Email,JobTitle,HireDate,AnnualSalary,EmploymentStatus)
    SELECT d.DepartmentID,'Employee',CONCAT('Demo ',n),CONCAT('employee',n,'@example.invalid'),
      CASE WHEN n%10=0 THEN 'Manager' ELSE 'Associate' END,
      DATEADD(day,n*5,CONVERT(date,'20220101')), 25000+(n*137)%30000,
      CASE WHEN n%12=0 THEN 'Former' ELSE 'Active' END
    FROM #Numbers JOIN #Departments d ON d.rn=1+(n-1)%7 WHERE n<=120;

    SELECT CustomerID, ROW_NUMBER() OVER (ORDER BY Email) AS rn INTO #Customers FROM Sales.Customers;
    SELECT e.EmployeeID, ROW_NUMBER() OVER (ORDER BY e.Email) AS rn INTO #SalesStaff
    FROM HR.Employees e JOIN HR.Departments d ON d.DepartmentID=e.DepartmentID
    WHERE d.DepartmentName='Sales' AND e.EmploymentStatus='Active';
    DECLARE @StaffCount INT=(SELECT COUNT(*) FROM #SalesStaff);

    -- 6. Orders: 2025 dates distributed across the year.
    INSERT Sales.Orders (OrderNumber,CustomerID,EmployeeID,OrderDate,OrderStatus,SalesChannel,ShippingCost,ShippedDate,DeliveredDate,CancelledDate)
    SELECT CONCAT('NR-',RIGHT(CONCAT('0000',n),4)),c.CustomerID,e.EmployeeID,x.OrderDate,s.Status,
      CHOOSE(1+(n/10+n)%3,'Online','Store','Telephone'),
      CASE WHEN (n/10+n)%3=1 THEN 0 ELSE 4.95 END,
      CASE WHEN s.Status IN ('Delivered','Shipped') THEN DATEADD(day,1,x.OrderDate) END,
      CASE WHEN s.Status='Delivered' THEN DATEADD(day,3,x.OrderDate) END,
      CASE WHEN s.Status='Cancelled' THEN DATEADD(day,1,x.OrderDate) END
    FROM #Numbers
    JOIN #Customers c ON c.rn=1+(n*7+n/11)%30
    JOIN #SalesStaff e ON e.rn=1+(n-1)%@StaffCount
    CROSS APPLY (VALUES (DATEADD(day,(n*359)/600,CONVERT(date,'20250101')))) x(OrderDate)
    CROSS APPLY (VALUES (CASE n%10 WHEN 0 THEN 'Cancelled' WHEN 1 THEN 'Processing' WHEN 2 THEN 'Shipped' ELSE 'Delivered' END)) s(Status)
    WHERE n<=600;

    -- 7. Two distinct products per order; retain historical price and cost.
    SELECT ProductID,UnitPrice,UnitCost,ROW_NUMBER() OVER (ORDER BY SKU) AS rn INTO #Products FROM Inventory.Products;
    ;WITH O AS (SELECT OrderID,ROW_NUMBER() OVER (ORDER BY OrderNumber) AS rn FROM Sales.Orders)
    INSERT Sales.OrderDetails (OrderID,ProductID,Quantity,UnitPrice,UnitCost,DiscountPct)
    SELECT o.OrderID,p.ProductID,1+(o.rn*3+v.ItemIndex+o.rn/7)%5,p.UnitPrice,p.UnitCost,
      CASE WHEN (o.rn+v.ItemIndex)%5=0 THEN 10 ELSE 0 END
    FROM O o CROSS JOIN (VALUES (0),(1)) v(ItemIndex)
    JOIN #Products p ON p.rn=1+(o.rn*7+o.rn/5+v.ItemIndex*11)%24;

    -- 8. Payments: paid orders include shipping; pending amount is due,
    -- cancelled amount is zero. No VAT or refunds in this simplified model.
    INSERT Finance.Payments (OrderID,PaymentDate,PaymentMethod,PaymentAmount,PaymentStatus)
    SELECT o.OrderID,CASE WHEN o.OrderStatus IN ('Delivered','Shipped') THEN o.OrderDate END,
      CHOOSE(1+CONVERT(int,RIGHT(o.OrderNumber,4))%4,'Card','Bank Transfer','Cash','PayPal'),
      CASE WHEN o.OrderStatus='Cancelled' THEN 0 ELSE a.NetAmount+o.ShippingCost END,
      CASE WHEN o.OrderStatus='Cancelled' THEN 'Cancelled' WHEN o.OrderStatus='Processing' THEN 'Pending' ELSE 'Paid' END
    FROM Sales.Orders o JOIN (
      SELECT OrderID,SUM(ROUND(Quantity*UnitPrice*(1-DiscountPct/100.0),2)) AS NetAmount
      FROM Sales.OrderDetails GROUP BY OrderID
    ) a ON a.OrderID=o.OrderID;

    DROP TABLE #Numbers,#Departments,#Customers,#SalesStaff,#Products;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
-- Initial row-count verification.
SELECT TableName, RecordCount FROM (
 SELECT 'Inventory.Categories' AS TableName, COUNT(*) AS RecordCount FROM Inventory.Categories
 UNION ALL SELECT 'Inventory.Products',COUNT(*) FROM Inventory.Products
 UNION ALL SELECT 'Sales.Customers',COUNT(*) FROM Sales.Customers
 UNION ALL SELECT 'HR.Departments',COUNT(*) FROM HR.Departments
 UNION ALL SELECT 'HR.Employees',COUNT(*) FROM HR.Employees
 UNION ALL SELECT 'Sales.Orders',COUNT(*) FROM Sales.Orders
 UNION ALL SELECT 'Sales.OrderDetails',COUNT(*) FROM Sales.OrderDetails
 UNION ALL SELECT 'Finance.Payments',COUNT(*) FROM Finance.Payments
) r ORDER BY TableName;
SELECT OrderStatus,COUNT(*) AS TotalOrders FROM Sales.Orders GROUP BY OrderStatus;
GO
