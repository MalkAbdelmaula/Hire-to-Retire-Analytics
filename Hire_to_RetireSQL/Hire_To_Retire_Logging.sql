/*
================================================================================
SCRIPT: 00_create_ops_logging.sql
PURPOSE: Creates the operational metadata tables to track Bronze, Silver, and Gold.
================================================================================
*/

USE Hire_to_retire_DWH;
GO

-- Create the ops schema if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'ops')
BEGIN
    EXEC('CREATE SCHEMA ops');
END
GO

-- 1. JOB RUNS: Tracks the overall execution of a Python script (e.g., "Bronze_Load_Batch")
IF OBJECT_ID(N'ops.job_runs', N'U') IS NULL
BEGIN
    CREATE TABLE ops.job_runs (
        job_run_id    UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(),
        pipeline_name NVARCHAR(128)    NOT NULL, -- e.g., 'Bronze_Ingestion'
        status        VARCHAR(20)      NOT NULL CHECK (status IN ('Running', 'Success', 'Failed')),
        started_at    DATETIME2(6)     NOT NULL DEFAULT SYSUTCDATETIME(),
        ended_at      DATETIME2(6)     NULL,
        duration_sec  DECIMAL(18, 4)   NULL,
        message       NVARCHAR(MAX)    NULL      -- Captures error messages if it fails
    );
END;
GO

-- 2. TASK RUNS: Tracks individual tables within a job (e.g., "recruitment_table")
IF OBJECT_ID(N'ops.task_runs', N'U') IS NULL
BEGIN
    CREATE TABLE ops.task_runs (
        task_run_id   BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        job_run_id    UNIQUEIDENTIFIER     NOT NULL,
        task_name     NVARCHAR(128)        NOT NULL, -- e.g., 'bronze.recruitment'
        status        VARCHAR(20)          NOT NULL CHECK (status IN ('Running', 'Success', 'Failed')),
        started_at    DATETIME2(6)         NOT NULL DEFAULT SYSUTCDATETIME(),
        ended_at      DATETIME2(6)         NULL,
        duration_sec  DECIMAL(18, 4)       NULL,
        rows_read     INT NULL,
        rows_inserted INT NULL,
        rows_updated  INT NULL,
        rows_rejected INT NULL, -- Rows that failed validation
        message       NVARCHAR(MAX) NULL,
        CONSTRAINT fk_task_to_job FOREIGN KEY (job_run_id) REFERENCES ops.job_runs(job_run_id)
    );
END;
GO

-- 3. SOURCE FILE AUDIT: Specifically for the Bronze layer to track Excel files
IF OBJECT_ID(N'ops.source_file_audit', N'U') IS NULL
BEGIN
    CREATE TABLE ops.source_file_audit (
        audit_id         BIGINT IDENTITY(1,1) PRIMARY KEY,
        job_run_id       UNIQUEIDENTIFIER     NOT NULL,
        source_table     NVARCHAR(128)        NOT NULL, -- e.g., 'recruitment'
        file_name        NVARCHAR(512)        NOT NULL,
        file_size_bytes  BIGINT               NULL,
        row_count        INT                  NULL,
        file_modified_at DATETIME2(6)         NULL,
        loaded_at        DATETIME2(6)         NOT NULL DEFAULT SYSUTCDATETIME()
    );
END;
GO

-- 4. DATA QUALITY RESULTS: For the Silver layer to track "Bad Data" (e.g., Null IDs)
IF OBJECT_ID(N'ops.data_quality_results', N'U') IS NULL
BEGIN
    CREATE TABLE ops.data_quality_results (
        dq_id            BIGINT IDENTITY(1,1) PRIMARY KEY,
        job_run_id       UNIQUEIDENTIFIER     NULL,
        table_name       NVARCHAR(256)        NOT NULL,
        test_name        NVARCHAR(256)        NOT NULL, -- e.g., 'Check_Null_Employee_ID'
        status           VARCHAR(20)          NOT NULL CHECK (status IN ('Pass', 'Warn', 'Fail')),
        failed_row_count INT                  NULL,
        checked_at       DATETIME2(6)         NOT NULL DEFAULT SYSUTCDATETIME(),
        details          NVARCHAR(MAX)        NULL
    );
END;
GO



-- Drop the existing table (Warning: this deletes existing logs in this table)
DROP TABLE IF EXISTS ops.task_runs; -- Must drop child table first due to Foreign Key
DROP TABLE IF EXISTS ops.job_runs;

-- Re-create with the DEFAULT NEWID() constraint
CREATE TABLE ops.job_runs (
    job_run_id    UNIQUEIDENTIFIER NOT NULL PRIMARY KEY CONSTRAINT df_job_id DEFAULT NEWID(),
    pipeline_name NVARCHAR(128)    NOT NULL,
    status        VARCHAR(20)      NOT NULL CHECK (status IN ('Running', 'Success', 'Failed')),
    started_at    DATETIME2(6)     NOT NULL DEFAULT SYSUTCDATETIME(),
    ended_at      DATETIME2(6)     NULL,
    duration_sec  DECIMAL(18, 4)   NULL,
    message       NVARCHAR(MAX)    NULL
);

-- Re-create the task_runs table so it can link back to job_runs
CREATE TABLE ops.task_runs (
    task_run_id   BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    job_run_id    UNIQUEIDENTIFIER     NOT NULL,
    task_name     NVARCHAR(128)        NOT NULL,
    status        VARCHAR(20)          NOT NULL CHECK (status IN ('Running', 'Success', 'Failed')),
    started_at    DATETIME2(6)         NOT NULL DEFAULT SYSUTCDATETIME(),
    ended_at      DATETIME2(6)         NULL,
    duration_sec  DECIMAL(18, 4)       NULL,
    rows_read     INT NULL,
    rows_inserted INT NULL,
    rows_updated  INT NULL,
    rows_rejected INT NULL,
    message       NVARCHAR(MAX) NULL,
    CONSTRAINT fk_task_to_job FOREIGN KEY (job_run_id) REFERENCES ops.job_runs(job_run_id)
);



SELECT TOP 5
    job_run_id,
    pipeline_name,
    status,
    started_at
FROM ops.job_runs
ORDER BY started_at DESC;


SELECT job_run_id, pipeline_name, message 
FROM ops.job_runs 
WHERE status = 'Failed'
ORDER BY started_at DESC;


SELECT task_name, status, rows_inserted, message
FROM ops.task_runs
WHERE job_run_id = '1CA150A6-8CF3-400A-A09B-7E607E4D6DB7';

ALTER TABLE ops.task_runs ALTER COLUMN rows_inserted BIGINT;
ALTER TABLE ops.task_runs ALTER COLUMN rows_read BIGINT;
DELETE FROM bronze.recruitment WHERE load_batch_id = '1CA150A6-8CF3-400A-A09B-7E607E4D6DB7';

