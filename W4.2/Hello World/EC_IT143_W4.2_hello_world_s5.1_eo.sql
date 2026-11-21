/*
NAME:    EC_IT143_W4.2_hello_world_s5.1_eo.sql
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

IF OBJECT_ID(N'dbo.tbl_W42_HelloWorld', N'U') IS NULL
BEGIN
    -- Copy the view columns to the new table. Step 6 will load the rows.
    SELECT TOP (0) greeting
    INTO dbo.tbl_W42_HelloWorld
    FROM dbo.vw_W42_HelloWorld;
END;

SELECT greeting
FROM dbo.tbl_W42_HelloWorld
ORDER BY greeting;
