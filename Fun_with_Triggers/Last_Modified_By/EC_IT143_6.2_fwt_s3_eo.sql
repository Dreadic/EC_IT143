/*
NAME: EC_IT143_6.2_fwt_s3_eo.sql
PURPOSE: Research and preview the audit value
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

-- AFTER UPDATE and the inserted table: https://learn.microsoft.com/en-us/sql/t-sql/statements/create-trigger-transact-sql
-- Audit value: https://learn.microsoft.com/en-us/sql/t-sql/functions/suser-name-transact-sql
SELECT TOP (2) CustomerID, SUSER_NAME() AS proposed_LastModifiedBy
FROM dbo.t_w3_schools_customers
ORDER BY CustomerID;
