import os
import uuid
import pandas as pd
import hashlib
from datetime import datetime
# This assumes your connection code is in a file named SQLServerConnection.py
from SQLServerConnection import get_sql_connection

# ==========================================================
# CONFIGURATION
# ==========================================================
TABLES_TO_LOAD = [
    {
        "name": "recruitment",
        "sheet_name": "Recruitment",
        "columns": [
            "Req_ID", "Candidate_ID", "Employee_ID", "Pipeline_Status", 
            "Vacancy_Start_Date", "Hire_Date", "Days_to_Fill", "Sourcing_Channel", 
            "Sourcing_Cost", "Cost_of_Vacancy", "Total_Acquisition_Cost", 
            "Skill_Score", "Culture_Score", "Potential_Score", "LQI", 
            "True_LQI", "Bias_Flag", "Gender", "Ethnicity", "Age_Band", "Education_Level"
        ]
    },
    {
        "name": "employee_master",
        "sheet_name": "Employee_Master",
        "columns": [
            "Employee_ID", "Candidate_ID", "Hire_Date", "Department", "Role", 
            "Base_Salary", "Manager_ID", "Manager_Effect", "Is_Bad_Manager", 
            "Is_Biased_Manager", "Gender", "Ethnicity", "Age_Band", 
            "Education_Level", "Skill_Score", "Culture_Score", "Potential_Score", "LQI"
        ]
    },
    {
        "name": "performance_timeseries",
        "sheet_name": "Performance_Timeseries",
        "columns": [
            "Employee_ID", "Quarter_Label", "Quarter_Number", "Quarter_Date", 
            "Tenure_Quarters", "KPI_Achievement", "Quality_of_Work", "Skill_Acquisition_Score"
        ]
    },
    {
        "name": "lifecycle_retention",
        "sheet_name": "Lifecycle_Retention",
        "columns": [
            "Employee_ID", "Employment_Status", "Hire_Date", "Termination_Date", 
            "Total_Tenure_Months", "Comp_vs_Market", "Final_Salary", "Avg_KPI_Career", 
            "Promotion_Count", "Last_Promotion_Date", "Exit_Reason", "Attrition_Risk_Score"
        ]
    },
    {
        "name": "monthly_pulse_timeseries",
        "sheet_name": "Monthly_Pulse_Timeseries",
        "columns": [
            "Employee_ID", "Year_Month", "Pulse_Date", "Month_Number", 
            "Monthly_Pulse_Score", "Culture_Band"
        ]
    }
]

METADATA_COLS = ["batch_id", "source_file", "loaded_at", "row_hash"]

# ==========================================================
# UTILITIES
# ==========================================================
def generate_row_hash(row_values):
    """Creates a SHA256 hash of the row content for the row_hash column."""
    row_string = "".join(str(v) for v in row_values)
    return hashlib.sha256(row_string.encode()).digest()

# ==========================================================
# MAIN EXECUTION
# ==========================================================
def run_staging_load():
    # Folder containing your Excel files
    FOLDER_PATH = r"C:\Users\Legion\OneDrive\Desktop\hire to retire\hire_to_retire_analytics"
    batch_id = str(uuid.uuid4())
    loaded_at = datetime.now()
    
    print(f"--- Starting Staging Load | Batch: {batch_id} ---")

    try:
        # Use your custom context manager for the connection
        with get_sql_connection() as conn:
            cursor = conn.cursor()

            for file_name in os.listdir(FOLDER_PATH):
                if not file_name.endswith(('.xlsx', '.xls')):
                    continue

                file_path = os.path.join(FOLDER_PATH, file_name)
                print(f"Processing File: {file_name}")
                
                excel_file = pd.ExcelFile(file_path)

                for table in TABLES_TO_LOAD:
                    if table["sheet_name"] in excel_file.sheet_names:
                        # Read as string to match VARCHAR(255) staging
                        df = pd.read_excel(file_path, sheet_name=table["sheet_name"], dtype=str)
                        df = df.fillna('')

                        rows_to_upload = []
                        for _, row in df.iterrows():
                            data_values = [row.get(col, '') for col in table["columns"]]
                            row_hash = generate_row_hash(data_values)
                            metadata_values = [batch_id, file_name, loaded_at, row_hash]
                            
                            rows_to_upload.append(data_values + metadata_values)

                        if rows_to_upload:
                            all_target_cols = table["columns"] + METADATA_COLS
                            col_names_sql = ", ".join([f"[{c}]" for c in all_target_cols])
                            placeholders = ", ".join(["?"] * len(all_target_cols))
                            
                            insert_sql = f"INSERT INTO staging.{table['name']} ({col_names_sql}) VALUES ({placeholders})"

                            # Bulk load performance boost
                            cursor.fast_executemany = True
                            cursor.executemany(insert_sql, rows_to_upload)
                            print(f"   Successfully loaded {len(rows_to_upload)} rows into staging.{table['name']}")

            # Commit the transaction after all files/tables are processed
            conn.commit()
            print("--- Staging Load Complete ---")

    except Exception as e:
        print(f"!!! Error Occurred: {e}")
        # Note: The context manager doesn't handle rollbacks automatically 
        # unless specifically coded to, but here we catch the error before commit.

if __name__ == "__main__":
    run_staging_load()