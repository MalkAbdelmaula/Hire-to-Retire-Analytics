/*
================================================================================
SCRIPT: Hire_To_Retire_GoldLayer_v4.sql
PURPOSE: Creates Gold Layer Views forming the Dimensional Model (Star Schema).

FIXES vs v3:
  1. Fixed gold.dim_employee deduplication to partition strictly on Employee_ID,
     ensuring true dimension grain (1 row per employee) when payloads change.
  2. Fixed SafeEmployee CTEs across all fact views to partition strictly on 
     Employee_ID, completely eliminating potential join fan-outs caused by 
     historical department/role transfers.
  3. Aligned gold.dim_job to build pairs from the definitive employee master.
================================================================================
*/

USE Hire_to_retire_DWH;
GO

-- Create the Gold Schema if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'gold')
BEGIN
    EXEC('CREATE SCHEMA gold');
END
GO

-- ============================================================
-- VIEW 1: gold.dim_date
-- ============================================================
CREATE OR ALTER VIEW gold.dim_date AS
WITH L0   AS (SELECT 1 AS c UNION ALL SELECT 1),
     L1   AS (SELECT 1 AS c FROM L0  AS a CROSS JOIN L0  AS b),
     L2   AS (SELECT 1 AS c FROM L1  AS a CROSS JOIN L1  AS b),
     L3   AS (SELECT 1 AS c FROM L2  AS a CROSS JOIN L2  AS b),
     L4   AS (SELECT 1 AS c FROM L3  AS a CROSS JOIN L3  AS b),
     L5   AS (SELECT 1 AS c FROM L4  AS a CROSS JOIN L0  AS b),
     Nums AS (SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS N FROM L5),
     Dates AS (
         SELECT DATEADD(day, N, '2000-01-01') AS CalendarDate
         FROM Nums
         WHERE N <= 18262   -- 2000-01-01 through 2049-12-31 (50 years)
     )
SELECT
    CAST(CONVERT(VARCHAR(8), CalendarDate, 112) AS INT)   AS date_key,
    CAST(YEAR(CalendarDate)                    AS SMALLINT) AS [year],
    CAST(MONTH(CalendarDate)                   AS TINYINT)  AS [month],
    CAST(DATEPART(quarter, CalendarDate)       AS TINYINT)  AS [quarter],
    CAST(DATENAME(month,   CalendarDate)       AS NVARCHAR(20)) AS month_name,
    GETUTCDATE() AS meta_created_at
FROM Dates;
GO

-- ============================================================
-- VIEW 2: gold.dim_employee
-- FIX: Partitioned strictly on Employee_ID to guarantee 1 row per employee.
--      Most recent loaded profile wins.
-- ============================================================
CREATE OR ALTER VIEW gold.dim_employee AS
SELECT
    Employee_ID       AS employee_key,
    Gender            AS gender,
    Ethnicity         AS ethnicity,
    Age_Band          AS age_band,
    Education_Level   AS education_level,
    Base_Salary       AS base_salary,
    Is_Bad_Manager    AS is_bad_manager,
    Is_Biased_Manager AS is_biased_manager,
    Manager_ID        AS manager_id,
    silver_loaded_at  AS meta_created_at
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY Employee_ID
               ORDER BY silver_loaded_at DESC
           ) AS rn
    FROM silver.employee_master
) deduped
WHERE rn = 1;
GO

-- ============================================================
-- VIEW 3: gold.dim_candidate
-- ============================================================
CREATE OR ALTER VIEW gold.dim_candidate AS
WITH RankedCandidates AS (
    SELECT
        Candidate_ID,
        Gender,
        Ethnicity,
        Age_Band,
        Education_Level,
        silver_loaded_at,
        ROW_NUMBER() OVER (
            PARTITION BY Candidate_ID
            ORDER BY silver_loaded_at DESC
        ) AS rn
    FROM silver.recruitment
    WHERE Candidate_ID IS NOT NULL
)
SELECT
    Candidate_ID     AS candidate_key,
    Gender           AS gender,
    Ethnicity        AS ethnicity,
    Age_Band         AS age_band,
    Education_Level  AS education_level,
    silver_loaded_at AS meta_created_at
