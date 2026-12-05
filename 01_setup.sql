-- Run in SSMS on a TEST SQL Server instance only.
USE master;
GO
IF DB_ID(N'Portfolio_SQL_Optimization') IS NULL
    CREATE DATABASE Portfolio_SQL_Optimization;
GO
USE Portfolio_SQL_Optimization;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF OBJECT_ID(N'dbo.SalesTransactions', N'U') IS NOT NULL
    THROW 50001, 'Demo table already exists. Setup skipped; continue to 02_benchmark.sql.', 1;

CREATE TABLE dbo.SalesTransactions (
    TransactionID int NOT NULL CONSTRAINT PK_SalesTransactions PRIMARY KEY CLUSTERED,
    Company int NOT NULL,
    CustomerID int NOT NULL,
    TrnDate date NOT NULL,
    IsCancelled bit NOT NULL,
    NetAmount decimal(12,2) NOT NULL,
    Comments varchar(200) NOT NULL
);

;WITH Digits AS (
    SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) d(n)
), Numbers AS (
    SELECT 1+a.n+10*b.n+100*c.n+1000*d.n+10000*e.n+100000*f.n AS n
    FROM Digits a CROSS JOIN Digits b CROSS JOIN Digits c
    CROSS JOIN Digits d CROSS JOIN Digits e CROSS JOIN Digits f
)
INSERT dbo.SalesTransactions
    (TransactionID, Company, CustomerID, TrnDate, IsCancelled, NetAmount, Comments)
SELECT n, 1000+n%5, 1+(n*37)%20003,
       DATEADD(day, (n*17)%1096, CONVERT(date,'20230101',112)),
       CASE WHEN n%11=0 THEN 1 ELSE 0 END,
       CAST((1000+(n*97)%150000)/100.0 AS decimal(12,2)),
       CONCAT('Synthetic ERP transaction ',n)
FROM Numbers;
SELECT COUNT_BIG(*) AS TotalRows, MIN(TrnDate) AS FirstDate,
       MAX(TrnDate) AS LastDate FROM dbo.SalesTransactions;
GO
