import requests
import sys

BASE_URL = "http://127.0.0.1:8000"

print(f"Pinging {BASE_URL}...")
try:
    resp = requests.get(BASE_URL, timeout=5)
    print(f"Status: {resp.status_code}")
    print(f"Response: {resp.text}")
except Exception as e:
    print(f"FAILED: {e}")
