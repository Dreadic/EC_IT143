/*
NAME: EC_IT143_6.2_fwf_s6_eo.sql
PURPOSE: Compare the first name function to the ad hoc query
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

SELECT TOP (10)
    c.CustomerID, c.ContactName,
    LEFT(clean.name, CHARINDEX(N' ', CONVERT(nvarchar(max), clean.name) + N' ') - 1) AS ad_hoc_first_name,
    dbo.ufn_ContactFirstName(c.ContactName) AS udf_first_name
FROM dbo.t_w3_schools_customers AS c
CROSS APPLY (VALUES (NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), c.ContactName))), N''))) AS clean(name)
ORDER BY c.CustomerID;
