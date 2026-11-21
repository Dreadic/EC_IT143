/*
NAME:    EC_IT143_W4.2_simpsons_s8_eo.sql
AUTHOR:  Eduard Ovcharenko
DATE:    2026-11-21
PURPOSE: Execute the stored procedure and verify the loaded answer.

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

EXEC dbo.usp_W42_LoadSimpsonsTransactionsByCategory;

SELECT category, transaction_count
FROM dbo.tbl_W42_SimpsonsTransactionsByCategory
ORDER BY category;
