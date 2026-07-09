import pyodbc
from SQLServerConnection import get_sql_connection

# ==========================================================
# CONFIGURATION
# ==========================================================
# List of tables to move from the staging schema to the bronze schema
TABLES_TO_MOVE = [
    "recruitment",
    "employee_master",
    "performance_timeseries",
    "lifecycle_retention",
    "monthly_pulse_timeseries"
]

def run_bronze_load():
    print("--- Starting Bronze Layer Load (Staging -> Bronze) ---")

    try:
        with get_sql_connection() as conn:
            cursor = conn.cursor()

            for table in TABLES_TO_MOVE:
                print(f"Moving data for table: {table}...")

                # 1. Inspect the staging table to get all available columns
                cursor.execute(f"SELECT TOP 0 * FROM staging.{table}")
                
                # Exclude 'row_hash' because it isn't in your Bronze SQL definition
                staging_cols = [column[0] for column in cursor.description if column[0] != 'row_hash']
                
                # 2. Map Staging column names to the Bronze column names
                # Key = Staging Name, Value = Bronze Name
                mapping = {
                    "batch_id": "load_batch_id",
                    "source_file": "source_file_name",
                    "loaded_at": "loaded_at"
                }

                # Create the target column list for Bronze
                bronze_target_cols = [mapping.get(col, col) for col in staging_cols]
                
                # 3. Build the SQL statement
                # We use a set-based INSERT INTO ... SELECT for maximum speed
                source_cols_str = ", ".join([f"[{c}]" for c in staging_cols])
                target_cols_str = ", ".join([f"[{c}]" for c in bronze_target_cols])

                insert_query = f"""
                    INSERT INTO bronze.{table} ({target_cols_str})
                    SELECT {source_cols_str}
                    FROM staging.{table}
                """

                # 4. Execute the transfer
                cursor.execute(insert_query)
                rows_moved = cursor.rowcount
                
                # Optional: Truncate staging after successful move to keep it clean for next batch
                # cursor.execute(f"TRUNCATE TABLE staging.{table}")
                
                print(f"   Successfully moved {rows_moved} rows to bronze.{table}")

            # Commit the transaction for all tables
            conn.commit()
            print("--- Bronze Layer Load Complete ---")

    except Exception as e:
        print(f"!!! Error during Bronze Load: {e}")

if __name__ == "__main__":
    run_bronze_load()