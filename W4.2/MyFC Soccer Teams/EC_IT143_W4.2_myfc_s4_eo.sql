/*
NAME:    EC_IT143_W4.2_myfc_s4_eo.sql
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

CREATE OR ALTER VIEW dbo.vw_W42_MyFCPlayersPerTeam
AS
-- Source query for the matching assignment table.
SELECT
    team.t_id AS team_id,
    team.t_code AS team_code,
    COUNT_BIG(player.pl_id) AS player_count
FROM [MyFC].[dbo].[tblTeamDim] AS team
LEFT JOIN [MyFC].[dbo].[tblPlayerDim] AS player
    ON player.t_id = team.t_id
GROUP BY team.t_id, team.t_code;
GO

SELECT team_id, team_code, player_count
FROM dbo.vw_W42_MyFCPlayersPerTeam
ORDER BY team_id;
