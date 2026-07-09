/*
================================================================================
PIPELINE MONITORING DASHBOARD QUERIES
PURPOSE:
    View complete ETL execution history for:
    - Bronze
    - Silver
    - Gold
    - Data Quality
    - Batch Tracking
================================================================================
*/

USE Hire_to_retire_DWH;
GO

/* =============================================================================
1. VIEW ALL PIPELINE RUNS (LATEST FIRST)
============================================================================= */

SELECT
    job_run_id,
    pipeline_name,
    status,
    started_at,
    ended_at,
    duration_sec,
    message
FROM ops.job_runs
ORDER BY started_at DESC;
GO


/* =============================================================================
2. VIEW ONLY FAILED PIPELINES
============================================================================= */

SELECT
    job_run_id,
    pipeline_name,
    status,
    started_at,
    ended_at,
    duration_sec,
    message
FROM ops.job_runs
WHERE status = 'Failed'
ORDER BY started_at DESC;
GO


/* =============================================================================
3. VIEW TASK DETAILS FOR EVERY PIPELINE
============================================================================= */

SELECT
    jr.pipeline_name,
    tr.task_name,
    tr.status,
    tr.rows_read,
    tr.rows_inserted,
    tr.rows_updated,
    tr.rows_rejected,
    tr.started_at,
    tr.ended_at,
    tr.duration_sec,
    tr.message
FROM ops.task_runs tr
JOIN ops.job_runs jr
    ON tr.job_run_id = jr.job_run_id
ORDER BY tr.started_at DESC;
GO


/* =============================================================================
4. VIEW ALL TASKS FOR THE MOST RECENT PIPELINE RUN
============================================================================= */

DECLARE @latest_job UNIQUEIDENTIFIER;

SELECT TOP 1
    @latest_job = job_run_id
FROM ops.job_runs
ORDER BY started_at DESC;

SELECT
    task_name,
    status,
    rows_read,
    rows_inserted,
    rows_updated,
    rows_rejected,
    started_at,
    ended_at,
    duration_sec,
    message
FROM ops.task_runs
WHERE job_run_id = @latest_job
ORDER BY started_at;
GO


/* =============================================================================
5. VIEW SOURCE FILE AUDIT (BRONZE FILE TRACKING)
============================================================================= */

SELECT
    source_table,
    file_name,
    row_count,
    file_size_bytes,
    file_modified_at,
    loaded_at
FROM ops.source_file_audit
ORDER BY loaded_at DESC;
GO


/* =============================================================================
6. VIEW DATA QUALITY RESULTS
============================================================================= */

SELECT
    table_name,
    test_name,
    status,
    failed_row_count,
    checked_at,
    details
FROM ops.data_quality_results
ORDER BY checked_at DESC;
GO


/* =============================================================================
7. VIEW ONLY FAILED DATA QUALITY CHECKS
============================================================================= */

SELECT
    table_name,
    test_name,
    status,
    failed_row_count,
    details,
    checked_at
FROM ops.data_quality_results
WHERE status IN ('Fail', 'Warn')
ORDER BY checked_at DESC;
GO


/* =============================================================================
8. VIEW ROW COUNTS IN EACH SILVER TABLE
============================================================================= */

SELECT 'silver.recruitment' AS table_name, COUNT(*) AS row_count
FROM silver.recruitment

UNION ALL

SELECT 'silver.employee_master', COUNT(*)
FROM silver.employee_master

UNION ALL

SELECT 'silver.performance_timeseries', COUNT(*)
FROM silver.performance_timeseries

UNION ALL

SELECT 'silver.lifecycle_retention', COUNT(*)
FROM silver.lifecycle_retention

UNION ALL

SELECT 'silver.monthly_pulse_timeseries', COUNT(*)
FROM silver.monthly_pulse_timeseries;
GO


/* =============================================================================
9. VIEW LATEST BATCH IDS IN SILVER TABLES
============================================================================= */

SELECT TOP 10
    silver_batch_id,
    COUNT(*) AS total_rows
