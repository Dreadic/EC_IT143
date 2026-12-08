/*
IT 143 Assignment 6.3
AdventureWorks Missing Index and Execution Plan Comparison
Author: Eduard Ovcharenko

In SSMS, select AdventureWorks2022 in the database dropdown.
Run one section at a time by highlighting the section and pressing F5.
Sections 2 and 4 return actual plans. Open each blue XML link in Results.

If the two lab indexes already exist when you want to record a new baseline,
run the optional reset at the end first. Save both before plans before creating
the indexes.

References
https://learn.microsoft.com/en-us/sql/relational-databases/performance/display-an-actual-execution-plan
https://learn.microsoft.com/en-us/sql/relational-databases/indexes/tune-nonclustered-missing-index-suggestions
https://learn.microsoft.com/en-us/sql/t-sql/statements/set-statistics-io-transact-sql
https://learn.microsoft.com/en-us/sql/tools/sql-server-profiler/create-a-trace-sql-server-profiler
*/

-- SECTION 1. Confirm the database and see existing indexes that lead with either filter column.
SELECT DB_NAME() AS current_database,
       OBJECT_ID(N'Person.Address', N'U') AS address_table_id,
       OBJECT_ID(N'Sales.SalesOrderHeader', N'U') AS sales_order_table_id;

SELECT
    OBJECT_SCHEMA_NAME(i.object_id) AS schema_name,
    OBJECT_NAME(i.object_id) AS table_name,
    i.name AS index_name,
    c.name AS first_key_column,
    i.has_filter,
    i.filter_definition
FROM sys.indexes AS i
JOIN sys.index_columns AS ic
    ON ic.object_id = i.object_id AND ic.index_id = i.index_id
JOIN sys.columns AS c
    ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE ic.key_ordinal = 1
  AND i.is_disabled = 0
  AND i.is_hypothetical = 0
  AND (
      (i.object_id = OBJECT_ID(N'Person.Address') AND c.name = N'City')
      OR
      (i.object_id = OBJECT_ID(N'Sales.SalesOrderHeader') AND c.name = N'PurchaseOrderNumber')
  );
GO

-- SECTION 2. Baseline, before creating the indexes.
-- In each plan, click the SELECT operator and open Properties (F4).
-- Record Estimated Subtree Cost and the table access operator.
-- Right-click the green recommendation and select Missing Index Details.
-- On the Messages tab, record logical reads and execution CPU/elapsed time.
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SET STATISTICS XML ON;

PRINT N'Before - Person.Address';

SELECT
    a.AddressID,
    a.AddressLine1,
    a.City,
    a.ModifiedDate
FROM Person.Address AS a
WHERE a.City = N'Bothell';

PRINT N'Before - Sales.SalesOrderHeader';

SELECT
    h.SalesOrderID,
    h.OrderDate,
    h.PurchaseOrderNumber,
    h.SubTotal
FROM Sales.SalesOrderHeader AS h
WHERE h.PurchaseOrderNumber = N'PO522145787';

SET STATISTICS XML OFF;
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO

-- SECTION 3. Apply the recommended indexes after capturing both baseline plans.
-- These are the single-column indexes recommended in the baseline plans.

IF OBJECT_ID(N'Person.Address', N'U') IS NULL
   OR OBJECT_ID(N'Sales.SalesOrderHeader', N'U') IS NULL
    THROW 50001, 'Select the full AdventureWorks course database before creating indexes.', 1;

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'Person.Address', N'U')
      AND name = N'IX_W63_Address_City_eo'
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_W63_Address_City_eo
        ON Person.Address (City);
END;

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'Sales.SalesOrderHeader', N'U')
      AND name = N'IX_W63_SalesOrderHeader_PurchaseOrderNumber_eo'
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_W63_SalesOrderHeader_PurchaseOrderNumber_eo
        ON Sales.SalesOrderHeader (PurchaseOrderNumber);
END;
GO

-- SECTION 4. Run the same two queries after index creation.
-- Compare returned rows, access operators, logical reads, execution time and cost.
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SET STATISTICS XML ON;

PRINT N'After - Person.Address';

SELECT
    a.AddressID,
    a.AddressLine1,
    a.City,
    a.ModifiedDate
FROM Person.Address AS a
WHERE a.City = N'Bothell';

PRINT N'After - Sales.SalesOrderHeader';

SELECT
    h.SalesOrderID,
    h.OrderDate,
    h.PurchaseOrderNumber,
    h.SubTotal
FROM Sales.SalesOrderHeader AS h
WHERE h.PurchaseOrderNumber = N'PO522145787';

SET STATISTICS XML OFF;
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO

/*
Observed estimated subtree costs in AdventureWorks2022

Query                  Before      After       Cost reduction
Person.Address         0.217106    0.0305711   85.9%
Sales.SalesOrderHeader 0.542338    0.0065704   98.8%

Actual plans used scans before and seeks with key lookups after.
Execution time and logical reads are reported in the Messages tab.

Optional rehearsal reset. Run these two lines separately on the same course
database to remove the indexes created for this assignment before recording
a new baseline. A pre-existing index with a different name is unaffected.

DROP INDEX IF EXISTS IX_W63_Address_City_eo ON Person.Address;
DROP INDEX IF EXISTS IX_W63_SalesOrderHeader_PurchaseOrderNumber_eo ON Sales.SalesOrderHeader;
*/
