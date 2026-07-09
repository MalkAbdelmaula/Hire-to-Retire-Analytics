import subprocess
import sys
from pathlib import Path

# Define the exact order of your pipeline execution
PIPELINE_ORDER = [
    "master_load_staging.py",  # 1. Bring raw data into Staging
    "Load_Bronze.py",          # 2. Structure/Store raw history in Bronze
    "Load_Silver.py",          # 3. Clean and transform data into Silver
    "run_silver.py",           # 4. Process Silver transformations/views
    "Load_Gold.py",            # 5. Aggregate and format into business Gold tables
    "run_gold.py"              # 6. Finalize Gold execution/reporting layers
]

def run_script(script_name):
    """Executes a python script using the current python environment."""
    script_path = Path(__file__).parent / script_name
    
    if not script_path.exists():
        print(f"\n ERROR: Script '{script_name}' not found at {script_path.resolve()}")
        sys.exit(1)
        
    print(f"\n [STARTING] Running: {script_name}...")
    
    # Run the script and wait for it to finish. 
    # sys.executable ensures it uses your 'depi' virtual environment automatically.
    result = subprocess.run([sys.executable, str(script_path)])
    
    if result.returncode == 0:
        print(f" [SUCCESS] Finished: {script_name}")
    else:
        print(f" [FAILED] '{script_name}' exited with an error code ({result.returncode}).")
        print("Stopping pipeline execution to prevent corrupt data flow.")
        sys.exit(result.returncode)

def main():
    print("=========================================")
    print("STARTING HIRE-TO-RETIRE DATA PIPELINE")
    print("=========================================")
    
    for script in PIPELINE_ORDER:
        run_script(script)
        
    print("\n=========================================")
    print(" PIPELINE COMPLETED SUCCESSFULLY!")
    print("=========================================")

if __name__ == "__main__":
    main()