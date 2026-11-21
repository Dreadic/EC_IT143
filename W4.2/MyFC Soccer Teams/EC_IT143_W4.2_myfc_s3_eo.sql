/*
NAME:    EC_IT143_W4.2_myfc_s3_eo.sql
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

SELECT
    team.t_id AS team_id,
    team.t_code AS team_code,
    COUNT_BIG(player.pl_id) AS player_count
FROM [MyFC].[dbo].[tblTeamDim] AS team
LEFT JOIN [MyFC].[dbo].[tblPlayerDim] AS player
    ON player.t_id = team.t_id
GROUP BY team.t_id, team.t_code
ORDER BY team_id;