FROM silver.recruitment
GROUP BY silver_batch_id
ORDER BY total_rows DESC;
GO


/* =============================================================================
10. TRACE A SPECIFIC BATCH ACROSS TABLES
============================================================================= */

DECLARE @batch_id UNIQUEIDENTIFIER;

-- Replace with your actual batch ID
SET @batch_id = '1CA150A6-8CF3-400A-A09B-7E607E4D6DB7';

SELECT
    'silver.recruitment' AS table_name,
    COUNT(*) AS rows_found
FROM silver.recruitment
WHERE silver_batch_id = @batch_id

UNION ALL

SELECT
    'silver.employee_master',
    COUNT(*)
FROM silver.employee_master
WHERE silver_batch_id = @batch_id

UNION ALL

SELECT
    'silver.performance_timeseries',
    COUNT(*)
FROM silver.performance_timeseries
WHERE silver_batch_id = @batch_id

UNION ALL

SELECT
    'silver.lifecycle_retention',
    COUNT(*)
FROM silver.lifecycle_retention
WHERE silver_batch_id = @batch_id

UNION ALL

SELECT
    'silver.monthly_pulse_timeseries',
    COUNT(*)
FROM silver.monthly_pulse_timeseries
WHERE silver_batch_id = @batch_id;
GO


/* =============================================================================
11. VIEW LONGEST RUNNING TASKS
============================================================================= */

SELECT TOP 10
    task_name,
    duration_sec,
    status,
    started_at,
    ended_at
FROM ops.task_runs
ORDER BY duration_sec DESC;
GO


/* =============================================================================
12. PIPELINE SUCCESS RATE
============================================================================= */

SELECT
    pipeline_name,
    COUNT(*) AS total_runs,
    SUM(CASE WHEN status = 'Success' THEN 1 ELSE 0 END) AS success_runs,
    SUM(CASE WHEN status = 'Failed' THEN 1 ELSE 0 END) AS failed_runs,
    ROUND(
        100.0 * SUM(CASE WHEN status = 'Success' THEN 1 ELSE 0 END)
        / COUNT(*),
        2
    ) AS success_rate_percent
FROM ops.job_runs
GROUP BY pipeline_name
ORDER BY success_rate_percent DESC;
GO

---------------------------------------------------------------------------
SELECT TOP 10 *
FROM ops.job_runs
WHERE status = 'Success'
ORDER BY started_at DESC;
-----------------------------------------------------------------------------
SELECT 'silver.recruitment' AS table_name, COUNT(*) AS total_rows
FROM silver.recruitment

UNION ALL

SELECT 'silver.employee_master', COUNT(*)
FROM silver.employee_master

UNION ALL

SELECT 'silver.performance_timeseries', COUNT(*)
FROM silver.performance_timeseries

UNION ALL

SELECT 'silver.lifecycle_retention', COUNT(*)
FROM silver.lifecycle_retention

UNION ALL

SELECT 'silver.monthly_pulse_timeseries', COUNT(*)
FROM silver.monthly_pulse_timeseries;
----------------------------------------------------------
-- 1. التأكد من عدد الصفوف في طبقة Bronze وطبقة Silver
SELECT 'bronze.recruitment' AS table_name, COUNT(*) AS total_rows FROM bronze.recruitment
UNION ALL
SELECT 'silver.recruitment', COUNT(*) FROM silver.recruitment

UNION ALL
SELECT 'bronze.employee_master', COUNT(*) FROM bronze.employee_master
UNION ALL
SELECT 'silver.employee_master', COUNT(*) FROM silver.employee_master

UNION ALL
SELECT 'bronze.performance_timeseries', COUNT(*) FROM bronze.performance_timeseries
UNION ALL
SELECT 'silver.performance_timeseries', COUNT(*) FROM silver.performance_timeseries

UNION ALL
SELECT 'bronze.lifecycle_retention', COUNT(*) FROM bronze.lifecycle_retention
UNION ALL
SELECT 'silver.lifecycle_retention', COUNT(*) FROM silver.lifecycle_retention

