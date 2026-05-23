import psycopg2
import os

os.environ["PGCLIENTENCODING"] = "latin1"

db_name = "ludisist"
user = "ludisist_user"
password = "dev123"
host = "127.0.0.1"
port = "5432"

print(f"Checking tables in {db_name}...")

try:
    conn = psycopg2.connect(
        dbname=db_name,
        user=user,
        password=password,
        host=host,
        port=port,
        client_encoding="latin1"
    )
    cur = conn.cursor()
    cur.execute("""
        SELECT table_name 
        FROM information_schema.tables 
        WHERE table_schema = 'public'
    """)
    tables = cur.fetchall()
    print("Tables found:", [t[0] for t in tables])
    
    # Check if admin user exists if users table found
    if "users" in [t[0] for t in tables]:
        cur.execute("SELECT username, email, role FROM users")
        users = cur.fetchall()
        print("Users found:", users)
        
    conn.close()
except Exception as e:
    print(f"FAILED: {e}")
