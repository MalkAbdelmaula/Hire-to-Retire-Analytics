import os
import sys

from RunSQLScript import execute_sql_file


SQL_FILE_PATH = r"C:\Users\Legion\OneDrive\Desktop\Hire_to_RetireSQL\Hire_To_Retire_GoldLayer.sql"


def execute_gold_views_load():
    print("--- Starting Gold View Layer Deployment ---")

    try:
        execute_sql_file(
            SQL_FILE_PATH,
            database=os.getenv("SQLSERVER_DATABASE", "Hire_to_retire_DWH")
        )

        print("--- Gold View Layer Deployment Completed Successfully ---")

    except Exception as exc:
        print(f"Gold view deployment failed: {exc}")
        sys.exit(1)


if __name__ == "__main__":
    execute_gold_views_load()