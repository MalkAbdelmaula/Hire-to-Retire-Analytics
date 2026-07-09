"""
================================================================================
SCRIPT : load_silver_layer_v2_FIXED_FULL.py

PURPOSE:
    Loads Bronze → Silver safely with:
    ✓ Validation
    ✓ Better date parsing
    ✓ Decimal overflow protection
    ✓ Row-level error logging
    ✓ NOT NULL protection
    ✓ Safe BIT conversion
    ✓ Full 5-table Silver pipeline
================================================================================
"""

import uuid
from datetime import datetime
import pyodbc
from SQLServerConnection import get_sql_connection

# ============================================================
# HELPERS
# ============================================================

def new_batch_id():
    return str(uuid.uuid4())

# ------------------------------------------------------------

def safe_str(value, default=None):

    if value is None:
        return default

    val = str(value).strip()

    if val.upper() in ("", "NULL", "NAN", "NONE"):
        return default

    return val

# ------------------------------------------------------------

def safe_int(value, default=None):

    try:

        if value is None:
            return default

        val = str(value).strip()

        if val.upper() in ("", "NULL", "NAN"):
            return default

        return int(float(val))

    except:
        return default

# ------------------------------------------------------------

def safe_decimal(value, max_value=None, default=None):

    try:

        if value is None:
            return default

        val = str(value).strip()

        if val.upper() in ("", "NULL", "NAN"):
            return default

        num = float(val)

        if max_value is not None and abs(num) > max_value:
            return default

        return num

    except:
        return default

# ------------------------------------------------------------

def safe_date(value, default=None):

    if value is None:
        return default

    val = str(value).strip()

    formats = [
        '%Y-%m-%d',
        '%Y-%m-%d %H:%M:%S',
        '%m/%d/%Y',
        '%d/%m/%Y',
        '%Y/%m/%d',
        '%d-%m-%Y',
        '%m-%d-%Y'
    ]

    for fmt in formats:

        try:
            return datetime.strptime(val.split('.')[0], fmt).date()
        except:
            continue

    return default

# ------------------------------------------------------------

def safe_bit(value, default=None):

    if value is None:
        return default

    val = str(value).strip().upper()

    if val in ('1', 'TRUE', 'YES', 'Y'):
        return 1

    if val in ('0', 'FALSE', 'NO', 'N'):
        return 0

    return default

# ============================================================
# ROW EXECUTION LOGGER
# ============================================================

def execute_rows(cursor, insert_sql, rows, table_name):

    success = 0
    failed = 0

    for idx, row in enumerate(rows, start=1):

        try:

            cursor.execute(insert_sql, row)

            success += 1

        except Exception as e:

            failed += 1

            print("\n" + "=" * 80)
            print(f"FAILED ROW #{idx} IN {table_name}")
            print("=" * 80)
            print("ROW:")
            print(row)
            print("\nERROR:")
            print(e)
            print("=" * 80)

    print(f"\n{table_name}")
    print(f"SUCCESS ROWS : {success}")
    print(f"FAILED ROWS  : {failed}")

# ============================================================
# 1. RECRUITMENT
# ============================================================

def load_silver_recruitment(cursor, batch_id):

    print("\n-> Loading silver.recruitment")

    cursor.execute("DELETE FROM silver.recruitment")

    cursor.execute("""
        SELECT
            Req_ID,
            Candidate_ID,
            Employee_ID,
            Pipeline_Status,
            Vacancy_Start_Date,
            Hire_Date,
            Days_to_Fill,
            Sourcing_Channel,
            Sourcing_Cost,
            Cost_of_Vacancy,
            Total_Acquisition_Cost,
            Skill_Score,
            Culture_Score,
            Potential_Score,
            LQI,
            True_LQI,
            Bias_Flag,
            Gender,
            Ethnicity,
            Age_Band,
            Education_Level
        FROM bronze.recruitment
    """)

    rows = cursor.fetchall()

    insert_sql = """
        INSERT INTO silver.recruitment (
            silver_batch_id,
            Req_ID,
            Candidate_ID,
            Employee_ID,
            Pipeline_Status,
            Vacancy_Start_Date,
            Hire_Date,
            Days_to_Fill,
            Sourcing_Channel,
            Sourcing_Cost,
            Cost_of_Vacancy,
            Total_Acquisition_Cost,
            Skill_Score,
            Culture_Score,
            Potential_Score,
            LQI,
            True_LQI,
            Bias_Flag,
            Gender,
            Ethnicity,
            Age_Band,
            Education_Level
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    """

    cleaned = []

    for r in rows:

        req_id = safe_str(r[0])
        candidate_id = safe_str(r[1])

        if not req_id or not candidate_id:
            continue

        cleaned.append((
            batch_id,
            req_id,
            candidate_id,
            safe_str(r[2]),
            safe_str(r[3]),
            safe_date(r[4]),
            safe_date(r[5]),
            safe_int(r[6]),
            safe_str(r[7]),
            safe_decimal(r[8], 9999999999999999),
            safe_decimal(r[9], 9999999999999999),
            safe_decimal(r[10], 9999999999999999),
            safe_decimal(r[11], 999.99),
            safe_decimal(r[12], 999.99),
            safe_decimal(r[13], 999.99),
            safe_decimal(r[14], 999.99),
            safe_decimal(r[15], 999.99),
            safe_bit(r[16]),
            safe_str(r[17]),
            safe_str(r[18]),
            safe_str(r[19]),
            safe_str(r[20])
        ))

    execute_rows(cursor, insert_sql, cleaned, "silver.recruitment")

