/*****************************************************************************************************************
NAME:    EC_IT143_W5.2_Simpsons_eo.sql
PURPOSE: Analyze card transaction counts and spending patterns in the Simpsons dataset.

MODIFICATION LOG:
Ver      Date        Author        Description
-----   ----------   -----------   -------------------------------------------------------------------------------
1.0     11/27/2026   Eduard Ovcharenko   Added four questions and answers for IT 143 W5.2.


RUNTIME: 
Pending execution in SSMS.

NOTES: 
Run in SSMS on the SQL Server instance with the Simpsons database restored.
Each query returns the answer to its question.
 
******************************************************************************************************************/


USE [Simpsons];
GO

-- Q1. Original author: Swallu Sylvester Massaquoi (4.3.1 Collaboration Corner, Nov. 19).
-- Which departments account for the highest spending in the Planet_Express card
-- transactions, and which categories drive that spending? Please join Card_Member
-- to Family_Data.Name and show department, category, transaction month, and total
-- Amount so I, as a finance manager, can identify spending patterns.
-- A1. Rank departments by total recorded spending and show their monthly category
-- totals. Use only transactions with a date, an amount, and a unique member match
-- with a known department. Keep blank categories visible as NULL.
WITH unique_members AS (
    SELECT
        LTRIM(RTRIM(m.[Name])) AS member_name,
        MAX(NULLIF(LTRIM(RTRIM(m.Department)), N'')) AS department
    FROM dbo.Family_Data AS m
    WHERE NULLIF(LTRIM(RTRIM(m.[Name])), N'') IS NOT NULL
    GROUP BY LTRIM(RTRIM(m.[Name]))
    HAVING COUNT(*) = 1
), monthly_spending AS (
    SELECT
        m.department,
        NULLIF(LTRIM(RTRIM(tx.Category)), N'') AS spending_category,
        DATEFROMPARTS(YEAR(tx.[Date]), MONTH(tx.[Date]), 1) AS transaction_month,
        SUM(CAST(tx.Amount AS decimal(19, 4))) AS total_amount
    FROM dbo.Planet_Express AS tx
    INNER JOIN unique_members AS m ON m.member_name = LTRIM(RTRIM(tx.Card_Member))
    WHERE m.department IS NOT NULL
      AND tx.[Date] IS NOT NULL
      AND tx.Amount IS NOT NULL
    GROUP BY
        m.department,
        NULLIF(LTRIM(RTRIM(tx.Category)), N''),
        DATEFROMPARTS(YEAR(tx.[Date]), MONTH(tx.[Date]), 1)
), spending_totals AS (
    SELECT
        department,
        spending_category,
        transaction_month,
        total_amount,
        SUM(total_amount) OVER (PARTITION BY department) AS department_total_amount,
        SUM(total_amount) OVER (PARTITION BY department, spending_category) AS category_total_amount
    FROM monthly_spending
), ranked_departments AS (
    SELECT
        department,
        spending_category,
        transaction_month,
        total_amount,
        department_total_amount,
        category_total_amount,
        DENSE_RANK() OVER (ORDER BY department_total_amount DESC) AS department_rank
    FROM spending_totals
)
SELECT
    department_rank,
    department,
    spending_category,
    transaction_month,
    total_amount,
    category_total_amount,
    department_total_amount
FROM ranked_departments
ORDER BY department_rank, department, category_total_amount DESC, spending_category, transaction_month;

