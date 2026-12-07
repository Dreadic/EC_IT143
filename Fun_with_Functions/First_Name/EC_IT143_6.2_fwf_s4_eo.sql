/*
NAME: EC_IT143_6.2_fwf_s4_eo.sql
PURPOSE: Research and test the first name calculation
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

-- CHARINDEX returns the position of the first matching space, or 0 if absent.
-- https://learn.microsoft.com/en-us/sql/t-sql/functions/charindex-transact-sql
-- Appending a space makes the one-word case work with the same expression.
SELECT c.ContactName, c.expected_name, LEFT(clean.name, CHARINDEX(N' ', CONVERT(nvarchar(max), clean.name) + N' ') - 1) AS ad_hoc_first_name
FROM (VALUES
    (N'  Maria Anders  ', N'Maria'),
    (N'José  Pedro Freyre', N'José'),
    (N'Zbyszek', N'Zbyszek'),
    (N'   ', NULL),
    (NULL, NULL)
) AS c(ContactName, expected_name)
CROSS APPLY (VALUES (NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), c.ContactName))), N''))) AS clean(name);
