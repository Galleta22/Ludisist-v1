# Guía de Ejecución del Proyecto - Ludisist

Esta guía detalla los pasos necesarios para configurar y ejecutar tanto el backend (FastAPI) como el frontend (React) del sistema Ludisist.

## Requisitos Previos

Asegúrate de tener instalado lo siguiente en tu sistema:

*   **Python 3.8+**: [Descargar Python](https://www.python.org/downloads/)
*   **Node.js y npm**: [Descargar Node.js](https://nodejs.org/)
*   **PostgreSQL**: [Descargar PostgreSQL](https://www.postgresql.org/download/)

## 1. Configuración de la Base de Datos

1.  Abre pgAdmin o tu herramienta de base de datos preferida.
2.  Crea una base de datos llamada `ludisist`.
3.  Asegúrate de que tus credenciales coincidan con las configuradas en el backend.
    *   Por defecto, el archivo `backend/app/database/session.py` espera:
        *   **Usuario**: `usuario`
        *   **Contraseña**: `password`
        *   **Host**: `localhost`
        *   **Puerto**: `5432`
        *   **DB**: `ludisist`
    *   Si tus credenciales son diferentes, puedes modificar la URL de conexión en ese archivo o crear un archivo `.env` en la carpeta `backend` (recomendado).

## 2. Configuración y Ejecución del Backend

1.  Abrir una terminal en la carpeta raíz del proyecto (`.../ludisist`).
2.  Navegar a la carpeta del backend:
    ```bash
    cd backend
    ```
3.  (Opcional pero recomendado) Crear y activar un entorno virtual:
    ```bash
    # Windows
    python -m venv venv
    .\venv\Scripts\activate
    ```
4.  Instalar las dependencias:
    ```bash
    pip install -r requirements.txt
    ```
5.  Inicializar la base de datos (esto creará las tablas):
    *   Puedes ejecutar el script de inserción de ejemplo que también conecta creando tablas si no existen:
    ```bash
    python insert_sample.py
    ```
    *   O si tienes scripts de migración con Alembic:
    ```bash
    alembic upgrade head
    ```
6.  Iniciar el servidor:
    ```bash
    uvicorn app.main:app --reload
    ```
    *   El servidor iniciará en `http://127.0.0.1:8000`.
    *   Puedes ver la documentación de la API en `http://127.0.0.1:8000/docs`.

## 3. Configuración y Ejecución del Frontend

1.  Abrir **otra** terminal en la carpeta raíz del proyecto (`.../ludisist`).
2.  Navegar a la carpeta del frontend:
    ```bash
    cd frontend
    ```
3.  Instalar las dependencias de Node:
    ```bash
    npm install
    ```
4.  Iniciar el servidor de desarrollo:
    ```bash
    npm start
    ```
    *   Esto abrirá automáticamente `http://localhost:3000` en tu navegador.

## Resumen de Comandos

**Terminal 1 (Backend):**
```bash
cd backend
.\venv\Scripts\activate
uvicorn app.main:app --reload
```

**Terminal 2 (Frontend):**
```bash
cd frontend
npm start
```
