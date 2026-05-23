from fastapi.testclient import TestClient
from app.main import app
import sys

# Force utf-8 output so we don't crash on emoji or weird chars
sys.stdout.reconfigure(encoding='utf-8')

client = TestClient(app)

print("Attempting login via TestClient...")
try:
    response = client.post("/login", json={"username": "admin", "password": "admin123"})
    print(f"Status: {response.status_code}")
    print(f"Response: {response.text}")
except Exception as e:
    print("Exception captured during request:")
    import traceback
    traceback.print_exc()
