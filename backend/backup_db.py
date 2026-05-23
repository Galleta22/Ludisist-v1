import os
import subprocess
import glob
import sys

# Configuration
DB_NAME = "ludisist"
DB_USER = "ludisist_user"
DB_PASS = "dev123"
DB_HOST = "127.0.0.1"
OUTPUT_FILE = "ludisist_backup_full.sql"

def find_pg_dump():
    # Common paths for PostgreSQL on Windows
    # Checks versions 13 to 18
    search_paths = [
        r"C:\Program Files\PostgreSQL\*\bin\pg_dump.exe",
        r"C:\Program Files (x86)\PostgreSQL\*\bin\pg_dump.exe"
    ]
    
    print("🔍 Searching for pg_dump.exe...")
    for pattern in search_paths:
        matches = glob.glob(pattern)
        if matches:
            # Sort to take the highest version found
            matches.sort(reverse=True)
            print(f"✅ Found: {matches[0]}")
            return matches[0]
            
    # Try system PATH
    try:
        subprocess.run(["pg_dump", "--version"], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        print("✅ Found pg_dump in system path")
        return "pg_dump"
    except FileNotFoundError:
        pass

    return None

def backup_database():
    pg_dump_path = find_pg_dump()
    
    if not pg_dump_path:
        print("❌ Error: Could not find pg_dump.exe. Is PostgreSQL installed?")
        print("Please ensure PostgreSQL is installed in C:\\Program Files\\PostgreSQL\\")
        input("Press Enter to exit...")
        return

    print(f"🚀 Starting backup of '{DB_NAME}'...")
    
    # Set password in environment to avoid prompt
    env = os.environ.copy()
    env["PGPASSWORD"] = DB_PASS

    command = [
        pg_dump_path,
        "-h", DB_HOST,
        "-U", DB_USER,
        "-d", DB_NAME,
        "-f", OUTPUT_FILE
          # "--clean", "--if-exists" # Optional: add clean to drop tables before creating
    ]
    
    try:
        # Run command
        process = subprocess.run(command, env=env, capture_output=True, text=True)
        
        if process.returncode == 0:
            # Check if file exists and has size
            if os.path.exists(OUTPUT_FILE) and os.path.getsize(OUTPUT_FILE) > 0:
                size_kb = os.path.getsize(OUTPUT_FILE) / 1024
                print(f"\n✅ SUCCESS! Backup created: {OUTPUT_FILE}")
                print(f"📊 Size: {size_kb:.2f} KB")
                print("\n👉 Move this file to your new PC and refer to COMO_MIGRAR.md")
            else:
                print("\n⚠️ Warning: Process finished but output file is empty.")
                print("Likely authentication failed or database is empty.")
        else:
            print("\n❌ Backup FAILED.")
            print("Error output:")
            print(process.stderr)

    except Exception as e:
        print(f"\n❌ An unexpected error occurred: {e}")

if __name__ == "__main__":
    backup_database()
    print("\nDone.")
