/*
NAME: EC_IT143_6.2_fwf_s5_eo.sql
PURPOSE: Create the scalar first name function
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

CREATE OR ALTER FUNCTION dbo.ufn_ContactFirstName(@ContactName nvarchar(4000))
RETURNS nvarchar(4000)
AS
BEGIN
    -- Ignore surrounding spaces and treat an empty input as missing.
    DECLARE @Name nvarchar(4000) = NULLIF(LTRIM(RTRIM(@ContactName)), N'');
    DECLARE @FirstSpace int = CHARINDEX(N' ', @Name);

    -- A single word is the first name.
    IF @FirstSpace = 0 RETURN @Name;
    RETURN LEFT(@Name, @FirstSpace - 1);
END;
GO