-- Q2. Original author: Eduard Ovcharenko (Week 4, question 7).
-- How do monthly transaction counts compare between FBS Viza and Planet Express?
-- A2. Count dated rows in each source. Show a zero where one source has no rows for that month.
WITH fbs_counts AS (
    SELECT YEAR([Date]) AS report_year, MONTH([Date]) AS report_month, COUNT_BIG(*) AS transaction_count
    FROM dbo.FBS_Viza_Costmo
    WHERE [Date] IS NOT NULL
    GROUP BY YEAR([Date]), MONTH([Date])
), planet_counts AS (
    SELECT YEAR([Date]) AS report_year, MONTH([Date]) AS report_month, COUNT_BIG(*) AS transaction_count
    FROM dbo.Planet_Express
    WHERE [Date] IS NOT NULL
    GROUP BY YEAR([Date]), MONTH([Date])
)
SELECT
    COALESCE(fbs.report_year, planet.report_year) AS transaction_year,
    COALESCE(fbs.report_month, planet.report_month) AS transaction_month,
    COALESCE(fbs.transaction_count, 0) AS fbs_viza_count,
    COALESCE(planet.transaction_count, 0) AS planet_express_count
FROM fbs_counts AS fbs
FULL OUTER JOIN planet_counts AS planet
    ON planet.report_year = fbs.report_year
   AND planet.report_month = fbs.report_month
ORDER BY transaction_year, transaction_month;

-- Q3. Original author: Eduard Ovcharenko (Week 4, question 8).
-- Which Planet Express spending categories have the most transactions with no matching family member?
-- A3. Count rows without a member match, including blank card member names, and order by count.
SELECT
    tx.Category AS spending_category,
    COUNT_BIG(*) AS unmatched_transaction_count
FROM dbo.Planet_Express AS tx
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Family_Data AS m
    WHERE NULLIF(LTRIM(RTRIM(m.[Name])), N'') = NULLIF(LTRIM(RTRIM(tx.Card_Member)), N'')
)
GROUP BY tx.Category
ORDER BY unmatched_transaction_count DESC, spending_category;

-- Q4. Original author: Eduard Ovcharenko (Week 4, question 6).
-- For each month, which department has the largest difference between total debits
-- and total credits on the FBS Viza card?
-- A4. Report debits minus credits for each month and department. Show the highest
-- signed difference per month, including ties. Exclude ambiguous member matches.
WITH unique_members AS (
    SELECT
        LTRIM(RTRIM(m.[Name])) AS member_name,
        MAX(NULLIF(LTRIM(RTRIM(m.Department)), N'')) AS department
    FROM dbo.Family_Data AS m
    WHERE NULLIF(LTRIM(RTRIM(m.[Name])), N'') IS NOT NULL
    GROUP BY LTRIM(RTRIM(m.[Name]))
    HAVING COUNT(*) = 1
), monthly_totals AS (
    SELECT
        DATEFROMPARTS(YEAR(tx.[Date]), MONTH(tx.[Date]), 1) AS transaction_month,
        m.department,
        COALESCE(SUM(CAST(tx.Debit AS decimal(19, 4))), 0) AS total_debits,
        COALESCE(SUM(CAST(tx.Credit AS decimal(19, 4))), 0) AS total_credits
    FROM dbo.FBS_Viza_Costmo AS tx
    INNER JOIN unique_members AS m ON m.member_name = LTRIM(RTRIM(tx.Member_Name))
    WHERE tx.[Date] IS NOT NULL
      AND m.department IS NOT NULL
    GROUP BY DATEFROMPARTS(YEAR(tx.[Date]), MONTH(tx.[Date]), 1), m.department
), differences AS (
    SELECT
        transaction_month,
        department,
        total_debits,
        total_credits,
        CAST(total_debits AS decimal(28, 4)) - CAST(total_credits AS decimal(28, 4)) AS debits_minus_credits
    FROM monthly_totals
), ranked_departments AS (
    SELECT
        transaction_month,
        department,
        total_debits,
        total_credits,
        debits_minus_credits,
        DENSE_RANK() OVER (PARTITION BY transaction_month ORDER BY debits_minus_credits DESC) AS difference_rank
    FROM differences
)
SELECT transaction_month, department, total_debits, total_credits, debits_minus_credits
FROM ranked_departments
WHERE difference_rank = 1
ORDER BY transaction_month, department;
