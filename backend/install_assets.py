import shutil
import os
from app.database.session import SessionLocal
from app.models import Game
from sqlalchemy import text

# Map: Artifact Path -> (New Filename, Game Name)
# Note: Using strict mappings based on generation order
MAPPINGS = [
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_ticket_to_ride_1765773482265.png", "ticket_to_ride.png", "Ticket to Ride"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_pandemic_1765773502233.png", "pandemic.png", "Pandemic"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_carcassonne_1765773518097.png", "carcassonne.png", "Carcassonne"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_7_wonders_1765773539745.png", "7_wonders.png", "7 Wonders"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_dominion_1765773557136.png", "dominion.png", "Dominion"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_codenames_1765773589001.png", "codenames.png", "Codenames"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_azul_1765773605316.png", "azul.png", "Azul"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_splendor_1765773622317.png", "splendor.png", "Splendor"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_dixit_1765773642729.png", "dixit.png", "Dixit"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_king_of_tokyo_1765773662076.png", "king_of_tokyo.png", "King of Tokyo")
]

DEST_DIR = r"c:\Users\alexe\Downloads\Integrador Alex\ludisist\frontend\public\assets"

def install_assets():
    # Ensure destination exists
    os.makedirs(DEST_DIR, exist_ok=True)
    
    db = SessionLocal()
    
    count = 0
    for src_path, filename, game_name in MAPPINGS:
        try:
            # 1. Copy File
            dest_path = os.path.join(DEST_DIR, filename)
            # Handle potential forward/back slash mix
            src_path = src_path.replace("/", os.sep)
            
            if os.path.exists(src_path):
                shutil.copy2(src_path, dest_path)
                print(f"Copied: {filename}")
            else:
                print(f"WARNING: Source not found: {src_path}")
                continue
                
            # 2. Update DB
            game = db.query(Game).filter(Game.name == game_name).first()
            if game:
                # Relative path for frontend
                relative_path = f"/assets/{filename}"
                game.image_url = relative_path
                db.add(game)
                print(f"Updated DB for: {game_name}")
                count += 1
            else:
                print(f"WARNING: Game not found in DB: {game_name}")
                
        except Exception as e:
            print(f"Error processing {game_name}: {e}")
            
    db.commit()
    db.close()
    print(f"Success! Updated {count} games.")

if __name__ == "__main__":
    install_assets()
