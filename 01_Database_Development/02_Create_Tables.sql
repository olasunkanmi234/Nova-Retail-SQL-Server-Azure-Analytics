/*
FILE: 02_Create_Tables.sql
PLATFORM: Microsoft SQL Server
PURPOSE: Create eight related business tables in an empty Nova_Retail_DB.
PREREQUISITE: Execute 01_Create_Database.sql first.
*/
USE Nova_Retail_DB;
GO
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    -- 1. Product categories
    CREATE TABLE Inventory.Categories (
        CategoryID INT IDENTITY(1,1) PRIMARY KEY,
        CategoryName NVARCHAR(100) NOT NULL UNIQUE,
        Description NVARCHAR(250) NULL,
        IsActive BIT NOT NULL DEFAULT 1
    );

    -- 2. Products: each product belongs to a category.
    CREATE TABLE Inventory.Products (
        ProductID INT IDENTITY(1,1) PRIMARY KEY,
        CategoryID INT NOT NULL,
        SKU NVARCHAR(30) NOT NULL UNIQUE,
        ProductName NVARCHAR(150) NOT NULL,
        UnitPrice DECIMAL(12,2) NOT NULL CHECK (UnitPrice > 0),
        UnitCost DECIMAL(12,2) NOT NULL CHECK (UnitCost >= 0),
        StockQuantity INT NOT NULL DEFAULT 0 CHECK (StockQuantity >= 0),
        ReorderLevel INT NOT NULL DEFAULT 10 CHECK (ReorderLevel >= 0),
        IsActive BIT NOT NULL DEFAULT 1,
        CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID)
            REFERENCES Inventory.Categories(CategoryID)
    );

    -- 3. Customers: use synthetic information only.
    CREATE TABLE Sales.Customers (
        CustomerID INT IDENTITY(1,1) PRIMARY KEY,
        FirstName NVARCHAR(60) NOT NULL,
        LastName NVARCHAR(60) NOT NULL,
        Email NVARCHAR(254) NOT NULL UNIQUE,
        City NVARCHAR(100) NOT NULL,
        Region NVARCHAR(100) NOT NULL,
        CustomerType NVARCHAR(20) NOT NULL DEFAULT 'Standard'
            CHECK (CustomerType IN ('Standard','Premium','Business')),
        RegistrationDate DATE NOT NULL,
        IsActive BIT NOT NULL DEFAULT 1
    );

    -- 4. Departments
    CREATE TABLE HR.Departments (
        DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
        DepartmentName NVARCHAR(100) NOT NULL UNIQUE,
        OfficeLocation NVARCHAR(100) NOT NULL,
        AnnualBudget DECIMAL(14,2) NOT NULL CHECK (AnnualBudget >= 0),
        TargetHeadcount INT NOT NULL CHECK (TargetHeadcount >= 0)
    );

    -- 5. Employees: each employee belongs to a department.
    CREATE TABLE HR.Employees (
        EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
        DepartmentID INT NOT NULL,
        FirstName NVARCHAR(60) NOT NULL,
        LastName NVARCHAR(60) NOT NULL,
        Email NVARCHAR(254) NOT NULL UNIQUE,
        JobTitle NVARCHAR(100) NOT NULL,
        HireDate DATE NOT NULL,
        AnnualSalary DECIMAL(12,2) NOT NULL CHECK (AnnualSalary > 0),
        EmploymentStatus NVARCHAR(20) NOT NULL DEFAULT 'Active'
            CHECK (EmploymentStatus IN ('Active','Former')),
        CONSTRAINT FK_Employees_Departments FOREIGN KEY (DepartmentID)
            REFERENCES HR.Departments(DepartmentID)
    );

    -- 6. Orders: customer and employee references.
    CREATE TABLE Sales.Orders (
        OrderID INT IDENTITY(1,1) PRIMARY KEY,
        OrderNumber NVARCHAR(30) NOT NULL UNIQUE,
        CustomerID INT NOT NULL,
        EmployeeID INT NOT NULL,
        OrderDate DATE NOT NULL,
        OrderStatus NVARCHAR(20) NOT NULL DEFAULT 'Processing'
            CHECK (OrderStatus IN ('Processing','Shipped','Delivered','Cancelled')),
        SalesChannel NVARCHAR(20) NOT NULL
            CHECK (SalesChannel IN ('Online','Store','Telephone')),
        ShippingCost DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (ShippingCost >= 0),
        ShippedDate DATE NULL,
        DeliveredDate DATE NULL,
        CancelledDate DATE NULL,
        CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID)
            REFERENCES Sales.Customers(CustomerID),
        CONSTRAINT FK_Orders_Employees FOREIGN KEY (EmployeeID)
            REFERENCES HR.Employees(EmployeeID),
        CONSTRAINT CK_Orders_Dates CHECK (
            (ShippedDate IS NULL OR ShippedDate >= OrderDate) AND
            (DeliveredDate IS NULL OR (ShippedDate IS NOT NULL AND DeliveredDate >= ShippedDate)) AND
            (CancelledDate IS NULL OR CancelledDate >= OrderDate)
        )
    );

    -- 7. Order lines: retain price and cost at the time of sale.
    CREATE TABLE Sales.OrderDetails (
        OrderDetailID INT IDENTITY(1,1) PRIMARY KEY,
        OrderID INT NOT NULL,
        ProductID INT NOT NULL,
        Quantity INT NOT NULL CHECK (Quantity > 0),
        UnitPrice DECIMAL(12,2) NOT NULL CHECK (UnitPrice > 0),
        UnitCost DECIMAL(12,2) NOT NULL CHECK (UnitCost >= 0),
        DiscountPct DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (DiscountPct BETWEEN 0 AND 100),
        CONSTRAINT UQ_OrderDetails_Order_Product UNIQUE (OrderID, ProductID),
        CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID)
            REFERENCES Sales.Orders(OrderID),
        CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID)
            REFERENCES Inventory.Products(ProductID)
    );

    -- 8. Payments: simplified model, at most one payment record per order.
    CREATE TABLE Finance.Payments (
        PaymentID INT IDENTITY(1,1) PRIMARY KEY,
        OrderID INT NOT NULL UNIQUE,
        PaymentDate DATE NULL,
        PaymentMethod NVARCHAR(30) NOT NULL
            CHECK (PaymentMethod IN ('Card','Bank Transfer','Cash','PayPal')),
        PaymentAmount DECIMAL(14,2) NOT NULL CHECK (PaymentAmount >= 0),
        PaymentStatus NVARCHAR(20) NOT NULL DEFAULT 'Pending'
            CHECK (PaymentStatus IN ('Paid','Pending','Cancelled')),
        CONSTRAINT FK_Payments_Orders FOREIGN KEY (OrderID)
            REFERENCES Sales.Orders(OrderID),
        CONSTRAINT CK_Payments_Paid CHECK (PaymentStatus <> 'Paid' OR PaymentDate IS NOT NULL)
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- Validation: list company tables and count keys.
SELECT SCHEMA_NAME(schema_id) AS SchemaName, name AS TableName
FROM sys.tables
WHERE SCHEMA_NAME(schema_id) IN ('Inventory','Sales','HR','Finance')
ORDER BY SchemaName, TableName;

SELECT
    (SELECT COUNT(*) FROM sys.tables WHERE SCHEMA_NAME(schema_id) IN ('Inventory','Sales','HR','Finance')) AS TotalTables,
    (SELECT COUNT(*) FROM sys.key_constraints WHERE type = 'PK' AND SCHEMA_NAME(schema_id) IN ('Inventory','Sales','HR','Finance')) AS PrimaryKeys,
    (SELECT COUNT(*) FROM sys.foreign_keys WHERE SCHEMA_NAME(schema_id) IN ('Inventory','Sales','HR','Finance')) AS ForeignKeys;
GO
