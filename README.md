# SQL Server Query Optimization | ERP Sales Reporting

![Benchmark summary](assets/benchmark-summary.svg)

## Overview

A personal, reproducible T-SQL performance case study on a deterministic dataset of **1,000,000 synthetic ERP sales transactions**. The report aggregates June 2025 sales by customer for one company, excluding cancelled transactions. No confidential customer data or paid-client work is represented.

## Results

Measured on a SQL Server test instance on December 5, 2026, using SSMS. After one warm-up per version, the median of three executions was recorded.

| Metric | Baseline | Optimized | Change |
|---|---:|---:|---:|
| Logical reads (SalesTransactions) | 8,835 | 23 | **99.74% lower** |
| Elapsed time | 129 ms | 79 ms | **38.76% lower** |
| Reported CPU time | 110 ms | 0 ms | Below reported timing resolution after optimization |
| Physical reads | 0 | 0 | Warm cache |
| Grouped result rows | 3,828 | 3,828 | Unchanged |
| Initial actual execution plan | Clustered Index Scan | Nonclustered Index Seek | Targeted access |

The ratio of baseline to optimized logical reads is 384.13:1. Both directions of the `EXCEPT` validation returned zero differences, confirming equality of all grouped customer IDs, transaction counts and sales totals on this dataset.

## Optimization

The original query applied `YEAR()` and `MONTH()` to `TrnDate`, with no suitable nonclustered index. The rewritten query uses a half-open date interval:

```sql
SELECT CustomerID, COUNT_BIG(*) AS TransactionCount, SUM(NetAmount) AS TotalSales
FROM dbo.SalesTransactions
WHERE Company = 1000
  AND IsCancelled = 0
  AND TrnDate >= '20250601'
  AND TrnDate < '20250701'
GROUP BY CustomerID;
```

A covering index puts equality predicates before the date range and includes the grouping and aggregate columns:

```sql
CREATE NONCLUSTERED INDEX IX_SalesTransactions_Company_Cancelled_Date
ON dbo.SalesTransactions (Company, IsCancelled, TrnDate)
INCLUDE (CustomerID, NetAmount);
```

The initial actual plans showed a parallel clustered index scan before optimization and a nonclustered index seek with a hash aggregate afterward; no key lookup was visible in the optimized plan.

## Reproduce

1. Run `01_setup.sql` on a **test instance** with database creation permissions. Verify the one-million-row count.
2. In `02_benchmark.sql`, run sections A and B to establish the original unhinted baseline, then D and F to create the covering index and execute the optimized query. Enable actual execution plans (Ctrl+M). Sections C and E are optional isolation experiments; their results were not recorded for this case study.
3. Run `03_validate.sql` to compare both versions. `validation.txt` records the equivalent bidirectional EXCEPT check executed during the original benchmark.
4. Run `04_repeat_benchmark.sql` to reproduce the recorded repeat protocol: one warm-up and three measured executions for each version, using SET STATISTICS IO/TIME. The baseline explicitly uses INDEX(1) to preserve clustered-index access after the covering index exists; the optimized query has no index hint. `measurements.csv` contains the eight reported runs.

## Limitations and trade-offs

- Initial unhinted observations were 8,835 vs 23 logical reads, 108 vs 15 ms CPU and 142 vs 104 ms elapsed. Final metrics use the repeated benchmark, not a combination of initial and repeated samples.
- The 0 ms optimized CPU reading is the reported measurement, not evidence of zero CPU consumption. Elapsed time depends on server load, client and plan conditions.
- This comparison measures the combined effect of rewriting and indexing; it does not quantify either change independently. It covers one synthetic workload, not production throughput or all queries.
- Additional indexes consume storage and add write-maintenance overhead. Validate the workload and write cost before adopting a similar index in production.
- The SVG is a summary of recorded observations, not an actual execution plan capture. SQL Server version, hardware and compatibility level were not recorded in the supplied results.

## Files

- `01_setup.sql` — synthetic test database and data
- `02_benchmark.sql` — benchmark and optional isolation experiments
- `03_validate.sql` — result-set validation
- `04_repeat_benchmark.sql` — repeated comparison with the exact reported protocol
- `measurements.csv` — raw repeated observations
- `validation.txt` — reported validation results
- `assets/benchmark-summary.svg` — benchmark summary graphic