UNION ALL
SELECT 'bronze.monthly_pulse_timeseries', COUNT(*) FROM bronze.monthly_pulse_timeseries
UNION ALL
SELECT 'silver.monthly_pulse_timeseries', COUNT(*) FROM silver.monthly_pulse_timeseries;

---------------------------------------------------------------------------------------
SELECT
    COUNT(*) AS Null_Req_ID
FROM bronze.recruitment
WHERE Req_ID IS NULL
   OR LTRIM(RTRIM(Req_ID)) = '';


   SELECT
    MAX(Skill_Score),
    MAX(Culture_Score),
    MAX(Potential_Score),
    MAX(LQI),
    MAX(True_LQI)
FROM bronze.recruitment;


-------------------------------------------

-- ============================================================
-- GOLD LAYER VALIDATION CHECK
-- Compare Row Counts Between Silver Tables and Gold Views
-- ============================================================

SELECT 'silver.recruitment' AS table_name, COUNT(*) AS total_rows
FROM silver.recruitment

UNION ALL

SELECT 'gold.fact_recruitment', COUNT(*)
FROM gold.fact_recruitment

UNION ALL

SELECT 'silver.employee_master', COUNT(*)
FROM silver.employee_master

UNION ALL

SELECT 'gold.dim_employee', COUNT(*)
FROM gold.dim_employee

UNION ALL

SELECT 'silver.performance_timeseries', COUNT(*)
FROM silver.performance_timeseries

UNION ALL

SELECT 'gold.employee_performance', COUNT(*)
FROM gold.employee_performance

UNION ALL

SELECT 'silver.lifecycle_retention', COUNT(*)
FROM silver.lifecycle_retention

UNION ALL

SELECT 'gold.fact_retention', COUNT(*)
FROM gold.fact_retention

UNION ALL

SELECT 'silver.recruitment (distinct sourcing)', COUNT(DISTINCT Sourcing_Channel)
FROM silver.recruitment

UNION ALL

SELECT 'gold.dim_sourcing', COUNT(*)
FROM gold.dim_sourcing

UNION ALL

SELECT 'silver.lifecycle_retention (distinct exit reasons)', COUNT(DISTINCT Exit_Reason)
FROM silver.lifecycle_retention

UNION ALL

SELECT 'gold.dim_exit_reason', COUNT(*)
FROM gold.dim_exit_reason

UNION ALL

SELECT 'silver.recruitment (distinct candidate)', COUNT(DISTINCT Candidate_ID)
FROM silver.recruitment

UNION ALL

SELECT 'gold.dim_candidate', COUNT(*)
FROM gold.dim_candidate;



SELECT
    Employee_ID,
    COUNT(*) AS cnt
FROM silver.employee_master
GROUP BY Employee_ID
HAVING COUNT(*) > 1
ORDER BY cnt DESC;




SELECT 'bronze.recruitment' AS table_name, COUNT(*) AS total_rows FROM bronze.recruitment
UNION ALL
SELECT 'silver.recruitment' AS table_name, COUNT(*) AS total_rows FROM silver.recruitment

UNION ALL

SELECT 'bronze.employee_master' AS table_name, COUNT(*) AS total_rows FROM bronze.employee_master
UNION ALL
SELECT 'silver.employee_master' AS table_name, COUNT(*) AS total_rows FROM silver.employee_master

UNION ALL

SELECT 'bronze.performance_timeseries' AS table_name, COUNT(*) AS total_rows FROM bronze.performance_timeseries
UNION ALL
SELECT 'silver.performance_timeseries' AS table_name, COUNT(*) AS total_rows FROM silver.performance_timeseries

UNION ALL

SELECT 'bronze.lifecycle_retention' AS table_name, COUNT(*) AS total_rows FROM bronze.lifecycle_retention
-- تذكر إكمال الجزء الخاص بـ silver.lifecycle_retention إذا كنت تحتاج المقارنة بين الطبقتين كاملتين