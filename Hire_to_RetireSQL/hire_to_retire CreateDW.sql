/*
================================================================================
SCRIPT: 00_create_database.sql
PURPOSE: Drops existing storage and creates the primary DWH database.
================================================================================
*/

USE master;
GO

-- Drop the old Excel storage if it exists to start fresh
IF DB_ID(N'ExcelDataStorage') IS NOT NULL
BEGIN
    ALTER DATABASE ExcelDataStorage SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ExcelDataStorage;
END
GO

-- Drop the new DWH if it exists (allows you to rerun this script to reset everything)
IF DB_ID(N'Hire_to_retire_DWH') IS NOT NULL
BEGIN
    ALTER DATABASE Hire_to_retire_DWH SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Hire_to_retire_DWH;
END
GO

-- Create the new, professionally named Data Warehouse
CREATE DATABASE Hire_to_retire_DWH;
GO