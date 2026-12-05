-- Run after index creation. First execution is warm-up; report the next three medians.
-- INDEX(1) recreates the clustered-index baseline while the new index exists.
USE Portfolio_SQL_Optimization;
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
SELECT CustomerID, COUNT_BIG(*) AS TransactionCount, SUM(NetAmount) AS TotalSales
FROM dbo.SalesTransactions WITH (INDEX(1))
WHERE Company = 1000 AND IsCancelled = 0
  AND YEAR(TrnDate) = 2025 AND MONTH(TrnDate) = 6
GROUP BY CustomerID;
GO 4
SELECT CustomerID, COUNT_BIG(*) AS TransactionCount, SUM(NetAmount) AS TotalSales
FROM dbo.SalesTransactions
WHERE Company = 1000 AND IsCancelled = 0
  AND TrnDate >= '20250601' AND TrnDate < '20250701'
GROUP BY CustomerID;
GO 4
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
