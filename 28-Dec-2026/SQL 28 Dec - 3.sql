
Use SalesPerformanceDB;
SELECT
    OBJECT_NAME(ps.object_id) AS TableName,
    ps.index_id,
    SUM(ps.row_count) AS TotalRows,
    SUM(ps.used_page_count) AS UsedPages,
    CAST(SUM(ps.used_page_count) * 8.0 / 1024 AS DECIMAL(10,2)) AS SizeMB
FROM sys.dm_db_partition_stats ps
WHERE ps.object_id IN (OBJECT_ID('Customers'), OBJECT_ID('Products'), OBJECT_ID('Sales'))
  AND ps.index_id IN (0, 1)
GROUP BY ps.object_id, ps.index_id;

SELECT TOP 10 * FROM Customers;

SELECT TOP 10 * FROM Products;

SELECT TOP 10 * FROM Sales;

SELECT DISTINCT City FROM Customers ORDER BY City;

SELECT DISTINCT CustomerType FROM Customers ORDER BY CustomerType;

SELECT DISTINCT Category FROM Products ORDER BY Category;

SELECT DISTINCT PaymentMode FROM Sales ORDER BY PaymentMode;

SELECT DISTINCT OrderStatus FROM Sales ORDER BY OrderStatus;

SELECT City, CustomerType, COUNT(*) AS CustomerCount
FROM Customers
GROUP BY City, CustomerType
ORDER BY City, CustomerType;

SELECT
    Category,
    COUNT(*) AS ProductCount,
    MIN(Price) AS MinPrice,
    MAX(Price) AS MaxPrice,
    CAST(AVG(Price) AS DECIMAL(10,2)) AS AvgPrice
FROM Products
GROUP BY Category
ORDER BY ProductCount DESC;

SELECT
    COUNT(*) AS TotalOrders,
    SUM(CAST(Quantity AS BIGINT)) AS TotalUnitsSold,
    SUM(TotalAmount) AS GrossRevenue,
    CAST(AVG(TotalAmount) AS DECIMAL(12,2)) AS AvgOrderValue,
    MIN(SaleDate) AS FirstSaleDate,
    MAX(SaleDate) AS LastSaleDate
FROM Sales;

SELECT OrderStatus, COUNT(*) AS OrderCount, SUM(TotalAmount) AS TotalRevenue
FROM Sales
GROUP BY OrderStatus
ORDER BY TotalRevenue DESC;

SELECT
    PaymentMode,
    COUNT(*) AS OrderCount,
    SUM(TotalAmount) AS TotalRevenue,
    CAST(AVG(TotalAmount) AS DECIMAL(12,2)) AS AvgOrderValue
FROM Sales
GROUP BY PaymentMode
ORDER BY TotalRevenue DESC;

SELECT *
FROM Customers
WHERE CustomerId = 50000;

SELECT *
FROM Customers
WHERE Email = 'customer50000@example.com';

SELECT *
FROM Sales
WHERE SaleId = 500000;

SELECT *
FROM Sales
WHERE CustomerId = 25000
ORDER BY SaleDate DESC;

SELECT *
FROM Sales
WHERE SaleDate >= '2025-06-01' AND SaleDate < '2025-07-01';

SELECT *
FROM Sales
WHERE OrderStatus = 'Pending'
  AND PaymentMode = 'UPI'
  AND SaleDate >= '2026-01-01'
  AND SaleDate < '2026-02-01';

SELECT COUNT(*) AS Orders2025, SUM(TotalAmount) AS Revenue2025
FROM Sales
WHERE YEAR(SaleDate) = 2025;

SELECT COUNT(*) AS Orders2025, SUM(TotalAmount) AS Revenue2025
FROM Sales
WHERE SaleDate >= '2025-01-01' AND SaleDate < '2026-01-01';

SELECT c.City, COUNT(s.SaleId) AS OrderCount, SUM(s.TotalAmount) AS DeliveredRevenue
FROM Sales s
INNER JOIN Customers c ON s.CustomerId = c.CustomerId
WHERE s.OrderStatus = 'Delivered'
GROUP BY c.City
ORDER BY DeliveredRevenue DESC;

SELECT
    c.CustomerType,
    COUNT(s.SaleId) AS OrderCount,
    SUM(s.TotalAmount) AS DeliveredRevenue,
    CAST(AVG(s.TotalAmount) AS DECIMAL(12,2)) AS AvgOrderValue
