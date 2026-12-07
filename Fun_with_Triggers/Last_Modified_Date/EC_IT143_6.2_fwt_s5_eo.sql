/*
NAME: EC_IT143_6.2_fwt_s5_eo.sql
PURPOSE: Test LastModifiedDate without leaving demo data behind
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

SET XACT_ABORT ON;

IF @@TRANCOUNT <> 0
    THROW 50002, 'Run this demo in a query window with no open transaction.', 1;

DECLARE @DemoRows TABLE (CustomerID int PRIMARY KEY);
INSERT INTO @DemoRows (CustomerID)
SELECT TOP (2) CustomerID FROM dbo.t_w3_schools_customers ORDER BY CustomerID;

IF (SELECT COUNT(*) FROM @DemoRows) <> 2
    THROW 50003, 'The demo needs at least two customers.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT N'Before' AS stage, c.CustomerID, c.ContactName, c.LastModifiedDate
    FROM dbo.t_w3_schools_customers AS c
    JOIN @DemoRows AS d ON d.CustomerID = c.CustomerID
    ORDER BY c.CustomerID;

    -- Change the contact name and clear the audit column to demonstrate the trigger write.
    DECLARE @ExpectedStart datetime2(7) = SYSUTCDATETIME();
    UPDATE c
    SET ContactName = CASE
            WHEN c.ContactName = 'IT143 Demo' THEN 'IT143 Test'
            ELSE 'IT143 Demo'
        END,
        LastModifiedDate = NULL
    FROM dbo.t_w3_schools_customers AS c
    JOIN @DemoRows AS d ON d.CustomerID = c.CustomerID;
    DECLARE @ExpectedEnd datetime2(7) = SYSUTCDATETIME();
    SELECT N'After UPDATE' AS stage, c.CustomerID, c.ContactName, c.LastModifiedDate
    FROM dbo.t_w3_schools_customers AS c
    JOIN @DemoRows AS d ON d.CustomerID = c.CustomerID
    ORDER BY c.CustomerID;

    IF EXISTS (
        SELECT 1
        FROM dbo.t_w3_schools_customers AS c
        JOIN @DemoRows AS d ON d.CustomerID = c.CustomerID
        WHERE c.LastModifiedDate IS NULL OR c.LastModifiedDate < @ExpectedStart OR c.LastModifiedDate > @ExpectedEnd
    )
        THROW 50004, 'The audit trigger did not write the expected value.', 1;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
