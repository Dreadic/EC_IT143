/*
NAME:    EC_IT143_W4.2_simpsons_s3_eo.sql
AUTHOR:  Eduard Ovcharenko
DATE:    2026-11-21
PURPOSE: Run the ad hoc query that answers the question.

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

WITH categorized_transactions AS (
    SELECT COALESCE(
        NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(400), [Category]))), N''),
        N'Uncategorized'
    ) AS category
    FROM [Simpsons].[dbo].[Planet_Express]
)
SELECT category, COUNT_BIG(*) AS transaction_count
FROM categorized_transactions
GROUP BY category
ORDER BY category;
