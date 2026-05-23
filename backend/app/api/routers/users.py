from typing import List
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.api import deps
from app.core import security
from app.models import User
from app.schemas.user import UserCreate, UserUpdate, UserDeactivateRequest
from app.api.routers.audit import log_action

router = APIRouter()

@router.post("/register", response_model=dict)
def register_player(user: UserCreate, db: Session = Depends(deps.get_db)):
    """
    Public endpoint for player registration. Always assigns 'player' role.
    """
    if db.query(User).filter_by(username=user.username).first():
        raise HTTPException(status_code=400, detail="Usuario ya existe")
    if db.query(User).filter_by(email=user.email).first():
        raise HTTPException(status_code=400, detail="Email ya registrado")
    
    # Enforce player role regardless of input
    nuevo = User(
        username=user.username,
        email=user.email,
        password=security.get_password_hash(user.password),
        role="player"
    )
    db.add(nuevo)
    db.commit()
    db.refresh(nuevo)
    return {"id": nuevo.id, "username": nuevo.username, "email": nuevo.email, "role": nuevo.role}

@router.post("/", response_model=dict)
def create_user(user: UserCreate, db: Session = Depends(deps.get_db), current_user: User = Depends(deps.require_role("admin"))):
    """
    Admin-only endpoint to create users with any role.
    """
    if db.query(User).filter_by(username=user.username).first():
        raise HTTPException(status_code=400, detail="Usuario ya existe")
    if db.query(User).filter_by(email=user.email).first():
        raise HTTPException(status_code=400, detail="Email ya registrado")
    
    rol_final = user.role if user.role in ["admin", "player", "facilitador"] else "player"
    nuevo = User(
        username=user.username,
        email=user.email,
        password=security.get_password_hash(user.password),
        role=rol_final
    )
    db.add(nuevo)
    db.commit()
    db.refresh(nuevo)
    return {"id": nuevo.id, "username": nuevo.username, "email": nuevo.email, "role": nuevo.role}

@router.get("/", response_model=list)
def get_users(db: Session = Depends(deps.get_db)):
    db_users = db.query(User).all()
    return [
        {
            "id": user.id,
            "username": user.username,
            "email": user.email,
            "role": user.role,
            "is_active": user.is_active
        }
        for user in db_users
    ]

@router.put("/{user_id}", response_model=dict)
def update_user(user_id: str, update: UserUpdate, db: Session = Depends(deps.get_db), user: User = Depends(deps.require_role("admin"))):
    user_db = db.query(User).filter(User.id == user_id).first()
    if not user_db:
        raise HTTPException(status_code=404, detail="Usuario no encontrado")
    
    update_data = update.dict(exclude_unset=True)
    
    if "password" in update_data:
        password = update_data["password"]
        if password and isinstance(password, str) and len(password) > 0:
            if len(password) <= 72:
                update_data["password"] = security.get_password_hash(password)
            else:
                raise HTTPException(status_code=400, detail="La contraseña es demasiado larga")
        else:
            # If password is empty string, remove it so we don't overwrite with ""
            del update_data["password"]

    # Log Account Status Changes (Admin)
    if "is_active" in update_data:
        new_status = update_data["is_active"]
        old_status = user_db.is_active
        
        # Admin Deactivation
        if old_status is True and new_status is False:
             log_action(db, user, "DEACTIVATE_ACCOUNT", "User", str(user_db.id), f"Deactivated {user_db.username}", {
                 "reason": "Admin action via control panel"
             })
             
        # Admin Reactivation
        elif old_status is False and new_status is True:
             log_action(db, user, "REACTIVATE_ACCOUNT", "User", str(user_db.id), f"Reactivated {user_db.username}", {
                 "reason": "Admin action via control panel"
             })

    for var, value in update_data.items():
        setattr(user_db, var, value)
        
    db.commit()
    db.refresh(user_db)
    return {
        "id": user_db.id,
        "username": user_db.username,
        "email": user_db.email,
        "role": user_db.role,
        "is_active": user_db.is_active
    }

@router.delete("/{user_id}", response_model=dict)
def delete_user(user_id: str, db: Session = Depends(deps.get_db), user: User = Depends(deps.require_role("admin"))):
    user_db = db.query(User).filter(User.id == user_id).first()
    if not user_db:
        raise HTTPException(status_code=404, detail="Usuario no encontrado")
        
    # Log Hard Delete
    log_action(db, user, "DELETE_USER", "User", str(user_db.id), f"Deleted {user_db.username}", {
        "reason": "Admin hard delete"
    })
    
    db.delete(user_db)
    db.commit()
    return {"detail": "Usuario eliminado correctamente"}

@router.post("/me/deactivate", response_model=dict)
def deactivate_account(request: UserDeactivateRequest, db: Session = Depends(deps.get_db), current_user: User = Depends(deps.get_current_user)):
    """
    Deactivate current user account (Soft Delete) with Password Confirmation.
    """
    # Verify password
    if not security.verify_password(request.password, current_user.password):
        raise HTTPException(status_code=400, detail="Contraseña incorrecta")

    current_user.is_active = False
    
    # Log the action
    log_action(db, current_user, "DEACTIVATE_ACCOUNT", "User", str(current_user.id), current_user.username, {
        "reason": "User requested account deletion (Confirmed via Password)"
    })
    
    db.commit()
    return {"detail": "Cuenta desactivada correctamente"}

