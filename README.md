# Hire-to-Retire (H2R) Analytics Platform

**Technologies:** SQL Server · Python · Power BI


An end-to-end HR analytics project that takes raw Excel data through a SQL Server medallion architecture (Staging → Bronze → Silver → Gold) and visualizes it in a persona-driven Power BI model — covering the full employee lifecycle from recruitment to exit.

---

## 1. Project Overview

Hire-to-Retire (H2R) is a data warehouse and BI project that models the complete employee journey — sourcing, hiring, performance, engagement, and eventual exit — as a single analytical system built on SQL Server and Power BI.

## 2. Business Problem

HR data usually lives in disconnected spreadsheets — one for recruitment, one for the employee roster, one for performance, one for exits, one for engagement surveys. This project consolidates all of that into one governed warehouse and one BI model, so stakeholders can answer questions such as:

- What does it cost to fill a role, and which sourcing channels perform best?
- Are we hiring candidates who go on to perform well?
- Is attrition concentrated among high performers, and what does it cost?
- Are there signs of bias in pay, promotions, or manager effect?

## 3. Architecture Diagram
Excel Workbooks
-> Staging -> Bronze -> Silver -> Gold (Star Schema Views)
-> Power BI Semantic Model
-> CEO / CFO / COO / TA / HRBP / L&D Dashboards
![ERD](StarSchema.png)
![workflow](workflow.png)

## 4. Dataset

Source data comes from 5 Excel sheets:

- **Recruitment** — requisitions, candidates, sourcing cost, hire outcome
- **Employee_Master** — one row per employee: department, role, salary, manager
- **Performance_Timeseries** — quarterly KPI and skill scores per employee
- **Lifecycle_Retention** — tenure, exit reason, attrition risk
- **Monthly_Pulse_Timeseries** — monthly engagement/culture pulse scores

[OG Dataset here](hire_to_retire_analytics/hire_to_retire_analytics.xlsx)

## 5. Data Warehouse Layers

- **Staging** — raw landing zone, a 1:1 copy of the Excel data [check it here](Hire_to_RetireSQL/Hire_To_Retire_StagingLayer.sql)
- **Bronze** — durable historical copy of every load [check it here](Hire_to_RetireSQL/Hire_To_Retire_BronzeTables.sql)
- **Silver** — cleaned, validated, and properly typed data [check it here](Hire_to_RetireSQL/Hire_To_Retire_SilverLayer.sql)
- **Gold** — business-ready star schema (6 dimensions + 3 facts), exposed as SQL views [check it here](Hire_to_RetireSQL/Hire_To_Retire_GoldLayer.sql)
- **Ops** — schema for pipeline logging/observability [check it here](Hire_to_RetireSQL/Hire_To_Retire_Logging.sql)

## 6. ETL Pipeline (Python → SQL)

- **orchestrator.py** — runs the full pipeline in order [Check it here](orchestrator.py)
- **master_load_staging.py** — Excel → Staging [Check it here](master_load_staging.py)
- **Load_Bronze.py** — Staging → Bronze [Check it here](Load_Bronze.py)
- **Load_Silver.py** — Bronze → Silver (cleans & validates) [Check it here](Load_Silver.py)
- **run_silver.py / Load_Gold.py / run_gold.py** — deploy the Silver/Gold SQL views [Check them here][run_silver](run_Silver.py) [Load_Gold](Load_Gold.py) [run_gold](run_gold.py)
- **SQLServerConnection.py / RunSQLScript.py** — shared connection & SQL execution helpers [Check them here][SQLServerConnection](SQLServerConnection.py) [ RunSQLScript]( RunSQLScript.py)

## 7. Power BI Model

- Star schema built on the Gold views (Import mode)
- ~90 DAX measures organized by persona: CEO, CFO, COO, TA, HRBP, Managers/L&D
- 17 report pages, grouped by persona
- Dynamic slicers (field parameters) for bias, sourcing channel, and promotion-effect views

**Development approach:** 

During development, a **Data Valve** parameter was implemented in Power Query to limit each Gold fact table to the first **10,000 rows**. This parameter can be toggled on or off, allowing the model to use a lightweight sample during development and automatically load the complete dataset for the final refresh.

This approach provides several advantages:

- **Faster development cycle** by reducing refresh times while creating relationships, measures, and visuals.
- **Lower SQL Server and network load** during frequent development refreshes.
- **Early validation** of the data model, relationships, and DAX calculations using representative data.
- **Easy transition to production**, as disabling the Data Valve loads the full dataset without requiring any changes to the report or data model.

