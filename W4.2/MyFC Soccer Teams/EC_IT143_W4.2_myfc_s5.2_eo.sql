/*
NAME:    EC_IT143_W4.2_myfc_s5.2_eo.sql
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
    DROP TABLE IF EXISTS dbo.tbl_W42_MyFCPlayersPerTeam;

    CREATE TABLE dbo.tbl_W42_MyFCPlayersPerTeam (
        team_id int NOT NULL,
        team_code nvarchar(100) NULL,
        player_count bigint NOT NULL,
        CONSTRAINT PK_W42_MyFCPlayersPerTeam PRIMARY KEY (team_id)
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;

EXEC sys.sp_help N'dbo.tbl_W42_MyFCPlayersPerTeam';
