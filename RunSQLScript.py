import argparse

import re

from pathlib import Path

# This imports the context manager we just built together

from SQLServerConnection import get_sql_connection



# SQL Server doesn't understand the word "GO" via Python/ODBC. 

# This pattern finds "GO" so we can split the file into parts SQL can handle.

GO_PATTERN = re.compile(r"^\s*GO(?:\s+\d+)?\s*(?:--.*)?$", re.IGNORECASE)



def split_sql_batches(sql_text):

    """Splits a SQL script into individual batches based on the 'GO' keyword."""

    batches = []

    current = []



    for line in sql_text.splitlines():

        if GO_PATTERN.match(line):

            batch = "\n".join(current).strip()

            if batch:

                batches.append(batch)

            current = []

        else:

            current.append(line)



    batch = "\n".join(current).strip()

    if batch:

        batches.append(batch)

    return batches



def execute_sql_file(file_path, database=None, autocommit=True):

    """Reads a .sql file and executes it batch by batch."""

    path = Path(file_path)

    if not path.exists():

        print(f"Error: SQL file not found at {path}")

        return



    print(f"Reading script: {path.name}...")

    batches = split_sql_batches(path.read_text(encoding="utf-8"))



    # Using our custom connection manager

    try:

        with get_sql_connection(database=database, autocommit=autocommit) as conn:

            cursor = conn.cursor()

            for i, batch in enumerate(batches, 1):

                print(f"Executing batch {i}...")

                cursor.execute(batch)

                # This ensures we clear any results before moving to the next batch

                while cursor.nextset():

                    pass

            print(f"Successfully executed {len(batches)} batches from {path.name}")

    except Exception as e:

        print(f"Failed to execute SQL script: {e}")



def main():

    parser = argparse.ArgumentParser(description="Run SQL Server scripts (supports 'GO').")

    parser.add_argument("script", help="Path to your .sql file")

    parser.add_argument("--db", default=None, help="Optional: Database name override")

    args = parser.parse_args()



    execute_sql_file(args.script, database=args.db)



if __name__ == "__main__":

    main()



