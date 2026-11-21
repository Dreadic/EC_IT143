/*
NAME:    EC_IT143_W4.2_simpsons_s7_eo.sql
AUTHOR:  Eduard Ovcharenko
DATE:    2026-11-21
PURPOSE: Save the refresh as a stored procedure.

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

CREATE OR ALTER PROCEDURE dbo.usp_W42_LoadSimpsonsTransactionsByCategory
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Reload the assignment table from the view as a single unit.
        TRUNCATE TABLE dbo.tbl_W42_SimpsonsTransactionsByCategory;

        INSERT INTO dbo.tbl_W42_SimpsonsTransactionsByCategory (category, transaction_count)
        SELECT category, transaction_count
        FROM dbo.vw_W42_SimpsonsTransactionsByCategory;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
