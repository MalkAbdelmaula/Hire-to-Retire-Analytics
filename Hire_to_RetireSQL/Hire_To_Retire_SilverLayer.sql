/*
================================================================================
SCRIPT: Hire_To_Retire_SilverLayer_v2.sql
PURPOSE: Creates Cleaned, Deduplicated, and Strongly-Typed Silver tables 
         mirroring the 5 source ingestion concepts.
================================================================================
*/

USE Hire_to_retire_DWH;
GO

-- ============================================================
-- Clean Up Old Objects
-- ============================================================
-- Drop Gold Views first due to dependencies
DROP VIEW IF EXISTS gold.fact_retention;
DROP VIEW IF EXISTS gold.employee_performance;
DROP VIEW IF EXISTS gold.fact_recruitment;
DROP VIEW IF EXISTS gold.dim_job;
DROP VIEW IF EXISTS gold.dim_exit_reason;
DROP VIEW IF EXISTS gold.dim_sourcing;
DROP VIEW IF EXISTS gold.dim_candidate;
DROP VIEW IF EXISTS gold.dim_employee;
DROP VIEW IF EXISTS gold.dim_date;

-- Drop Old Silver Dimensional Tables
DROP TABLE IF EXISTS silver.Fact_Recruitment;
DROP TABLE IF EXISTS silver.Employee_Performance;
DROP TABLE IF EXISTS silver.Fact_Retention;
DROP TABLE IF EXISTS silver.Dim_Employee;
DROP TABLE IF EXISTS silver.Dim_Candidate;
DROP TABLE IF EXISTS silver.Dim_Sourcing;
DROP TABLE IF EXISTS silver.Dim_Exit_Reason;
DROP TABLE IF EXISTS silver.Dim_Job;
DROP TABLE IF EXISTS silver.Dim_Date;

-- Drop New Silver Tables if they already exist (for reruns)
DROP TABLE IF EXISTS silver.monthly_pulse_timeseries;
DROP TABLE IF EXISTS silver.lifecycle_retention;
DROP TABLE IF EXISTS silver.performance_timeseries;
DROP TABLE IF EXISTS silver.employee_master;
DROP TABLE IF EXISTS silver.recruitment;
GO

-- Create the Silver Schema if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'silver')
BEGIN
    EXEC('CREATE SCHEMA silver');
END
GO

-- ============================================================
-- TABLE 1: silver.recruitment
-- ============================================================
CREATE TABLE silver.recruitment (
    silver_record_id       BIGINT IDENTITY(1,1) PRIMARY KEY,
    silver_batch_id        UNIQUEIDENTIFIER NOT NULL,
    silver_loaded_at       DATETIME2 DEFAULT SYSUTCDATETIME(),
    
    Req_ID                 NVARCHAR(50) NOT NULL,
    Candidate_ID           NVARCHAR(50) NOT NULL,
    Employee_ID            NVARCHAR(50) NULL,
    Pipeline_Status        NVARCHAR(100) NULL,
    Vacancy_Start_Date     DATE NULL,
    Hire_Date              DATE NULL,
    Days_to_Fill           INT NULL,
    Sourcing_Channel       NVARCHAR(100) NULL,
    Sourcing_Cost          DECIMAL(18,2) NULL,
    Cost_of_Vacancy        DECIMAL(18,2) NULL,
    Total_Acquisition_Cost DECIMAL(18,2) NULL,
    Skill_Score            DECIMAL(5,2) NULL,
    Culture_Score          DECIMAL(5,2) NULL,
    Potential_Score        DECIMAL(5,2) NULL,
    LQI                    DECIMAL(5,2) NULL,
    True_LQI               DECIMAL(5,2) NULL,
    Bias_Flag              BIT NULL,
    Gender                 NVARCHAR(50) NULL,
    Ethnicity              NVARCHAR(100) NULL,
    Age_Band               NVARCHAR(50) NULL,
    Education_Level        NVARCHAR(100) NULL
);
GO

