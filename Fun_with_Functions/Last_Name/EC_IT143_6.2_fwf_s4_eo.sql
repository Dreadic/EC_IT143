/*
NAME: EC_IT143_6.2_fwf_s4_eo.sql
PURPOSE: Research and test the last name calculation
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

-- CHARINDEX returns the position of the first matching space, or 0 if absent.
-- https://learn.microsoft.com/en-us/sql/t-sql/functions/charindex-transact-sql
-- REVERSE locates the last space by searching from the end.
-- https://learn.microsoft.com/en-us/sql/t-sql/functions/reverse-transact-sql
SELECT c.ContactName, c.expected_name, CASE WHEN CHARINDEX(N' ', clean.name) > 0
                 THEN RIGHT(clean.name, CHARINDEX(N' ', REVERSE(clean.name)) - 1) END AS ad_hoc_last_name
FROM (VALUES
    (N'  Maria Anders  ', N'Anders'),
    (N'José  Pedro Freyre', N'Freyre'),
    (N'Zbyszek', NULL),
    (N'   ', NULL),
    (NULL, NULL)
) AS c(ContactName, expected_name)
CROSS APPLY (VALUES (NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), c.ContactName))), N''))) AS clean(name);