FROM Sales s
INNER JOIN Customers c ON s.CustomerId = c.CustomerId
WHERE s.OrderStatus = 'Delivered'
GROUP BY c.CustomerType
ORDER BY DeliveredRevenue DESC;

SELECT
    p.Category,
    COUNT(s.SaleId) AS OrderCount,
    SUM(CAST(s.Quantity AS BIGINT)) AS UnitsSold,
    SUM(s.TotalAmount) AS DeliveredRevenue
FROM Sales s
INNER JOIN Products p ON s.ProductId = p.ProductId
WHERE s.OrderStatus = 'Delivered'
GROUP BY p.Category
ORDER BY DeliveredRevenue DESC;

SELECT TOP 10
    c.CustomerId,
    c.CustomerName,
    c.City,
    c.CustomerType,
    COUNT(s.SaleId) AS TotalOrders,
    SUM(s.TotalAmount) AS TotalSpent
FROM Sales s
INNER JOIN Customers c ON s.CustomerId = c.CustomerId
WHERE s.OrderStatus = 'Delivered'
GROUP BY c.CustomerId, c.CustomerName, c.City, c.CustomerType
ORDER BY TotalSpent DESC;

SELECT TOP 10
    p.ProductId,
    p.ProductName,
    p.Category,
    SUM(CAST(s.Quantity AS BIGINT)) AS TotalUnitsSold,
    SUM(s.TotalAmount) AS TotalRevenue
FROM Sales s
INNER JOIN Products p ON s.ProductId = p.ProductId
WHERE s.OrderStatus = 'Delivered'
GROUP BY p.ProductId, p.ProductName, p.Category
ORDER BY TotalRevenue DESC;

SELECT
    YEAR(SaleDate) AS SaleYear,
    MONTH(SaleDate) AS SaleMonth,
    COUNT(*) AS OrderCount,
    SUM(TotalAmount) AS MonthlyRevenue
FROM Sales
WHERE OrderStatus = 'Delivered'
GROUP BY YEAR(SaleDate), MONTH(SaleDate)
ORDER BY SaleYear, SaleMonth;

WITH MonthlySales AS (
    SELECT
        YEAR(SaleDate) AS SaleYear,
        MONTH(SaleDate) AS SaleMonth,
        SUM(TotalAmount) AS MonthlyRevenue
    FROM Sales
    WHERE OrderStatus = 'Delivered'
    GROUP BY YEAR(SaleDate), MONTH(SaleDate)
)
SELECT
    SaleYear,
    SaleMonth,
    MonthlyRevenue,
    SUM(MonthlyRevenue) OVER (ORDER BY SaleYear, SaleMonth ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS RunningTotalRevenue
FROM MonthlySales
ORDER BY SaleYear, SaleMonth;

WITH MonthlySales AS (
    SELECT
        YEAR(SaleDate) AS SaleYear,
        MONTH(SaleDate) AS SaleMonth,
        SUM(TotalAmount) AS MonthlyRevenue
    FROM Sales
    WHERE OrderStatus = 'Delivered'
    GROUP BY YEAR(SaleDate), MONTH(SaleDate)
)
SELECT
    SaleYear,
    SaleMonth,
    MonthlyRevenue,
    LAG(MonthlyRevenue) OVER (ORDER BY SaleYear, SaleMonth) AS PrevMonthRevenue,
    MonthlyRevenue - LAG(MonthlyRevenue) OVER (ORDER BY SaleYear, SaleMonth) AS MoMDifference
FROM MonthlySales
ORDER BY SaleYear, SaleMonth;

SELECT c.CustomerId, c.CustomerName, c.City, c.CustomerType
FROM Customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM Sales s
    WHERE s.CustomerId = c.CustomerId
);

SELECT p.ProductId, p.ProductName, p.Category, p.Price
FROM Products p
WHERE NOT EXISTS (
    SELECT 1
    FROM Sales s
    WHERE s.ProductId = p.ProductId
);

SELECT
    PaymentMode,
    SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END) AS DeliveredCount,
    SUM(CASE WHEN OrderStatus = 'Pending' THEN 1 ELSE 0 END) AS PendingCount,
    SUM(CASE WHEN OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) AS CancelledCount,
    COUNT(*) AS TotalOrders
FROM Sales
GROUP BY PaymentMode
ORDER BY TotalOrders DESC;

