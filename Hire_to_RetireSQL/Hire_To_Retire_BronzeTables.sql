/*
================================================================================
SCRIPT: Create_HR_Bronze_Layer.sql
PURPOSE: Creates Bronze tables for Hire-to-Retire Analytics.
Note: All functional columns are VARCHAR to ensure 100% load success.
================================================================================
*/

-- Sets the context of the script to the 'ExcelDataStorage' database
USE Hire_to_retire_DWH;-- GO signals the end of a batch of SQL statements to be processed
GO

-- SECTION: Create the Bronze Schema
-- Checks the system metadata to see if a schema named 'bronze' already exists
IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'bronze')
BEGIN
    -- Executes the string as a command to create the schema (used in a block to avoid syntax rules)
    EXEC('CREATE SCHEMA bronze');
END
GO

-- SECTION 1: Recruitment Table
-- Checks if the recruitment table already exists in the bronze schema ('U' stands for User Table)
IF OBJECT_ID(N'bronze.recruitment', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.recruitment (
        -- METADATA COLUMNS: Used for tracking and auditing the data load
        -- A unique, auto-incrementing ID for every record in the bronze layer
        bronze_record_id BIGINT IDENTITY(1,1) PRIMARY KEY,
        -- A unique ID for the specific run/batch that loaded this data
        load_batch_id    UNIQUEIDENTIFIER NOT NULL,
        -- Stores the name of the Excel file the data came from
        source_file_name NVARCHAR(512) NOT NULL,
        -- Records the exact UTC time the row was inserted into SQL Server
        loaded_at        DATETIME2 DEFAULT SYSUTCDATETIME(),
        
        -- SOURCE DATA COLUMNS: Captures the raw data from Excel
        -- VARCHAR(255) is used for everything to prevent errors if Excel has "dirty" data (like text in a date column)
        Req_ID                 VARCHAR(255),
        Candidate_ID           VARCHAR(255),
        Employee_ID            VARCHAR(255),
        Pipeline_Status        VARCHAR(255),
        Vacancy_Start_Date     VARCHAR(255),
        Hire_Date              VARCHAR(255),
        Days_to_Fill           VARCHAR(255),
        Sourcing_Channel       VARCHAR(255),
        Sourcing_Cost          VARCHAR(255),
        Cost_of_Vacancy        VARCHAR(255),
        Total_Acquisition_Cost VARCHAR(255),
        Skill_Score            VARCHAR(255),
        Culture_Score          VARCHAR(255),
        Potential_Score        VARCHAR(255),
        LQI                    VARCHAR(255),
        True_LQI               VARCHAR(255),
        Bias_Flag              VARCHAR(255),
        Gender                 VARCHAR(255),
        Ethnicity              VARCHAR(255),
        Age_Band               VARCHAR(255),
        Education_Level        VARCHAR(255)
    );
END;
GO

-- SECTION 2: Employee Master Table
-- Checks if the employee_master table exists before creating it
IF OBJECT_ID(N'bronze.employee_master', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.employee_master (
        -- Standard Metadata for tracking the source and timing of the load
        bronze_record_id BIGINT IDENTITY(1,1) PRIMARY KEY,
        load_batch_id    UNIQUEIDENTIFIER NOT NULL,
        source_file_name NVARCHAR(512) NOT NULL,
        loaded_at        DATETIME2 DEFAULT SYSUTCDATETIME(),

        -- Raw employee attributes from the source
        Employee_ID        VARCHAR(255),
        Candidate_ID       VARCHAR(255),
        Hire_Date          VARCHAR(255),
        Department         VARCHAR(255),
        Role               VARCHAR(255),
        Base_Salary        VARCHAR(255),
        Manager_ID         VARCHAR(255),
        Manager_Effect     VARCHAR(255),
        Is_Bad_Manager     VARCHAR(255),
        Is_Biased_Manager  VARCHAR(255),
        Gender             VARCHAR(255),
        Ethnicity          VARCHAR(255),
        Age_Band           VARCHAR(255),
        Education_Level    VARCHAR(255),
        Skill_Score        VARCHAR(255),
        Culture_Score      VARCHAR(255),
        Potential_Score    VARCHAR(255),
        LQI                VARCHAR(255)
    );
END;
GO

-- SECTION 3: Performance Timeseries Table
-- Checks if the performance table exists before creating it
IF OBJECT_ID(N'bronze.performance_timeseries', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.performance_timeseries (
        -- Standard Metadata header for data lineage
        bronze_record_id BIGINT IDENTITY(1,1) PRIMARY KEY,
        load_batch_id    UNIQUEIDENTIFIER NOT NULL,
        source_file_name NVARCHAR(512) NOT NULL,
        loaded_at        DATETIME2 DEFAULT SYSUTCDATETIME(),

        -- Raw performance tracking data over time
        Employee_ID              VARCHAR(255),
        Quarter_Label            VARCHAR(255),
        Quarter_Number           VARCHAR(255),
        Quarter_Date             VARCHAR(255),
        Tenure_Quarters          VARCHAR(255),
        KPI_Achievement          VARCHAR(255),
        Quality_of_Work          VARCHAR(255),
        Skill_Acquisition_Score  VARCHAR(255)
    );
END;
GO

-- 4. Lifecycle Retention Table
-- Checks if the table exists in the bronze schema before creating
IF OBJECT_ID(N'bronze.lifecycle_retention', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.lifecycle_retention (
        -- Standard Metadata for tracking the source and timing of the load
        bronze_record_id BIGINT IDENTITY(1,1) PRIMARY KEY,
        load_batch_id    UNIQUEIDENTIFIER NOT NULL,
        source_file_name NVARCHAR(512) NOT NULL,
        loaded_at        DATETIME2 DEFAULT SYSUTCDATETIME(),

        -- Raw data captured as VARCHAR to ensure 100% load success
        Employee_ID          VARCHAR(255),
        Employment_Status    VARCHAR(255),
        Hire_Date            VARCHAR(255),
        Termination_Date     VARCHAR(255),
        Total_Tenure_Months  VARCHAR(255),
        Comp_vs_Market       VARCHAR(255),
        Final_Salary         VARCHAR(255),
        Avg_KPI_Career       VARCHAR(255),
        Promotion_Count      VARCHAR(255),
        Last_Promotion_Date  VARCHAR(255),
        Exit_Reason          VARCHAR(255),
        Attrition_Risk_Score VARCHAR(255)
    );
END;
GO

-- 5. Monthly Pulse Timeseries Table
-- Ensures the table is only created if it doesn't already exist
IF OBJECT_ID(N'bronze.monthly_pulse_timeseries', N'U') IS NULL
BEGIN
    CREATE TABLE bronze.monthly_pulse_timeseries (
        -- Standard Metadata header
        bronze_record_id BIGINT IDENTITY(1,1) PRIMARY KEY,
        load_batch_id    UNIQUEIDENTIFIER NOT NULL,
        source_file_name NVARCHAR(512) NOT NULL,
        loaded_at        DATETIME2 DEFAULT SYSUTCDATETIME(),

        -- Raw time-series survey data
        Employee_ID          VARCHAR(255),
        Year_Month           VARCHAR(255),
        Pulse_Date           VARCHAR(255),
        Month_Number         VARCHAR(255),
        Monthly_Pulse_Score  VARCHAR(255),
        Culture_Band         VARCHAR(255)
    );
END;
GO






