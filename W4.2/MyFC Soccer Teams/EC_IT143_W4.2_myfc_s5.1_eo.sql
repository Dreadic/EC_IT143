/*
NAME:    EC_IT143_W4.2_myfc_s5.1_eo.sql
AUTHOR:  Eduard Ovcharenko
DATE:    2026-11-21
PURPOSE: Create the first version of the destination table from the view.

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

IF OBJECT_ID(N'dbo.tbl_W42_MyFCPlayersPerTeam', N'U') IS NULL
BEGIN
    -- Copy the view columns to the new table. Step 6 will load the rows.
    SELECT TOP (0) team_id, team_code, player_count
    INTO dbo.tbl_W42_MyFCPlayersPerTeam
    FROM dbo.vw_W42_MyFCPlayersPerTeam;
END;

SELECT team_id, team_code, player_count
FROM dbo.tbl_W42_MyFCPlayersPerTeam
ORDER BY team_id;
