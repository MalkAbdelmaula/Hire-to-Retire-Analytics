 /*

================================================================================

SCRIPT: 02_create_staging_tables.sql

PURPOSE: Creates SQL Server staging tables for the Hire-to-Retire DWH.

================================================================================

*/



USE Hire_to_retire_DWH;

GO



-- Create Staging Schema if it doesn't exist

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'staging')

BEGIN

    EXEC('CREATE SCHEMA staging');

END

GO



-- 1. Staging Recruitment

IF OBJECT_ID(N'staging.recruitment', N'U') IS NULL

BEGIN

    CREATE TABLE staging.recruitment (

        Req_ID                 VARCHAR(255) NULL,

        Candidate_ID           VARCHAR(255) NULL,

        Employee_ID            VARCHAR(255) NULL,

        Pipeline_Status        VARCHAR(255) NULL,

        Vacancy_Start_Date     VARCHAR(255) NULL,

        Hire_Date              VARCHAR(255) NULL,

        Days_to_Fill           VARCHAR(255) NULL,

        Sourcing_Channel       VARCHAR(255) NULL,

        Sourcing_Cost          VARCHAR(255) NULL,

        Cost_of_Vacancy        VARCHAR(255) NULL,

        Total_Acquisition_Cost VARCHAR(255) NULL,

        Skill_Score            VARCHAR(255) NULL,

        Culture_Score          VARCHAR(255) NULL,

        Potential_Score        VARCHAR(255) NULL,

        LQI                    VARCHAR(255) NULL,

        True_LQI               VARCHAR(255) NULL,

        Bias_Flag              VARCHAR(255) NULL,

        Gender                 VARCHAR(255) NULL,

        Ethnicity              VARCHAR(255) NULL,

        Age_Band               VARCHAR(255) NULL,

        Education_Level        VARCHAR(255) NULL,

        -- Metadata Columns from Reference

        batch_id               UNIQUEIDENTIFIER NOT NULL,

        source_file            NVARCHAR(4000) NOT NULL,

        loaded_at              DATETIME2(6) NOT NULL,

        row_hash               VARBINARY(32) NOT NULL

    );

END;

GO



-- 2. Staging Employee Master

IF OBJECT_ID(N'staging.employee_master', N'U') IS NULL

BEGIN

    CREATE TABLE staging.employee_master (

        Employee_ID        VARCHAR(255) NULL,

        Candidate_ID       VARCHAR(255) NULL,

        Hire_Date          VARCHAR(255) NULL,

        Department         VARCHAR(255) NULL,

        Role               VARCHAR(255) NULL,

        Base_Salary        VARCHAR(255) NULL,

        Manager_ID         VARCHAR(255) NULL,

        Manager_Effect     VARCHAR(255) NULL,

        Is_Bad_Manager     VARCHAR(255) NULL,

        Is_Biased_Manager  VARCHAR(255) NULL,

        Gender             VARCHAR(255) NULL,

        Ethnicity          VARCHAR(255) NULL,

        Age_Band           VARCHAR(255) NULL,

        Education_Level    VARCHAR(255) NULL,

        Skill_Score        VARCHAR(255) NULL,

        Culture_Score      VARCHAR(255) NULL,

        Potential_Score    VARCHAR(255) NULL,

        LQI                VARCHAR(255) NULL,

        batch_id           UNIQUEIDENTIFIER NOT NULL,

        source_file        NVARCHAR(4000) NOT NULL,

        loaded_at          DATETIME2(6) NOT NULL,

        row_hash           VARBINARY(32) NOT NULL

    );

END;

GO



-- 3. Staging Performance Timeseries

IF OBJECT_ID(N'staging.performance_timeseries', N'U') IS NULL

BEGIN

    CREATE TABLE staging.performance_timeseries (

        Employee_ID              VARCHAR(255) NULL,

        Quarter_Label            VARCHAR(255) NULL,

        Quarter_Number           VARCHAR(255) NULL,

        Quarter_Date             VARCHAR(255) NULL,

        Tenure_Quarters          VARCHAR(255) NULL,

        KPI_Achievement          VARCHAR(255) NULL,

        Quality_of_Work          VARCHAR(255) NULL,

        Skill_Acquisition_Score  VARCHAR(255) NULL,

        batch_id                 UNIQUEIDENTIFIER NOT NULL,

        source_file              NVARCHAR(4000) NOT NULL,

        loaded_at                DATETIME2(6) NOT NULL,

        row_hash                 VARBINARY(32) NOT NULL

    );

END;

GO



-- 4. Staging Lifecycle Retention

IF OBJECT_ID(N'staging.lifecycle_retention', N'U') IS NULL

BEGIN

    CREATE TABLE staging.lifecycle_retention (

        Employee_ID          VARCHAR(255) NULL,

        Employment_Status    VARCHAR(255) NULL,

        Hire_Date            VARCHAR(255) NULL,

        Termination_Date     VARCHAR(255) NULL,

        Total_Tenure_Months  VARCHAR(255) NULL,

        Comp_vs_Market       VARCHAR(255) NULL,

        Final_Salary         VARCHAR(255) NULL,

        Avg_KPI_Career       VARCHAR(255) NULL,

        Promotion_Count      VARCHAR(255) NULL,

        Last_Promotion_Date  VARCHAR(255) NULL,

        Exit_Reason          VARCHAR(255) NULL,

        Attrition_Risk_Score VARCHAR(255) NULL,

        batch_id             UNIQUEIDENTIFIER NOT NULL,

        source_file          NVARCHAR(4000) NOT NULL,

        loaded_at            DATETIME2(6) NOT NULL,

        row_hash             VARBINARY(32) NOT NULL

    );

END;

GO



-- 5. Staging Monthly Pulse Timeseries

IF OBJECT_ID(N'staging.monthly_pulse_timeseries', N'U') IS NULL

BEGIN

    CREATE TABLE staging.monthly_pulse_timeseries (

        Employee_ID          VARCHAR(255) NULL,

        Year_Month           VARCHAR(255) NULL,

        Pulse_Date           VARCHAR(255) NULL,

        Month_Number         VARCHAR(255) NULL,

        Monthly_Pulse_Score  VARCHAR(255) NULL,

        Culture_Band         VARCHAR(255) NULL,

        batch_id             UNIQUEIDENTIFIER NOT NULL,

        source_file          NVARCHAR(4000) NOT NULL,

        loaded_at            DATETIME2(6) NOT NULL,

        row_hash             VARBINARY(32) NOT NULL

    );

END;

GO


SELECT COUNT(*) AS StagingCount FROM stagin
g.recruitment;
