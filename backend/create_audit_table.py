import psycopg2
import os

os.environ["PGCLIENTENCODING"] = "latin1"

db_name = "ludisist"
user = "ludisist_user"
password = "dev123"
host = "127.0.0.1"
port = "5432"

print(f"Creating audit_logs table in {db_name}...")

create_table_sql = """
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    timestamp TIMESTAMP WITHOUT TIME ZONE DEFAULT now(),
    user_id UUID REFERENCES users(id),
    username VARCHAR(100),
    action VARCHAR(50) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id VARCHAR(100),
    entity_name VARCHAR(200),
    details JSON DEFAULT '{}',
    ip_address VARCHAR(50)
);

CREATE INDEX IF NOT EXISTS ix_audit_logs_timestamp ON audit_logs (timestamp);
CREATE INDEX IF NOT EXISTS ix_audit_logs_action ON audit_logs (action);
CREATE INDEX IF NOT EXISTS ix_audit_logs_entity_type ON audit_logs (entity_type);
"""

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
    cur.execute(create_table_sql)
    conn.commit()
    print("SUCCESS: audit_logs table created!")
    
    # Verify it exists now
    cur.execute("SELECT table_name FROM information_schema.tables WHERE table_name = 'audit_logs'")
    if cur.fetchone():
        print("VERIFIED: Table exists.")
    
    conn.close()
except Exception as e:
    print(f"FAILED: {e}")
