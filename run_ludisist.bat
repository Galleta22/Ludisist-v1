@echo off
echo Iniciando Ludisist...

:: Iniciar Backend
start "Ludisist Backend" cmd /k "cd backend && venv\Scripts\activate && uvicorn app.main:app --reload --host 127.0.0.1 --port 8000"

:: Iniciar Frontend
start "Ludisist Frontend" cmd /k "cd frontend && npm start"

echo Servidores iniciando en ventanas separadas...
pause
