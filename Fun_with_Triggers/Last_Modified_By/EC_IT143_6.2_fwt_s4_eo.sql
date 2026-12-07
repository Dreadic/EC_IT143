/*
NAME: EC_IT143_6.2_fwt_s4_eo.sql
PURPOSE: Create the LastModifiedBy AFTER UPDATE trigger
AUTHOR: Eduard Ovcharenko
*/

USE [EC_IT143_DA];
GO

IF COL_LENGTH(N'dbo.t_w3_schools_customers', N'LastModifiedBy') IS NULL
    ALTER TABLE dbo.t_w3_schools_customers ADD LastModifiedBy sysname NULL;
GO

CREATE OR ALTER TRIGGER dbo.tr_w3_customers_LastModifiedBy_eo
ON dbo.t_w3_schools_customers
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Audit writes can fire either of the two audit triggers again.
    IF TRIGGER_NESTLEVEL(OBJECT_ID(N'dbo.tr_w3_customers_LastModifiedBy_eo'), 'AFTER', 'DML') > 1
       OR TRIGGER_NESTLEVEL(OBJECT_ID(N'dbo.tr_w3_customers_LastModifiedDate_eo'), 'AFTER', 'DML') > 0
        RETURN;

    DECLARE @AuditValue sysname = SUSER_NAME();

    -- inserted can contain more than one row. Match the new CustomerID.
    UPDATE c
    SET LastModifiedBy = @AuditValue
    FROM dbo.t_w3_schools_customers AS c
    INNER JOIN inserted AS i ON i.CustomerID = c.CustomerID;
END;
GO
