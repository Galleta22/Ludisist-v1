import os
from dotenv import load_dotenv
from sqlalchemy import create_engine
import sys

# Force encoding to utf-8 for console output
sys.stdout.reconfigure(encoding='utf-8')

load_dotenv()

url = os.getenv("DATABASE_URL")
print(f"Loaded DATABASE_URL: {url!r}")
if url:
    print(f"URL length: {len(url)}")
    print(f"URL types: {[type(c) for c in url]}")
    
try:
    engine = create_engine(url)
    connection = engine.connect()
    print("Connection successful!")
    connection.close()
except Exception as e:
    print(f"Connection failed: {e}")
    import traceback
    traceback.print_exc()
