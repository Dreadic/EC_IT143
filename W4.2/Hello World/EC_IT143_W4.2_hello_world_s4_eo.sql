/*
NAME:    EC_IT143_W4.2_hello_world_s4_eo.sql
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

CREATE OR ALTER VIEW dbo.vw_W42_HelloWorld
AS
-- Source query for the matching assignment table.
SELECT CAST(N'Hello World!' AS nvarchar(50)) AS greeting;
GO

SELECT greeting
FROM dbo.vw_W42_HelloWorld
ORDER BY greeting;