FROM RankedCandidates
WHERE rn = 1;
GO

-- ============================================================
-- VIEW 4: gold.dim_sourcing
-- ============================================================
CREATE OR ALTER VIEW gold.dim_sourcing AS
WITH DistinctSourcing AS (
    SELECT DISTINCT
        Sourcing_Channel,
        Sourcing_Cost
    FROM silver.recruitment
    WHERE Sourcing_Channel IS NOT NULL
)
SELECT
    ABS(CHECKSUM(Sourcing_Channel)) AS sourcing_key,
    Sourcing_Channel                AS sourcing_channel,
    Sourcing_Cost                   AS sourcing_cost,
    GETUTCDATE()                    AS meta_created_at
FROM DistinctSourcing;
GO

-- ============================================================
-- VIEW 5: gold.dim_exit_reason
-- ============================================================
CREATE OR ALTER VIEW gold.dim_exit_reason AS
WITH DistinctExit AS (
    SELECT DISTINCT Exit_Reason
    FROM silver.lifecycle_retention
    WHERE Exit_Reason IS NOT NULL
)
SELECT
    ABS(CHECKSUM(Exit_Reason)) AS exit_reason_key,
    Exit_Reason                AS exit_reason,
    GETUTCDATE()               AS meta_created_at
FROM DistinctExit;
GO

-- ============================================================
-- VIEW 6: gold.dim_job
-- ============================================================
CREATE OR ALTER VIEW gold.dim_job AS
WITH DistinctJob AS (
    SELECT DISTINCT Department, Role
    FROM silver.employee_master
    WHERE Department IS NOT NULL
       OR Role       IS NOT NULL
)
SELECT
    ABS(CHECKSUM(Department, Role)) AS job_key,
    Department                      AS department,
    Role                            AS [role],
    GETUTCDATE()                    AS meta_created_at
FROM DistinctJob;
GO

-- ============================================================
-- VIEW 7: gold.fact_recruitment
-- FIX: SafeEmployee partitions strictly on Employee_ID to prevent 
--      fan-out if an employee changed roles later in their lifecycle.
-- ============================================================
CREATE OR ALTER VIEW gold.fact_recruitment AS
WITH SafeEmployee AS (
    SELECT Employee_ID, Department, Role
    FROM (
        SELECT Employee_ID, Department, Role,
               ROW_NUMBER() OVER (
                   PARTITION BY Employee_ID
                   ORDER BY silver_loaded_at DESC
               ) AS rn
        FROM silver.employee_master
    ) x
    WHERE rn = 1
)
SELECT
    CAST(ROW_NUMBER() OVER (ORDER BY r.Req_ID, r.Candidate_ID) AS BIGINT) AS recruitment_key,
    r.Req_ID                                                    AS requisition_id,
    r.Candidate_ID                                              AS candidate_key,
    r.Employee_ID                                               AS employee_key,
    CAST(CONVERT(VARCHAR(8), r.Vacancy_Start_Date, 112) AS INT) AS vacancy_start_date_key,
    CAST(CONVERT(VARCHAR(8), r.Hire_Date,           112) AS INT) AS hire_date_key,
    ABS(CHECKSUM(r.Sourcing_Channel))                           AS sourcing_key,
    ABS(CHECKSUM(em.Department, em.Role))                       AS job_key,
    r.Days_to_Fill              AS days_to_fill,
    r.Cost_of_Vacancy           AS cost_of_vacancy,
    r.Total_Acquisition_Cost   AS total_acquisition_cost,
    r.LQI                       AS lqi,
    r.True_LQI                  AS true_lqi,
    r.Bias_Flag                 AS bias_flag,
    r.Skill_Score               AS skill_score,
    r.Culture_Score             AS culture_score,
    r.Potential_Score           AS potential_score,
    r.Pipeline_Status           AS pipeline_status,
    r.silver_loaded_at          AS meta_created_at
FROM silver.recruitment r
LEFT JOIN SafeEmployee em ON r.Employee_ID = em.Employee_ID;
GO

