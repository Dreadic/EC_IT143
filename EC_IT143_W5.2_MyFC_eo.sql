/*****************************************************************************************************************
NAME:    EC_IT143_W5.2_MyFC_eo.sql
PURPOSE: Answer four questions about the MyFC soccer dataset.

MODIFICATION LOG:
Ver      Date        Author        Description
-----   ----------   -----------   -------------------------------------------------------------------------------
1.0     11/27/2026   Eduard Ovcharenko   Added four questions and answers for IT 143 W5.2.


RUNTIME: 
Pending execution in SSMS.

NOTES: 
Run in SSMS on the SQL Server instance with the MyFC database restored.
Each query returns the answer to its question.
 
******************************************************************************************************************/


USE [MyFC];
GO

-- Q1. Original author: Eduard Ovcharenko (Week 4, question 1).
-- How many players does each team have in each recorded position?
-- A1. Count roster entries for each recorded team and position combination.
SELECT
    t.t_code AS team_code,
    pos.p_name AS position_name,
    COUNT(*) AS player_count
FROM dbo.tblPlayerDim AS p
INNER JOIN dbo.tblTeamDim AS t ON t.t_id = p.t_id
INNER JOIN dbo.tblPositionDim AS pos ON pos.p_id = p.p_id
GROUP BY t.t_code, pos.p_name
ORDER BY t.t_code, pos.p_name;

-- Q2. Original author: Ernest Charles (4.3.1 Collaboration Corner, Nov. 23).
-- Which soccer team has the highest total monthly player salary, and how does its
-- average player salary compare with the other teams?
-- A2. Compare month-to-date salaries on the latest snapshot date. Show each
-- team's total and average, with the highest total ranked first.
WITH salary_snapshots AS (
    SELECT
        TRY_CONVERT(date, f.as_of_date) AS snapshot_date,
        f.pl_id,
        CAST(f.mtd_salary AS decimal(19, 4)) AS salary_amount
    FROM dbo.tblPlayerFact AS f
), team_payroll AS (
    SELECT
        t.t_id,
        t.t_code AS team_code,
        s.snapshot_date,
        COUNT(DISTINCT s.pl_id) AS player_count_with_salary_records,
        SUM(s.salary_amount) AS total_mtd_salary,
        AVG(s.salary_amount) AS average_player_mtd_salary
    FROM salary_snapshots AS s
    INNER JOIN dbo.tblPlayerDim AS p ON p.pl_id = s.pl_id
    INNER JOIN dbo.tblTeamDim AS t ON t.t_id = p.t_id
    WHERE s.snapshot_date = (SELECT MAX(snapshot_date) FROM salary_snapshots)
      AND s.salary_amount IS NOT NULL
    GROUP BY t.t_id, t.t_code, s.snapshot_date
)
SELECT
    team_code,
    snapshot_date,
    player_count_with_salary_records,
    total_mtd_salary,
    average_player_mtd_salary,
    DENSE_RANK() OVER (ORDER BY total_mtd_salary DESC) AS payroll_rank
FROM team_payroll
ORDER BY payroll_rank, team_code, t_id;

-- Q3. Original author: Eduard Ovcharenko (Week 4, question 3).
-- Which teams have assigned the same jersey number to more than one player?
-- A3. Count assigned jersey numbers per team and show counts greater than one.
SELECT
    t.t_code AS team_code,
    p.pl_num AS jersey_number,
    COUNT(*) AS player_count
FROM dbo.tblPlayerDim AS p
INNER JOIN dbo.tblTeamDim AS t ON t.t_id = p.t_id
WHERE p.pl_num IS NOT NULL
GROUP BY t.t_code, p.pl_num
HAVING COUNT(*) > 1
ORDER BY t.t_code, p.pl_num;

-- Q4. Original author: Chengetai Matika (4.3.1 Collaboration Corner).
-- Which team has the highest number of players, and how many players are on that team?
-- A4. Count players on each team and return all teams tied for the highest count.
WITH team_counts AS (
    SELECT
        t.t_id,
        t.t_code AS team_code,
        COUNT(p.pl_id) AS player_count
    FROM dbo.tblTeamDim AS t
    LEFT JOIN dbo.tblPlayerDim AS p ON p.t_id = t.t_id
    GROUP BY t.t_id, t.t_code
)
SELECT team_code, player_count
FROM team_counts
WHERE player_count = (SELECT MAX(player_count) FROM team_counts)
ORDER BY team_code;
