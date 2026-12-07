/*
NAME: EC_IT143_6.2_fwf_s7_eo.sql
PURPOSE: Return first name mismatches only
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

WITH comparison AS (
    SELECT c.CustomerID, c.ContactName,
           LEFT(clean.name, CHARINDEX(N' ', CONVERT(nvarchar(max), clean.name) + N' ') - 1) AS ad_hoc_first_name,
           dbo.ufn_ContactFirstName(c.ContactName) AS udf_first_name
    FROM dbo.t_w3_schools_customers AS c
    CROSS APPLY (VALUES (NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(4000), c.ContactName))), N''))) AS clean(name)
)
SELECT CustomerID, ContactName, ad_hoc_first_name, udf_first_name
FROM comparison AS c
WHERE EXISTS (
    SELECT c.ad_hoc_first_name
    EXCEPT
    SELECT c.udf_first_name
)
ORDER BY CustomerID;
-- Expected result: 0 rows. EXCEPT treats two NULL values as equal.
