"""
================================================================================
SCRIPT : load_gold_layer_views.py
PURPOSE: Deploys Gold Layer Views for Hire-to-Retire DWH.
         The Gold layer is implemented as SQL Views (Star Schema).
================================================================================
"""

import os
import sys
from datetime import datetime

from RunSQLScript import execute_sql_file

# ============================================================
# CONFIG
# ============================================================

SQL_FILE_PATH = r"C:\Users\Legion\OneDrive\Desktop\Hire_to_RetireSQL\Hire_To_Retire_GoldLayer.sql"

# ============================================================
# MAIN EXECUTION
# ============================================================

def execute_gold_views_load():

    start_time = datetime.now()

    print("=" * 70)
    print("        STARTING GOLD VIEW LAYER DEPLOYMENT")
    print("=" * 70)

    try:

        # ----------------------------------------------------
        # STEP 1: Validate SQL File
        # ----------------------------------------------------
        print("\n[1/5] Checking SQL script path...")

        if not os.path.exists(SQL_FILE_PATH):
            raise FileNotFoundError(
                f"SQL file not found:\n{SQL_FILE_PATH}"
            )

        print(f"      SQL file found.")
        print(f"      Path: {SQL_FILE_PATH}")

        # ----------------------------------------------------
        # STEP 2: Resolve Database
        # ----------------------------------------------------
        print("\n[2/5] Resolving target database...")

        database_name = os.getenv(
            "SQLSERVER_DATABASE",
            "Hire_to_retire_DWH"
        )

        print(f"      Target Database: {database_name}")

        # ----------------------------------------------------
        # STEP 3: Start Deployment

        
        # ----------------------------------------------------
        print("\n[3/5] Starting Gold View deployment...")

        print("      Deploying views:")
        print("         - gold.dim_date")
        print("         - gold.dim_employee")
        print("         - gold.dim_candidate")
        print("         - gold.dim_sourcing")
        print("         - gold.dim_exit_reason")
        print("         - gold.dim_job")
        print("         - gold.fact_recruitment")
        print("         - gold.employee_performance")
        print("         - gold.fact_retention")

        # ----------------------------------------------------
        # STEP 4: Execute SQL Script
        # ----------------------------------------------------
        print("\n[4/5] Executing SQL script...")

        execute_sql_file(
            SQL_FILE_PATH,
            database=database_name
        )

        print("      SQL execution completed successfully.")

        # ----------------------------------------------------
        # STEP 5: Finish
        # ----------------------------------------------------
        duration = datetime.now() - start_time

        print("\n[5/5] Finalizing deployment...")

        print("\n" + "=" * 70)
        print("        GOLD VIEW LAYER DEPLOYMENT SUCCESSFUL")
        print("=" * 70)

        print(f"Deployment Time : {duration}")
        print(f"Database        : {database_name}")

        print("\nViews Available:")
        print("   ✓ gold.dim_date")
        print("   ✓ gold.dim_employee")
        print("   ✓ gold.dim_candidate")
        print("   ✓ gold.dim_sourcing")
        print("   ✓ gold.dim_exit_reason")
        print("   ✓ gold.dim_job")
        print("   ✓ gold.fact_recruitment")
        print("   ✓ gold.employee_performance")
        print("   ✓ gold.fact_retention")

        print("=" * 70)

    except Exception as exc:

        print("\n" + "=" * 70)
        print("        GOLD VIEW DEPLOYMENT FAILED")
        print("=" * 70)

        print(f"\nError Type : {type(exc).__name__}")
        print(f"Error      : {exc}")

        print("\nDeployment stopped.")
        print("=" * 70)

        sys.exit(1)


if __name__ == "__main__":
    execute_gold_views_load()