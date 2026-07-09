import os
import pyodbc
from dotenv import load_dotenv
from contextlib import contextmanager

# Load environment variables from a .env file
load_dotenv()

def build_connection_string(database=None):
    """
    Constructs the ODBC connection string for the Hire-to-Retire Data Warehouse.
    """
    driver = os.getenv("SQL_DRIVER", "ODBC Driver 17 for SQL Server")
    server = os.getenv("SQL_SERVER", "localhost")
    db_name = database or os.getenv("SQL_DATABASE", "Hire_to_retire_DWH")
    user = os.getenv("SQL_USER")
    password = os.getenv("SQL_PASSWORD")
    
    encrypt = os.getenv("SQL_ENCRYPT", "no") 
    trust_cert = os.getenv("SQL_TRUST_CERT", "yes")

    if user and password:
        auth_string = f"UID={user};PWD={password};"
    else:
        auth_string = "Trusted_Connection=yes;"

    return (
        f"DRIVER={{{driver}}};"
        f"SERVER={server};"
        f"DATABASE={db_name};"
        f"{auth_string}"
        f"Encrypt={encrypt};"
        f"TrustServerCertificate={trust_cert};"
        "Connection Timeout=30;"
    )

@contextmanager
def get_sql_connection(database=None, autocommit=False):
    """
    Context manager to handle SQL Server connection lifecycle.
    """
    connection_string = build_connection_string(database=database)
    conn = pyodbc.connect(connection_string, autocommit=autocommit)
    try:
        yield conn
    finally:
        conn.close()

# --- THIS PART MUST BE AT THE BOTTOM AND NOT INDENTED ---
if __name__ == "__main__":
    try:
        with get_sql_connection() as conn:
            print("Success! Connected to the database.")
    except Exception as e:
        print(f"Connection failed: {e}")