/*
NAME: EC_IT143_6.2_fwf_s7_eo.sql
PURPOSE: Return last name mismatches only
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

WITH comparison AS (
    SELECT c.CustomerID, c.ContactName,
           CASE WHEN CHARINDEX(N' ', clean.name) > 0
                 THEN RIGHT(clean.name, CHARINDEX(N' ', REVERSE(clean.name)) - 1) END AS ad_hoc_last_name,
           dbo.ufn_ContactLastName(c.ContactName) AS udf_last_name
    FROM dbo.t_w3_schools_customers AS c
    CROSS APPLY (VALUES (NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), c.ContactName))), N''))) AS clean(name)
)
SELECT CustomerID, ContactName, ad_hoc_last_name, udf_last_name
FROM comparison AS c
WHERE EXISTS (
    SELECT c.ad_hoc_last_name
    EXCEPT
    SELECT c.udf_last_name
)
ORDER BY CustomerID;
-- Expected result: 0 rows. EXCEPT treats two NULL values as equal.
