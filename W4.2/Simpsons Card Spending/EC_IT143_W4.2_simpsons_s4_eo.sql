/*
NAME:    EC_IT143_W4.2_simpsons_s4_eo.sql
AUTHOR:  Eduard Ovcharenko
DATE:    2026-11-21
PURPOSE: Save the answer query as a reusable view.

MODIFICATION LOG:
1.0  2026-11-21  Eduard Ovcharenko  Initial assignment script.

RUNTIME:
Measure in SSMS on the target instance.

NOTES:
Run the steps in order on the same SQL Server instance.
Assignment objects are stored in EC_IT143_DA.
*/
USE [EC_IT143_DA];
GO

CREATE OR ALTER VIEW dbo.vw_W42_SimpsonsTransactionsByCategory
AS
-- Source query for the matching assignment table.
WITH categorized_transactions AS (
    SELECT COALESCE(
        NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(400), [Category]))), N''),
        N'Uncategorized'
    ) AS category
    FROM [Simpsons].[dbo].[Planet_Express]
)
SELECT category, COUNT_BIG(*) AS transaction_count
FROM categorized_transactions
GROUP BY category;
GO

SELECT category, transaction_count
FROM dbo.vw_W42_SimpsonsTransactionsByCategory
ORDER BY category;
