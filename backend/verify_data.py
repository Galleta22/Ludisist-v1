from app.database.base import SessionLocal
from app.models import Game, GameRule

db = SessionLocal()
games = db.query(Game).all()
print(f"Total Games found: {len(games)}")
for g in games:
    print(f"- {g.name} (Rules: {len(g.rules)})")

if len(games) == 0:
    print("WARNING: Database is empty!")
else:
    print("Database verification passed.")
db.close()
