from app.init_db import init_db
import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api.routers import auth, users, games, rules, audit, upload, ai

# Set client encoding to utf8 to avoid issues with specialized characters
os.environ["PGCLIENTENCODING"] = "utf8"

# Create database tables
try:
    init_db()
except Exception as e:
    print(f"Error initializing database: {e}")

app = FastAPI(title="Ludisist API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:3000",
        "http://127.0.0.1:3000",
        "http://localhost:8000",
        "http://127.0.0.1:8000",
        # "http://localhost:3001"  # Add specific origins as needed
        # Nota: en producción, quita "*" y usa orígenes específicos
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router, tags=["Auth"])
app.include_router(users.router, prefix="/users", tags=["Users"])
app.include_router(games.router, prefix="/games", tags=["Games"])
app.include_router(rules.router, prefix="/rules", tags=["Rules"])
app.include_router(audit.router, prefix="/audit-logs", tags=["Audit"])
app.include_router(upload.router, tags=["Upload"])
app.include_router(ai.router, prefix="/ai", tags=["AI"])

@app.get("/")
async def root():
    return {"message": "✅ Ludisist API funcionando!"}
