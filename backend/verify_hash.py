import sys
import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from passlib.context import CryptContext

# Force utf-8 output
sys.stdout.reconfigure(encoding='utf-8')

load_dotenv()

# Setup password context (same as security.py)
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

url = os.getenv("DATABASE_URL")

try:
    engine = create_engine(url)
    with engine.connect() as connection:
        result = connection.execute(text("SELECT password FROM users WHERE username = 'admin'"))
        user = result.fetchone()
        
        if user:
            stored_hash = user[0]
            print(f"Stored Hash: {stored_hash}")
            
            # Verify
            is_valid = pwd_context.verify("admin123", stored_hash)
            
            if is_valid:
                print("\n✅ SUCCESS: Password 'admin123' matches the stored hash.")
            else:
                print("\n❌ FAILURE: Password 'admin123' DOES NOT match the stored hash.")
        else:
            print("\n❌ User 'admin' not found.")
            
except Exception as e:
    print(f"Error: {e}")
