import requests
import sys

BASE_URL = "http://127.0.0.1:8000"

def revert_username():
    print("Logging in...")
    try:
        resp = requests.post(f"{BASE_URL}/login", json={
            "username": "admin_updated", # Changed in previous step
            "password": "admin123" 
        })
        if resp.status_code != 200:
            print(f"Login failed: {resp.text}")
            return
            
        token = resp.json()["access_token"]
        headers = {"Authorization": f"Bearer {token}"}
        
        # Get ID (it's the current user)
        # Hack: list users and find admin_updated
        resp = requests.get(f"{BASE_URL}/users/", headers=headers)
        users = resp.json()
        target = next((u for u in users if u["username"] == "admin_updated"), None)
        
        if target:
            print(f"Reverting username for {target['id']}...")
            payload = {"username": "admin"}
            resp = requests.put(f"{BASE_URL}/users/{target['id']}", json=payload, headers=headers)
            print(f"Status: {resp.status_code}")
        
    except Exception as e:
        print(f"EXCEPTION: {e}")

if __name__ == "__main__":
    revert_username()
