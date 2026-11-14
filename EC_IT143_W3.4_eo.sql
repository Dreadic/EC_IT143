/*****************************************************************************************************************
NAME:    EC_IT143_W3.4_eo.sql
PURPOSE: Answer eight classmate questions using the AdventureWorks2022 OLTP sample database.

MODIFICATION LOG:
Ver     Date         Author               Description
-----   ----------   ------------------   ------------------------------------------------------------------------
1.0     11/14/2026   Eduard Ovcharenko    Built the W3.4 AdventureWorks questions and answers script.

RUNTIME:
Measured: 0m 0.398s (398 milliseconds) in the student's SSMS on 11/14/2026.
Runtime will vary by computer and database cache state.

NOTES:
1. Uses AdventureWorks2022 (OLTP). All eight questions are from classmates; none are my own.
2. Contains two marginal, two moderate, two increased-complexity, and two metadata questions.
3. Original authors, original question numbers, interpretations, and answer explanations are below.
4. Read-only: no tables or stored data are created, updated, or deleted.
5. The full script executed successfully in the student's SSMS on 11/14/2026; no execution errors reported.

ADDITIONAL LEARNING RESOURCES:
1. Microsoft Learn - Joins (SQL Server):
   https://learn.microsoft.com/en-us/sql/relational-databases/performance/joins?view=sql-server-ver16
2. Microsoft Learn - GROUP BY (Transact-SQL):
   https://learn.microsoft.com/en-us/sql/t-sql/queries/select-group-by-transact-sql?view=sql-server-ver16
3. Microsoft Learn - SUM (Transact-SQL):
   https://learn.microsoft.com/en-us/sql/t-sql/functions/sum-transact-sql?view=sql-server-ver16
******************************************************************************************************************/

USE AdventureWorks2022;
GO

SET NOCOUNT ON;

DECLARE @ScriptStartTime datetime2(7) = SYSDATETIME();

-- Q1: Business User question - Marginal complexity
-- Original author: Edward Mubaiwa; original question Q1.
-- Which ten products have the highest list prices in Production.Product?
-- A1: Return exactly ten products, highest price first. Break price ties using ProductID ascending.

SELECT TOP (10)
    p.ProductID,
    p.Name AS ProductName,
    p.ListPrice
FROM Production.Product AS p
ORDER BY
    p.ListPrice DESC,
    p.ProductID;


-- Q2: Business User question - Marginal complexity
-- Original author: Boswell simalambo; original question Q2.
-- What is the average standard cost of all products?
-- A2: Average every product's StandardCost, including zero costs. Display two decimal places.

SELECT
    CAST(AVG(p.StandardCost) AS decimal(18, 2)) AS AverageStandardCost
FROM Production.Product AS p;


-- Q3: Business User question - Moderate complexity
-- Original author: Edward Mubaiwa; original question Q3.
-- I am reviewing our Mountain Bikes inventory. Using Production.Product and Production.ProductSubcategory,
-- which products belong to the Mountain Bikes subcategory, and what is each product's list price?
-- A3: List all products assigned to Mountain Bikes. This is a product listing, not an on-hand inventory report.

SELECT
    p.ProductID,
    p.Name AS ProductName,
    p.ListPrice
FROM Production.Product AS p
INNER JOIN Production.ProductSubcategory AS ps
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
WHERE ps.Name = N'Mountain Bikes'
ORDER BY
    p.Name,
    p.ProductID;


-- Q4: Business User question - Moderate complexity
-- Original author: Boswell simalambo; original question Q3.
-- Which customers placed sales orders during 2013? Show each customer's ID and the date of each order.
-- A4: Return one row per order placed in calendar year 2013, including all recorded order statuses.
-- Include SalesOrderID to distinguish separate orders placed by the same customer on the same date.

SELECT
    c.CustomerID,
    soh.SalesOrderID,
    CAST(soh.OrderDate AS date) AS OrderDate
FROM Sales.Customer AS c
INNER JOIN Sales.SalesOrderHeader AS soh
    ON c.CustomerID = soh.CustomerID
