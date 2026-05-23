import os
from dotenv import load_dotenv

load_dotenv()

class Settings:
    SECRET_KEY: str = os.getenv("SECRET_KEY", "supersecretkey")
    ALGORITHM: str = os.getenv("ALGORITHM", "HS256")
    ACCESS_TOKEN_EXPIRE_MINUTES: int = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", 60))
    BGG_API_TOKEN: str = os.getenv("BGG_API_TOKEN", "")
    AI_PROVIDER: str = os.getenv("AI_PROVIDER", "ollama")
    AI_MODEL: str = os.getenv("AI_MODEL", "gemma4")
    OLLAMA_BASE_URL: str = os.getenv("OLLAMA_BASE_URL", "http://localhost:11434")

settings = Settings()
