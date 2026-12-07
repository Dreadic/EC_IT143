/*
NAME: EC_IT143_6.2_fwt_s2_eo.sql
PURPOSE: Plan the audit update
AUTHOR: Eduard Ovcharenko
*/

SELECT N'Add LastModifiedDate. After an UPDATE, join the changed rows in inserted to the customer table by CustomerID, then set the audit value.' AS plan;
