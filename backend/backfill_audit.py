from app.database.session import SessionLocal
from app.models import Game, Rule, User, AuditLog
import uuid

def backfill_audit_logs():
    db = SessionLocal()
    print("Starting Audit Log Backfill...")

    # 1. Backfill Games
    games = db.query(Game).all()
    games_created = 0
    games_images = 0
    
    for game in games:
        # Check if CREATE log exists
        exists = db.query(AuditLog).filter(
            AuditLog.entity_id == str(game.id),
            AuditLog.action == "CREATE"
        ).first()
        
        if not exists:
            log = AuditLog(
                user_id=None, # System action
                username="System (Seed)",
                action="CREATE",
                entity_type="Game",
                entity_id=str(game.id),
                entity_name=game.name,
                details={"source": "seed_script"},
                timestamp=game.created_at # Backdate to creation time
            )
            db.add(log)
            games_created += 1

        if game.image_url:
            # Simplification: Just check if any UPDATE log exists for this game by System
            img_exists = db.query(AuditLog).filter(
                AuditLog.entity_id == str(game.id),
                AuditLog.action == "UPDATE",
                AuditLog.username == "System (Asset)"
            ).first()
            
            if not img_exists:
                log_img = AuditLog(
                    user_id=None,
                    username="System (Asset)",
                    action="UPDATE",
                    entity_type="Game",
                    entity_id=str(game.id),
                    entity_name=game.name,
                    details={"field": "image_url", "value": game.image_url},
                    timestamp=game.updated_at # Backdate
                )
                db.add(log_img)
                games_images += 1

    # 2. Backfill Users
    users = db.query(User).all()
    users_created = 0
    for user in users:
        exists = db.query(AuditLog).filter(
            AuditLog.entity_id == str(user.id),
            AuditLog.action == "CREATE"
        ).first()
        
        if not exists:
            log = AuditLog(
                user_id=None,
                username="System (Seed)",
                action="CREATE",
                entity_type="User",
                entity_id=str(user.id),
                entity_name=user.username,
                details={"role": user.role},
                timestamp=user.created_at
            )
            db.add(log)
            users_created += 1

    db.commit()
    db.close()
    
    print(f"Backfill Complete:")
    print(f"- Game Create Logs: {games_created}")
    print(f"- Game Image Logs: {games_images}")
    print(f"- User Create Logs: {users_created}")

if __name__ == "__main__":
    backfill_audit_logs()
