import os
import sys

from RunSQLScript import execute_sql_file


SQL_FILE_PATH = r"C:\Users\Legion\OneDrive\Desktop\Hire_to_RetireSQL\Hire_To_Retire_SilverLayer.sql"


def execute_silver_load():
    print("--- Starting Silver Layer Load ---")

    try:
        execute_sql_file(
            SQL_FILE_PATH,
            database=os.getenv("SQLSERVER_DATABASE", "Hire_to_retire_DWH")
        )

        print("--- Silver Layer Load Completed Successfully ---")

    except Exception as exc:
        print(f"Silver layer load failed: {exc}")
        sys.exit(1)


if __name__ == "__main__":
    execute_silver_load()