WHERE soh.OrderDate >= '20130101'
  AND soh.OrderDate < '20140101'
ORDER BY
    c.CustomerID,
    soh.OrderDate,
    soh.SalesOrderID;


-- Q5: Business User question - Increased complexity
-- Original author: Spencer Abinadi Ortiz Hernández; original question Q5.
-- Our sales manager is preparing year-end bonuses. She wants to reward the people who sell the most.
-- Can you give me a list of our salespeople with their first and last names, their sales year-to-date,
-- and their current bonus, sorted from highest to lowest sales?
-- A5: Use SalesYTD and Bonus as stored in Sales.SalesPerson. These are sample database snapshot values,
-- not sales recalculated for today's calendar year. Use BusinessEntityID to break sales ties.

SELECT
    sp.BusinessEntityID AS SalesPersonID,
    pp.FirstName,
    pp.LastName,
    sp.SalesYTD,
    sp.Bonus AS CurrentBonus
FROM Sales.SalesPerson AS sp
INNER JOIN Person.Person AS pp
    ON sp.BusinessEntityID = pp.BusinessEntityID
ORDER BY
    sp.SalesYTD DESC,
    sp.BusinessEntityID;


-- Q6: Business User question - Increased complexity
-- Original author: Boswell simalambo; original question Q5.
-- The sales manager wants to evaluate bicycle sales performance during 2013. Identify all bicycles sold
-- during that year and summarize the total quantity sold and total sales revenue for each product.
-- Include the product name and arrange the results from highest to lowest revenue.
-- A6: Bicycles are products in the Bikes category. Filter by order date in calendar year 2013.
-- Include all recorded order statuses. Revenue is SUM(LineTotal): quantity times actual unit price,
-- after line discounts, excluding tax and freight. Return only products with qualifying order lines.

SELECT
    p.ProductID,
    p.Name AS ProductName,
    SUM(sod.OrderQty) AS TotalQuantitySold,
    CAST(SUM(sod.LineTotal) AS decimal(18, 2)) AS TotalSalesRevenue
FROM Sales.SalesOrderHeader AS soh
INNER JOIN Sales.SalesOrderDetail AS sod
    ON soh.SalesOrderID = sod.SalesOrderID
INNER JOIN Production.Product AS p
    ON sod.ProductID = p.ProductID
INNER JOIN Production.ProductSubcategory AS ps
    ON p.ProductSubcategoryID = ps.ProductSubcategoryID
INNER JOIN Production.ProductCategory AS pc
    ON ps.ProductCategoryID = pc.ProductCategoryID
WHERE pc.Name = N'Bikes'
  AND soh.OrderDate >= '20130101'
  AND soh.OrderDate < '20140101'
GROUP BY
    p.ProductID,
    p.Name
ORDER BY
    SUM(sod.LineTotal) DESC,
    p.ProductID;


-- Q7: Metadata question
-- Original author: Edward Mubaiwa; original question Q8.
-- Using INFORMATION_SCHEMA.COLUMNS, list every column name, data type, and nullability setting
-- for the Production.Product table in AdventureWorks2022.
-- A7: Use one information schema view and return columns in their defined table order.

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = N'Production'
  AND TABLE_NAME = N'Product'
ORDER BY ORDINAL_POSITION;


-- Q8: Metadata question
-- Original author: Boswell simalambo; original question Q8.
-- Which columns in the Sales.SalesOrderHeader table allow NULL values,
-- and what data types are assigned to those columns?
-- A8: Use one information schema view and list only nullable columns, in their defined table order.

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = N'Sales'
  AND TABLE_NAME = N'SalesOrderHeader'
  AND IS_NULLABLE = 'YES'
ORDER BY ORDINAL_POSITION;


PRINT N'Elapsed runtime (milliseconds): '
    + CONVERT(nvarchar(30), DATEDIFF_BIG(millisecond, @ScriptStartTime, SYSDATETIME()));

SET NOCOUNT OFF;