SELECT
    c.City,
    SUM(CASE WHEN s.PaymentMode = 'UPI' THEN s.TotalAmount ELSE 0 END) AS UPIRevenue,
    SUM(CASE WHEN s.PaymentMode = 'Credit Card' THEN s.TotalAmount ELSE 0 END) AS CreditCardRevenue,
    SUM(CASE WHEN s.PaymentMode = 'Debit Card' THEN s.TotalAmount ELSE 0 END) AS DebitCardRevenue,
    SUM(CASE WHEN s.PaymentMode = 'Cash' THEN s.TotalAmount ELSE 0 END) AS CashRevenue
FROM Sales s
INNER JOIN Customers c ON s.CustomerId = c.CustomerId
WHERE s.OrderStatus = 'Delivered'
GROUP BY c.City
ORDER BY c.City;

SELECT
    c.City,
    COUNT(*) AS TotalOrders,
    SUM(CASE WHEN s.OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) AS CancelledOrders,
    CAST(SUM(CASE WHEN s.OrderStatus = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS CancellationRatePct
FROM Sales s
INNER JOIN Customers c ON s.CustomerId = c.CustomerId
GROUP BY c.City
ORDER BY CancellationRatePct DESC;

WITH ProductRevenue AS (
    SELECT
        p.Category,
        p.ProductId,
        p.ProductName,
        SUM(s.TotalAmount) AS TotalRevenue,
        DENSE_RANK() OVER (PARTITION BY p.Category ORDER BY SUM(s.TotalAmount) DESC) AS RevenueRank
    FROM Sales s
    INNER JOIN Products p ON s.ProductId = p.ProductId
    WHERE s.OrderStatus = 'Delivered'
    GROUP BY p.Category, p.ProductId, p.ProductName
)
SELECT Category, ProductId, ProductName, TotalRevenue, RevenueRank
FROM ProductRevenue
WHERE RevenueRank <= 3
ORDER BY Category, RevenueRank, ProductId;

WITH CityCustomerSpend AS (
    SELECT
        c.City,
        c.CustomerId,
        c.CustomerName,
        SUM(s.TotalAmount) AS TotalSpent,
        ROW_NUMBER() OVER (PARTITION BY c.City ORDER BY SUM(s.TotalAmount) DESC, c.CustomerId ASC) AS CityRank
    FROM Sales s
    INNER JOIN Customers c ON s.CustomerId = c.CustomerId
    WHERE s.OrderStatus = 'Delivered'
    GROUP BY c.City, c.CustomerId, c.CustomerName
)
SELECT City, CityRank, CustomerId, CustomerName, TotalSpent
FROM CityCustomerSpend
WHERE CityRank <= 5
ORDER BY City, CityRank;

WITH CustomerTotals AS (
    SELECT CustomerId, SUM(TotalAmount) AS TotalSpent
    FROM Sales
    WHERE OrderStatus = 'Delivered'
    GROUP BY CustomerId
)
SELECT c.CustomerId, c.CustomerName, c.City, c.CustomerType, ct.TotalSpent
FROM CustomerTotals ct
INNER JOIN Customers c ON ct.CustomerId = c.CustomerId
WHERE ct.TotalSpent > (SELECT AVG(TotalSpent) FROM CustomerTotals)
ORDER BY ct.TotalSpent DESC;

SELECT
    c.CustomerId,
    c.CustomerName,
    c.CustomerType,
    COUNT(s.SaleId) AS DeliveredOrders,
    SUM(s.TotalAmount) AS TotalSpent
FROM Sales s
INNER JOIN Customers c ON s.CustomerId = c.CustomerId
WHERE s.OrderStatus = 'Delivered'
GROUP BY c.CustomerId, c.CustomerName, c.CustomerType
HAVING COUNT(s.SaleId) > 10
ORDER BY TotalSpent DESC;

SELECT TOP 100
    s.SaleId,
    c.CustomerName,
    c.City,
    c.CustomerType,
    p.ProductName,
    p.Category,
    s.SaleDate,
    s.Quantity,
    s.UnitPrice,
    s.TotalAmount,
    s.PaymentMode,
    s.OrderStatus
FROM Sales s
INNER JOIN Customers c ON s.CustomerId = c.CustomerId
INNER JOIN Products p ON s.ProductId = p.ProductId
ORDER BY s.SaleDate DESC;