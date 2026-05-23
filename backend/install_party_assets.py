import shutil
import os
from app.database.session import SessionLocal
from app.models import Game

# Map: Artifact Path -> (New Filename, Game Name)
# Note: Using strict mappings based on generation order. Aye Dark Overlord omitted due to generation failure.
MAPPINGS = [
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_dobble_1765777099849.png", "dobble.png", "Dobble"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_jungle_speed_1765777123956.png", "jungle_speed.png", "Jungle Speed"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_exploding_kittens_1765777137051.png", "exploding_kittens.png", "Exploding Kittens"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_the_mind_1765777153011.png", "the_mind.png", "The Mind"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_love_letter_1765777195801.png", "love_letter.png", "Love Letter"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_coup_1765777214391.png", "coup.png", "Coup"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_sushi_go_1765777231183.png", "sushi_go.png", "Sushi Go!"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_bang_1765777252795.png", "bang.png", "Bang!"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_hanabi_1765777273874.png", "hanabi.png", "Hanabi"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_aye_dark_overlord_1765777118985.png", "aye_dark_overlord.png", "Sí, Señor Oscuro"),
    ("C:/Users/alexe/.gemini/antigravity/brain/655273e5-bddb-4325-b21d-f37b1e2ec8d1/game_jungle_speed_retry_1765777432747.png", "jungle_speed.png", "Jungle Speed")
]

DEST_DIR = r"c:\Users\alexe\Downloads\Integrador Alex\ludisist\frontend\public\assets"

def install_party_assets():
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
            
            # Using copy2 for metadata preservation, but checking if file exists first just in case
            # Note: Since these are artifacts, they should exist.
            if os.path.exists(src_path):
                shutil.copy2(src_path, dest_path)
                print(f"Copied: {filename}")
            else:
                print(f"WARNING: Source not found: {src_path}")
                # We can try to look vaguely in the artifact dir if strict path fails?
                # For now, just skip.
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
    print(f"Success! Updated {count} party games.")

if __name__ == "__main__":
    install_party_assets()
