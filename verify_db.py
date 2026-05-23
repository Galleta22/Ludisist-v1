"""Verify DB state."""
from dotenv import load_dotenv
load_dotenv()
import os
from sqlalchemy import create_engine, text, inspect

url = os.getenv("DATABASE_URL")
engine = create_engine(url)

with engine.connect() as conn:
    insp = inspect(engine)

    print("=== game_rules columns ===")
    cols = insp.get_columns("game_rules")
    for c in cols:
        default = c.get("default", "")
        nullable = c.get("nullable", True)
        print(f"  {c['name']:25s} {str(c['type']):30s} nullable={nullable}  default={default}")

    count = conn.execute(text("SELECT COUNT(*) FROM game_rules")).scalar()
    print(f"\nExisting rules: {count}")
    if count > 0:
        rows = conn.execute(text("SELECT id, is_official, source, added_by_id FROM game_rules LIMIT 3")).fetchall()
        for r in rows:
            print(f"  is_official={r[1]}, source={r[2]}, added_by={r[3]}")

    print(f"\n=== All tables ({len(insp.get_table_names())}) ===")
    for t in insp.get_table_names():
        print(f"  {t}")
