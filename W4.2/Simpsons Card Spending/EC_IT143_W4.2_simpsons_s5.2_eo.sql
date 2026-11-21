/*
NAME:    EC_IT143_W4.2_simpsons_s5.2_eo.sql
AUTHOR:  Eduard Ovcharenko
DATE:    2026-11-21
PURPOSE: Refine the assignment table with explicit types and a primary key.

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

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Rebuild this assignment table. Step 6 reloads its data.
    DROP TABLE IF EXISTS dbo.tbl_W42_SimpsonsTransactionsByCategory;

    CREATE TABLE dbo.tbl_W42_SimpsonsTransactionsByCategory (
        category nvarchar(400) NOT NULL,
        transaction_count bigint NOT NULL,
        CONSTRAINT PK_W42_SimpsonsTransactionsByCategory PRIMARY KEY (category)
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;

EXEC sys.sp_help N'dbo.tbl_W42_SimpsonsTransactionsByCategory';
