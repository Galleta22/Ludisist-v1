from typing import List
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from app.api import deps
from app.models import Rule, User
from app.schemas.rule import RuleCreate, RuleUpdate
from app.api.routers.audit import log_action

router = APIRouter()

@router.get("/", response_model=List[dict])
def list_rules(db: Session = Depends(deps.get_db)):
    rules = db.query(Rule).all()
    return [
        {
            "id": str(r.id),
            "title": r.title,
            "content": r.content,
            "rule_type": r.rule_type,
            "game_id": str(r.game_id),
            "is_official": r.is_official,
            "source": r.source,
            "added_by_id": str(r.added_by_id) if r.added_by_id else None,
        }
        for r in rules
    ]

@router.post("/", response_model=dict)
def create_rule(rule: RuleCreate, db: Session = Depends(deps.get_db), user: User = Depends(deps.require_role("admin", "facilitador"))):
    r = Rule(
        title=rule.title,
        content=rule.content,
        rule_type=rule.rule_type,
        game_id=rule.game_id,
        is_official=rule.is_official,
        source=rule.source,
        added_by_id=user.id,
    )
    db.add(r)
    db.commit()
    db.refresh(r)
    
    log_action(db, user, "CREATE", "Rule", r.id, r.title, {
        "game_id": str(r.game_id),
        "rule_type": r.rule_type,
        "is_official": r.is_official,
        "source": r.source,
    })
    
    return {
        "id": str(r.id),
        "title": r.title,
        "content": r.content,
        "game_id": str(r.game_id),
        "is_official": r.is_official,
        "source": r.source,
    }

@router.put("/{rule_id}", response_model=dict)
def update_rule(rule_id: str, update: RuleUpdate, db: Session = Depends(deps.get_db), user: User = Depends(deps.require_role("admin", "facilitador"))):
    r = db.query(Rule).filter(Rule.id == rule_id).first()
    if not r:
        raise HTTPException(status_code=404, detail="Regla no encontrada")
    
    old_values = {var: getattr(r, var) for var in update.dict(exclude_unset=True).keys()}
    
    for var, value in update.dict(exclude_unset=True).items():
        setattr(r, var, value)
    r.added_by_id = user.id
        
    db.commit()
    db.refresh(r)
    
    log_action(db, user, "UPDATE", "Rule", r.id, r.title, {
        "old_values": old_values,
        "new_values": update.dict(exclude_unset=True)
    })
    
    return {
        "id": str(r.id),
        "title": r.title,
        "content": r.content,
        "is_official": r.is_official,
        "source": r.source,
    }

@router.delete("/{rule_id}", response_model=dict)
def delete_rule(rule_id: str, db: Session = Depends(deps.get_db), user: User = Depends(deps.require_role("admin"))):
    r = db.query(Rule).filter(Rule.id == rule_id).first()
    if not r:
        raise HTTPException(status_code=404, detail="Regla no encontrada")
    
    # Store info before deletion
    rule_title = r.title
    rule_game_id = str(r.game_id)
    
    db.delete(r)
    db.commit()
    
    # Log the deletion
    log_action(db, user, "DELETE", "Rule", rule_id, rule_title, {
        "game_id": rule_game_id
    })
    
    return {"detail": "Regla eliminada"}