## 8. KPIs & Business Questions

- **Cost per Hire / Total Acquisition Cost** — how much are we spending to hire?
- **LQI Gap** — how far off is predicted candidate quality from actual performance?
- **Attrition Risk / Exit Rate** — who's leaving, and what does it cost?
- **Employee ROI** — are we getting value back for what we invest in people?
- **Promotion Effectiveness / High-Potential Retention** — are we growing and keeping our best people?

## 9. Project Structure

Hire-to-Retire-DWH/
├── orchestrator.py
├── sql/            # DDL & view scripts
├── etl/            # Python ETL scripts
├── powerbi/        # Power BI project (.pbip)
└── docs/
    └── screenshots/
        ├── workflow.png
        ├── CFO.png
        ├── COO.png
        ├── TA.png
        └── StarSchema.png

## 10. Technologies Used

SQL Server · Python (pandas, pyodbc, python-dotenv) · Power BI (DAX, star schema) · Excel · Git

## 11. Recognition & Team

Awarded **1st Place (Best Project)** in the **Digital Egypt Pioneers Initiative (DEPI / رواد مصر الرقمية)** — Data Analytics Specialist Track.

- **Team:** Malk Abdelmaula, Habiba Mahmoud, Nada Thabet

## 12. How to Run

1. Install Python packages: `pip install pandas pyodbc python-dotenv openpyxl`
2. Copy `_env` to `.env` and fill in your SQL Server details
3. Run the SQL setup scripts once, in order (Create DB → Logging → Staging → Bronze → Silver → Gold)
4. Place your Excel source files in the configured folder
5. Run `python orchestrator.py` to execute the full pipeline
6. Open the Power BI project and refresh the data source

## 13. Dashboard Screenshots (PDF Order)

1. **Hire To retire Analysis**
   ![Hire To retire Analysis](Dashboard_Hire_To_Retire/1.jpg)

2. **Performance overview**
   ![Performance overview](Dashboard_Hire_To_Retire/2.jpg)

3. **Talent Acquisition Quality & Early Attrition Analytics**
   ![Talent Acquisition Quality & Early Attrition Analytics](Dashboard_Hire_To_Retire/3.jpg)

4. **Leadership Impact & Strategic Growth ROI**
   ![Leadership Impact & Strategic Growth ROI](Dashboard_Hire_To_Retire/4.jpg)

5. **Investment & Hiring ROI**
   ![Investment & Hiring ROI](Dashboard_Hire_To_Retire/5.jpg)

6. **Financial Leakage**
   ![Financial Leakage](Dashboard_Hire_To_Retire/6.jpg)

7. **Hiring Quality & Recruitment Effectiveness**
   ![Hiring Quality & Recruitment Effectiveness](Dashboard_Hire_To_Retire/7.jpg)

8. **Talent Growth & Retention**
   ![Talent Growth & Retention](Dashboard_Hire_To_Retire/8.jpg)

9. **Fairness and Organizational Health**
   ![Fairness and Organizational Health](Dashboard_Hire_To_Retire/9.jpg)

10. **Workforce Productivity & Operational Performance**
    ![Workforce Productivity & Operational Performance](Dashboard_Hire_To_Retire/10.jpg)

11. **Operational Health & Team Effectiveness**
    ![Operational Health & Team Effectiveness](Dashboard_Hire_To_Retire/11.jpg)

12. **Manger Impact & Team Performance**
    ![Manger Impact & Team Performance](Dashboard_Hire_To_Retire/12.jpg)

13. **Employee Retention & Leadership Impact Analysis**
    ![Employee Retention & Leadership Impact Analysis](Dashboard_Hire_To_Retire/13.jpg)

14. **Employee Retention & Risk Analysis**
    ![Employee Retention & Risk Analysis](Dashboard_Hire_To_Retire/14.jpg)

15. **Compensation & Performance**
    ![Compensation & Performance](Dashboard_Hire_To_Retire/15.jpg)

16. **Skill Acquisition & Attrition Drivers**
    ![Skill Acquisition & Attrition Drivers](Dashboard_Hire_To_Retire/16.jpg)

17. **Departmental Performance & Talent**
    ![Departmental Performance & Talent](Dashboard_Hire_To_Retire/17.jpg)
