from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.api import deps
from app.core import security
from app.models import User
from app.schemas.user import LoginRequest
from app.api.routers.audit import log_action

router = APIRouter()

@router.post("/login")
def login(request: LoginRequest, db: Session = Depends(deps.get_db)):
    user = db.query(User).filter(User.username == request.username).first()
    if not user or not security.verify_password(request.password, user.password):
        # Log failed login attempt
        log_action(db, None, "LOGIN_FAILED", "User", None, request.username, {
            "reason": "Invalid credentials"
        })
        raise HTTPException(status_code=401, detail="Usuario o contraseña incorrectos")

    if not user.is_active:
        log_action(db, user, "LOGIN_FAILED", "User", user.id, user.username, {
            "reason": "Account inactive"
        })
        raise HTTPException(status_code=403, detail="Cuenta desactivada. Contacte al administrador.")
    
    access_token = security.create_access_token(data={
        "sub": user.username,
        "user_id": str(user.id),
        "role": user.role,
        "email": user.email
    })
    
    # Log successful login
    log_action(db, user, "LOGIN", "User", user.id, user.username, {
        "role": user.role
    })
    
    return {"access_token": access_token, "token_type": "bearer"}