-- ============================================================
-- VIEW 8: gold.employee_performance
-- FIX: SafeEmployee partitions strictly on Employee_ID.
-- ============================================================
CREATE OR ALTER VIEW gold.employee_performance AS
WITH SafeEmployee AS (
    SELECT Employee_ID, Department, Role
    FROM (
        SELECT Employee_ID, Department, Role,
               ROW_NUMBER() OVER (
                   PARTITION BY Employee_ID
                   ORDER BY silver_loaded_at DESC
               ) AS rn
        FROM silver.employee_master
    ) x
    WHERE rn = 1
),
PulseAvg AS (
    SELECT
        Employee_ID,
        YEAR(Pulse_Date)            AS PulseYear,
        DATEPART(quarter, Pulse_Date) AS PulseQuarter,
        AVG(Monthly_Pulse_Score)    AS Avg_Pulse_Score,
        MAX(Culture_Band)           AS Culture_Band
    FROM silver.monthly_pulse_timeseries
    GROUP BY Employee_ID,
             YEAR(Pulse_Date),
             DATEPART(quarter, Pulse_Date)
)
SELECT
    CAST(ROW_NUMBER() OVER (ORDER BY p.Employee_ID, p.Quarter_Date) AS BIGINT) AS performance_key,
    p.Employee_ID                                                 AS employee_key,
    CAST(CONVERT(VARCHAR(8), p.Quarter_Date, 112) AS INT)         AS date_key,
    ABS(CHECKSUM(em.Department, em.Role))                         AS job_key,
    p.Tenure_Quarters           AS tenure_quarters,
    p.KPI_Achievement           AS kpi_achievement,
    p.Quality_of_Work           AS quality_of_work,
    p.Skill_Acquisition_Score   AS skill_acquisition_score,
    CAST(NULL AS BIGINT)        AS pulse_key,
    pavg.Avg_Pulse_Score        AS monthly_pulse_score,
    pavg.Culture_Band           AS culture_band,
    p.silver_loaded_at          AS meta_created_at
FROM silver.performance_timeseries p
LEFT JOIN SafeEmployee em
       ON p.Employee_ID = em.Employee_ID
LEFT JOIN PulseAvg pavg
       ON p.Employee_ID          = pavg.Employee_ID
      AND YEAR(p.Quarter_Date)   = pavg.PulseYear
      AND DATEPART(quarter, p.Quarter_Date) = pavg.PulseQuarter;
GO

-- ============================================================
-- VIEW 9: gold.fact_retention
-- FIX: SafeEmployee partitions strictly on Employee_ID.
-- ============================================================
CREATE OR ALTER VIEW gold.fact_retention AS
WITH SafeEmployee AS (
    SELECT Employee_ID, Department, Role
    FROM (
        SELECT Employee_ID, Department, Role,
               ROW_NUMBER() OVER (
                   PARTITION BY Employee_ID
                   ORDER BY silver_loaded_at DESC
               ) AS rn
        FROM silver.employee_master
    ) x
    WHERE rn = 1
)
SELECT
    CAST(ROW_NUMBER() OVER (ORDER BY lr.Employee_ID) AS BIGINT) AS retention_key,
    lr.Employee_ID                                               AS employee_key,
    CAST(CONVERT(VARCHAR(8), lr.Hire_Date,        112) AS INT)  AS hire_date_key,
    CAST(CONVERT(VARCHAR(8), lr.Termination_Date, 112) AS INT)  AS termination_date_key,
    ABS(CHECKSUM(lr.Exit_Reason))                               AS exit_reason_key,
    ABS(CHECKSUM(em.Department, em.Role))                       AS job_key,
    lr.Employment_Status        AS employment_status,
    lr.Total_Tenure_Months      AS total_tenure_months,
    lr.Final_Salary             AS final_salary,
    lr.Avg_KPI_Career           AS avg_kpi_career,
    lr.Promotion_Count          AS promotion_count,
    lr.Attrition_Risk_Score     AS attrition_risk_score,
    lr.silver_loaded_at         AS meta_created_at
FROM silver.lifecycle_retention lr
LEFT JOIN SafeEmployee em ON lr.Employee_ID = em.Employee_ID;
GO