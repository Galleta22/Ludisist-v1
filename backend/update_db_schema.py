from app.database.session import SessionLocal
from sqlalchemy import text
import sys

def add_column():
    print("Checking database schema...")
    db = SessionLocal()
    try:
        # Check if column exists
        result = db.execute(text("SELECT column_name FROM information_schema.columns WHERE table_name='games' AND column_name='image_url'"))
        if result.fetchone():
            print("Column 'image_url' exists. Checking/Updating type to TEXT...")
            # Force update to TEXT to handle base64
            db.execute(text("ALTER TABLE games ALTER COLUMN image_url TYPE TEXT"))
            db.commit()
            print("SUCCESS: Column type updated to TEXT.")
        else:
            print("Adding column 'image_url' to 'games' table...")
            # Use TEXT type for unlimited length (good for base64)
            db.execute(text("ALTER TABLE games ADD COLUMN image_url TEXT"))
            db.commit()
            print("SUCCESS: Column added.")
            
    except Exception as e:
        print(f"ERROR: {e}")
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    add_column()
