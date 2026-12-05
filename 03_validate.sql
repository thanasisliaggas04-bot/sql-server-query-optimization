USE Portfolio_SQL_Optimization;
GO
SET NOCOUNT ON;
DROP TABLE IF EXISTS #Before;
DROP TABLE IF EXISTS #After;
SELECT CustomerID, COUNT_BIG(*) AS TransactionCount, SUM(NetAmount) AS TotalSales
INTO #Before FROM dbo.SalesTransactions
WHERE Company = 1000 AND IsCancelled = 0
  AND YEAR(TrnDate) = 2025 AND MONTH(TrnDate) = 6
GROUP BY CustomerID;
SELECT CustomerID, COUNT_BIG(*) AS TransactionCount, SUM(NetAmount) AS TotalSales
INTO #After FROM dbo.SalesTransactions
WHERE Company = 1000 AND IsCancelled = 0
  AND TrnDate >= '20250601' AND TrnDate < '20250701'
GROUP BY CustomerID;
SELECT 'Before' AS Version, COUNT_BIG(*) AS CustomerCount,
       SUM(TransactionCount) AS TransactionCount, SUM(TotalSales) AS TotalSales
FROM #Before
UNION ALL
SELECT 'After', COUNT_BIG(*), SUM(TransactionCount), SUM(TotalSales) FROM #After;
SELECT CASE WHEN EXISTS (SELECT * FROM #Before EXCEPT SELECT * FROM #After)
                  OR EXISTS (SELECT * FROM #After EXCEPT SELECT * FROM #Before)
            THEN 'FAIL: Results differ' ELSE 'PASS: Identical results' END AS Validation;
DROP TABLE #Before, #After;
GO
-- Optional: measure storage used by each index.
SELECT i.name AS IndexName, SUM(p.used_page_count)*8.0/1024 AS UsedMB
FROM sys.indexes i
JOIN sys.dm_db_partition_stats p ON p.object_id=i.object_id AND p.index_id=i.index_id
WHERE i.object_id=OBJECT_ID(N'dbo.SalesTransactions')
GROUP BY i.name;
GO