# ============================================================
# 2. EMPLOYEE MASTER
# ============================================================

def load_silver_employee_master(cursor, batch_id):

    print("\n-> Loading silver.employee_master")

    cursor.execute("DELETE FROM silver.employee_master")

    cursor.execute("""
        SELECT
            Employee_ID,
            Candidate_ID,
            Hire_Date,
            Department,
            Role,
            Base_Salary,
            Manager_ID,
            Manager_Effect,
            Is_Bad_Manager,
            Is_Biased_Manager,
            Gender,
            Ethnicity,
            Age_Band,
            Education_Level,
            Skill_Score,
            Culture_Score,
            Potential_Score,
            LQI
        FROM bronze.employee_master
    """)

    rows = cursor.fetchall()

    insert_sql = """
        INSERT INTO silver.employee_master (
            silver_batch_id,
            Employee_ID,
            Candidate_ID,
            Hire_Date,
            Department,
            Role,
            Base_Salary,
            Manager_ID,
            Manager_Effect,
            Is_Bad_Manager,
            Is_Biased_Manager,
            Gender,
            Ethnicity,
            Age_Band,
            Education_Level,
            Skill_Score,
            Culture_Score,
            Potential_Score,
            LQI
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    """

    cleaned = []

    for r in rows:

        employee_id = safe_str(r[0])

        if not employee_id:
            continue

        cleaned.append((
            batch_id,
            employee_id,
            safe_str(r[1]),
            safe_date(r[2]),
            safe_str(r[3]),
            safe_str(r[4]),
            safe_decimal(r[5], 9999999999999999),
            safe_str(r[6]),
            safe_decimal(r[7], 999.99),
            safe_bit(r[8]),
            safe_bit(r[9]),
            safe_str(r[10]),
            safe_str(r[11]),
            safe_str(r[12]),
            safe_str(r[13]),
            safe_decimal(r[14], 999.99),
            safe_decimal(r[15], 999.99),
            safe_decimal(r[16], 999.99),
            safe_decimal(r[17], 999.99)
        ))

    execute_rows(cursor, insert_sql, cleaned, "silver.employee_master")

# ============================================================
# 3. PERFORMANCE TIMESERIES
# ============================================================

def load_silver_performance_timeseries(cursor, batch_id):

    print("\n-> Loading silver.performance_timeseries")

    cursor.execute("DELETE FROM silver.performance_timeseries")

    cursor.execute("""
        SELECT
            Employee_ID,
            Quarter_Label,
            Quarter_Number,
            Quarter_Date,
            Tenure_Quarters,
            KPI_Achievement,
            Quality_of_Work,
            Skill_Acquisition_Score
        FROM bronze.performance_timeseries
    """)

    rows = cursor.fetchall()

    insert_sql = """
        INSERT INTO silver.performance_timeseries (
            silver_batch_id,
            Employee_ID,
            Quarter_Label,
            Quarter_Number,
            Quarter_Date,
            Tenure_Quarters,
            KPI_Achievement,
            Quality_of_Work,
            Skill_Acquisition_Score
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    """

    cleaned = []

    for r in rows:

        employee_id = safe_str(r[0])

        if not employee_id:
            continue

        cleaned.append((
            batch_id,
            employee_id,
            safe_str(r[1]),
            safe_int(r[2]),
            safe_date(r[3]),
            safe_int(r[4]),
            safe_decimal(r[5], 999.99),
            safe_decimal(r[6], 999.99),
            safe_decimal(r[7], 999.99)
        ))

    execute_rows(cursor, insert_sql, cleaned, "silver.performance_timeseries")

