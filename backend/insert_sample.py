from app.database.base import SessionLocal
from app.models import Game

def insert_sample_game():
    db = SessionLocal()
    juego_existente = db.query(Game).filter(Game.name == "Catan").first()
    if juego_existente:
        print("El juego Catan ya existe en la base de datos.")
        db.close()
        return

    juego = Game(
        name="Catan",
        slug="catan",
        description="Juego de colonización y comercio",
        min_players=3,
        max_players=4,
        playing_time=90,
        complexity_rating=2.5
    )
    db.add(juego)
    db.commit()
    db.refresh(juego)
    print(f"Juego '{juego.name}' insertado con id: {juego.id}")
    db.close()

if __name__ == "__main__":
    insert_sample_game()
