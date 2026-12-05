-- Run after 01_setup.sql. Enable Include Actual Execution Plan (Ctrl+M).
USE Portfolio_SQL_Optimization;
GO
-- A. Reset the demo index to establish a fair unindexed baseline.
DROP INDEX IF EXISTS IX_SalesTransactions_Company_Cancelled_Date ON dbo.SalesTransactions;
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
-- B. Baseline: run once to warm up, then three times to record metrics.
SELECT CustomerID, COUNT_BIG(*) AS TransactionCount, SUM(NetAmount) AS TotalSales
FROM dbo.SalesTransactions
WHERE Company = 1000 AND IsCancelled = 0
  AND YEAR(TrnDate) = 2025 AND MONTH(TrnDate) = 6
GROUP BY CustomerID;
GO
-- C. Rewrite only, still no nonclustered index.
SELECT CustomerID, COUNT_BIG(*) AS TransactionCount, SUM(NetAmount) AS TotalSales
FROM dbo.SalesTransactions
WHERE Company = 1000 AND IsCancelled = 0
  AND TrnDate >= '20250601' AND TrnDate < '20250701'
GROUP BY CustomerID;
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
-- D. Add a covering index. Creation time is excluded from query timings.
CREATE NONCLUSTERED INDEX IX_SalesTransactions_Company_Cancelled_Date
ON dbo.SalesTransactions (Company, IsCancelled, TrnDate)
INCLUDE (CustomerID, NetAmount);
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
-- E. Original query with the covering index (optional).
SELECT CustomerID, COUNT_BIG(*) AS TransactionCount, SUM(NetAmount) AS TotalSales
FROM dbo.SalesTransactions
WHERE Company = 1000 AND IsCancelled = 0
  AND YEAR(TrnDate) = 2025 AND MONTH(TrnDate) = 6
GROUP BY CustomerID;
GO
-- F. Optimized query + covering index.
SELECT CustomerID, COUNT_BIG(*) AS TransactionCount, SUM(NetAmount) AS TotalSales
FROM dbo.SalesTransactions
WHERE Company = 1000 AND IsCancelled = 0
  AND TrnDate >= '20250601' AND TrnDate < '20250701'
GROUP BY CustomerID;
GO
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