# ============================================================
# 4. LIFECYCLE RETENTION
# ============================================================

def load_silver_lifecycle_retention(cursor, batch_id):

    print("\n-> Loading silver.lifecycle_retention")

    cursor.execute("DELETE FROM silver.lifecycle_retention")

    cursor.execute("""
        SELECT
            Employee_ID,
            Employment_Status,
            Hire_Date,
            Termination_Date,
            Total_Tenure_Months,
            Comp_vs_Market,
            Final_Salary,
            Avg_KPI_Career,
            Promotion_Count,
            Last_Promotion_Date,
            Exit_Reason,
            Attrition_Risk_Score
        FROM bronze.lifecycle_retention
    """)

    rows = cursor.fetchall()

    insert_sql = """
        INSERT INTO silver.lifecycle_retention (
            silver_batch_id,
            Employee_ID,
            Employment_Status,
            Hire_Date,
            Termination_Date,
            Total_Tenure_Months,
            Comp_vs_Market,
            Final_Salary,
            Avg_KPI_Career,
            Promotion_Count,
            Last_Promotion_Date,
            Exit_Reason,
            Attrition_Risk_Score
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    """

    cleaned = []

    for r in rows:

        employee_id = safe_str(r[0])

        if not employee_id:
            continue

        cleaned.append((
            batch_id,
            employee_id,
            safe_str(r[1]),
            safe_date(r[2]),
            safe_date(r[3]),
            safe_decimal(r[4], 9999.99),
            safe_decimal(r[5], 999.99),
            safe_decimal(r[6], 9999999999999999),
            safe_decimal(r[7], 999.99),
            safe_int(r[8]),
            safe_date(r[9]),
            safe_str(r[10]),
            safe_decimal(r[11], 999.99)
        ))

    execute_rows(cursor, insert_sql, cleaned, "silver.lifecycle_retention")

# ============================================================
# 5. MONTHLY PULSE TIMESERIES
# ============================================================

def load_silver_monthly_pulse_timeseries(cursor, batch_id):

    print("\n-> Loading silver.monthly_pulse_timeseries")

    cursor.execute("DELETE FROM silver.monthly_pulse_timeseries")

    cursor.execute("""
        SELECT
            Employee_ID,
            Year_Month,
            Pulse_Date,
            Month_Number,
            Monthly_Pulse_Score,
            Culture_Band
        FROM bronze.monthly_pulse_timeseries
    """)

    rows = cursor.fetchall()

    insert_sql = """
        INSERT INTO silver.monthly_pulse_timeseries (
            silver_batch_id,
            Employee_ID,
            Year_Month,
            Pulse_Date,
            Month_Number,
            Monthly_Pulse_Score,
            Culture_Band
        )
        VALUES (?, ?, ?, ?, ?, ?, ?)
    """

    cleaned = []

    for r in rows:

        employee_id = safe_str(r[0])

        if not employee_id:
            continue

        cleaned.append((
            batch_id,
            employee_id,
            safe_str(r[1]),
            safe_date(r[2]),
            safe_int(r[3]),
            safe_decimal(r[4], 999.99),
            safe_str(r[5])
        ))

    execute_rows(cursor, insert_sql, cleaned, "silver.monthly_pulse_timeseries")

# ============================================================
# MAIN
# ============================================================

def main():

    start_time = datetime.now()

    batch_id = new_batch_id()

    print("=" * 80)
    print("STARTING SILVER LAYER PIPELINE")
    print(f"BATCH ID : {batch_id}")
    print("=" * 80)

    try:

        with get_sql_connection() as conn:

            with conn.cursor() as cursor:

                load_silver_recruitment(cursor, batch_id)
                conn.commit()

                load_silver_employee_master(cursor, batch_id)
                conn.commit()

                load_silver_performance_timeseries(cursor, batch_id)
                conn.commit()

                load_silver_lifecycle_retention(cursor, batch_id)
                conn.commit()

                load_silver_monthly_pulse_timeseries(cursor, batch_id)
                conn.commit()

    except Exception as e:

        print("\n!!! PIPELINE FAILED !!!")
        print(e)

        raise

    duration = datetime.now() - start_time

    print("\n" + "=" * 80)
    print("SILVER LAYER LOAD COMPLETE")
    print(f"TOTAL DURATION : {duration}")
    print("=" * 80)

# ============================================================

if __name__ == "__main__":
    main()