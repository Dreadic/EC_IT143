/*
NAME: EC_IT143_6.2_fwf_s6_eo.sql
PURPOSE: Compare the last name function to the ad hoc query
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

SELECT TOP (10)
    c.CustomerID, c.ContactName,
    CASE WHEN CHARINDEX(N' ', clean.name) > 0
                 THEN RIGHT(clean.name, CHARINDEX(N' ', REVERSE(clean.name)) - 1) END AS ad_hoc_last_name,
    dbo.ufn_ContactLastName(c.ContactName) AS udf_last_name
FROM dbo.t_w3_schools_customers AS c
CROSS APPLY (VALUES (NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), c.ContactName))), N''))) AS clean(name)
ORDER BY c.CustomerID;
