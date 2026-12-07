/*
NAME: EC_IT143_6.2_fwf_s5_eo.sql
PURPOSE: Create the scalar last name function
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

CREATE OR ALTER FUNCTION dbo.ufn_ContactLastName(@ContactName nvarchar(4000))
RETURNS nvarchar(4000)
AS
BEGIN
    -- Ignore surrounding spaces and treat an empty input as missing.
    DECLARE @Name nvarchar(4000) = NULLIF(LTRIM(RTRIM(@ContactName)), N'');
    DECLARE @LastWordLength int = CHARINDEX(N' ', REVERSE(@Name)) - 1;

    -- A single word gives no separate last name. Compound surnames need their own rule.
    IF @LastWordLength IS NULL OR @LastWordLength < 0 RETURN NULL;
    RETURN RIGHT(@Name, @LastWordLength);
END;
GO
