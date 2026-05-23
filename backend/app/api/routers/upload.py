from fastapi import APIRouter, UploadFile, File, HTTPException
import shutil
import os
import uuid
from typing import Optional

router = APIRouter()

# Define upload directory (relative to backend execution context)
# Assuming backend runs from 'backend/' and we want to save to '../frontend/public/assets'
UPLOAD_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(__file__)))), "frontend", "public", "assets")

@router.post("/upload")
async def upload_image(file: UploadFile = File(...)):
    try:
        # Validate content type
        if not file.content_type.startswith("image/"):
            raise HTTPException(status_code=400, detail="El archivo debe ser una imagen")

        # Create upload directory if it doesn't exist
        os.makedirs(UPLOAD_DIR, exist_ok=True)

        # Generate unique filename to avoid collisions
        file_extension = os.path.splitext(file.filename)[1]
        unique_filename = f"uploaded_{uuid.uuid4()}{file_extension}"
        file_path = os.path.join(UPLOAD_DIR, unique_filename)

        # Save file
        with open(file_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)

        # Return relative URL for frontend
        return {"url": f"/assets/{unique_filename}"}

    except Exception as e:
        print(f"Upload error: {e}")
        raise HTTPException(status_code=500, detail="Error al subir la imagen")
