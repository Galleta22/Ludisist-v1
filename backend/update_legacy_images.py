from app.database.session import SessionLocal
from app.models import Game
from sqlalchemy import func

def update_legacy_images():
    db = SessionLocal()
    
    # Map: partial_name -> image_filename
    updates = {
        "catan": "/assets/game_catan_art_1765570289538.png",
        "risk": "/assets/game_risk_art_1765570307155.png",
        "monopoly": "/assets/game_monopoly_art_1765570685368.png",
        "clue": "/assets/game_clue_art_1765570698978.png",
        "uno": "/assets/game_uno_art_1765570714379.png"
    }

    print("Updating legacy game images...")
    
    for term, path in updates.items():
        # Find games matching the term (case-insensitive)
        games = db.query(Game).filter(func.lower(Game.name).contains(term)).all()
        
        for game in games:
            print(f"Updating '{game.name}' -> {path}")
            game.image_url = path
            
    db.commit()
    db.close()
    print("Update complete!")

if __name__ == "__main__":
    update_legacy_images()