-- ============================================================
-- TABLE 2: silver.employee_master
-- ============================================================
CREATE TABLE silver.employee_master (
    silver_record_id       BIGINT IDENTITY(1,1) PRIMARY KEY,
    silver_batch_id        UNIQUEIDENTIFIER NOT NULL,
    silver_loaded_at       DATETIME2 DEFAULT SYSUTCDATETIME(),

    Employee_ID            NVARCHAR(50) NOT NULL,
    Candidate_ID           NVARCHAR(50) NULL,
    Hire_Date              DATE NULL,
    Department             NVARCHAR(100) NULL,
    Role                   NVARCHAR(200) NULL,
    Base_Salary            DECIMAL(18,2) NULL,
    Manager_ID             NVARCHAR(50) NULL,
    Manager_Effect         DECIMAL(5,2) NULL,
    Is_Bad_Manager         BIT NULL,
    Is_Biased_Manager      BIT NULL,
    Gender                 NVARCHAR(50) NULL,
    Ethnicity              NVARCHAR(100) NULL,
    Age_Band               NVARCHAR(50) NULL,
    Education_Level        NVARCHAR(100) NULL,
    Skill_Score            DECIMAL(5,2) NULL,
    Culture_Score          DECIMAL(5,2) NULL,
    Potential_Score        DECIMAL(5,2) NULL,
    LQI                    DECIMAL(5,2) NULL
);
GO

-- ============================================================
-- TABLE 3: silver.performance_timeseries
-- ============================================================
CREATE TABLE silver.performance_timeseries (
    silver_record_id        BIGINT IDENTITY(1,1) PRIMARY KEY,
    silver_batch_id         UNIQUEIDENTIFIER NOT NULL,
    silver_loaded_at        DATETIME2 DEFAULT SYSUTCDATETIME(),

    Employee_ID             NVARCHAR(50) NOT NULL,
    Quarter_Label           NVARCHAR(20) NULL,
    Quarter_Number          TINYINT NULL,
    Quarter_Date            DATE NULL,
    Tenure_Quarters         SMALLINT NULL,
    KPI_Achievement         DECIMAL(5,2) NULL,
    Quality_of_Work         DECIMAL(5,2) NULL,
    Skill_Acquisition_Score DECIMAL(5,2) NULL
);
GO

-- ============================================================
-- TABLE 4: silver.lifecycle_retention
-- ============================================================
CREATE TABLE silver.lifecycle_retention (
    silver_record_id       BIGINT IDENTITY(1,1) PRIMARY KEY,
    silver_batch_id        UNIQUEIDENTIFIER NOT NULL,
    silver_loaded_at       DATETIME2 DEFAULT SYSUTCDATETIME(),

    Employee_ID            NVARCHAR(50) NOT NULL,
    Employment_Status      NVARCHAR(50) NULL,
    Hire_Date              DATE NULL,
    Termination_Date       DATE NULL,
    Total_Tenure_Months    DECIMAL(6,2) NULL,
    Comp_vs_Market         DECIMAL(5,2) NULL,
    Final_Salary           DECIMAL(18,2) NULL,
    Avg_KPI_Career         DECIMAL(5,2) NULL,
    Promotion_Count        TINYINT NULL,
    Last_Promotion_Date    DATE NULL,
    Exit_Reason            NVARCHAR(200) NULL,
    Attrition_Risk_Score   DECIMAL(5,2) NULL
);
GO

-- ============================================================
-- TABLE 5: silver.monthly_pulse_timeseries
-- ============================================================
CREATE TABLE silver.monthly_pulse_timeseries (
    silver_record_id       BIGINT IDENTITY(1,1) PRIMARY KEY,
    silver_batch_id        UNIQUEIDENTIFIER NOT NULL,
    silver_loaded_at       DATETIME2 DEFAULT SYSUTCDATETIME(),

    Employee_ID            NVARCHAR(50) NOT NULL,
    Year_Month             NVARCHAR(20) NULL,
    Pulse_Date             DATE NULL,
    Month_Number           TINYINT NULL,
    Monthly_Pulse_Score    DECIMAL(5,2) NULL,
    Culture_Band           NVARCHAR(50) NULL
);
GO