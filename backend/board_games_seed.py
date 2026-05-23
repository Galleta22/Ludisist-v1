import sys
import os
from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from app.models import Game, GameRule

sys.stdout.reconfigure(encoding='utf-8')

load_dotenv()
url = os.getenv("DATABASE_URL")
engine = create_engine(url)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
db = SessionLocal()

print("Deleting existing games and rules to start fresh...")
db.query(GameRule).delete()
db.query(Game).delete()
db.commit()

games_data = [
    {
        "name": "Catan",
        "description": "Juego de estrategia donde los jugadores recolectan recursos y los usan para construir carreteras, asentamientos y ciudades.",
        "slug": "catan",
        "min_players": 3,
        "max_players": 4,
        "playing_time": 60,
        "complexity_rating": 2.5,
        "rules": [
            "Cada jugador comienza con 2 asentamientos y 2 carreteras.",
            "En tu turno, lanza los dados para producir recursos.",
            "Usa recursos (madera, ladrillo, trigo, oveja, piedra) para construir.",
            "1 punto por asentamiento, 2 por ciudad. Gana quien llegue a 10 puntos."
        ]
    },
    {
        "name": "Risk",
        "description": "Juego de tablero de estrategia, diplomacia y conflicto. El objetivo es conquistar el mundo ocupando cada territorio.",
        "slug": "risk",
        "min_players": 2,
        "max_players": 6,
        "playing_time": 120,
        "complexity_rating": 3.0,
        "rules": [
            "Distribuye tus ejércitos en tus territorios al inicio.",
            "En tu turno, recibe nuevas tropas según el número de territorios.",
            "Ataca territorios enemigos lanzando dados. El número más alto gana.",
            "Si conquistas un territorio, debes mover tropas a él."
        ]
    },
    {
        "name": "Monopoly",
        "description": "Juego clásico de bienes raíces. Compra, vende e intercambia propiedades y lleva a tus oponentes a la bancarrota.",
        "slug": "monopoly",
        "min_players": 2,
        "max_players": 8,
        "playing_time": 90,
        "complexity_rating": 1.5,
        "rules": [
            "Lanza los dados y mueve tu ficha.",
            "Si caes en una propiedad sin dueño, puedes comprarla.",
            "Si caes en una propiedad ajena, pagas alquiler.",
            "Recolecta $200 cada vez que pases por la salida (GO)."
        ]
    },
    {
        "name": "Clue",
        "description": "Juego de misterio y deducción. Debes descubrir quién cometió el asesinato, con qué arma y en qué habitación.",
        "slug": "clue",
        "min_players": 3,
        "max_players": 6,
        "playing_time": 45,
        "complexity_rating": 2.0,
        "rules": [
            "Muévete por la mansión lanzando dados.",
            "Haz una sugerencia al entrar a una habitación (Personaje + Arma + Habitación).",
            "Los otros jugadores deben refutar tu sugerencia si tienen una carta que coincida.",
            "Gana quien haga la acusación correcta final."
        ]
    },
    {
        "name": "Uno",
        "description": "Juego de cartas rápido y divertido. El objetivo es ser el primero en quedarse sin cartas.",
        "slug": "uno",
        "min_players": 2,
        "max_players": 10,
        "playing_time": 20,
        "complexity_rating": 1.0,
        "rules": [
            "Juega una carta que coincida en color o número con la del centro.",
            "Usa cartas de acción (Salta, Reversa, Roba 2) para molestar.",
            "Debes gritar '¡Uno!' cuando te quede una sola carta.",
            "Si no tienes carta para jugar, roba una del mazo."
        ]
    }
]

print("\nSeeding database...")
for g_data in games_data:
    rules_list = g_data.pop("rules")
    game = Game(**g_data)
    db.add(game)
    db.commit()
    db.refresh(game)
    print(f"Created Game: {game.name}")

    for i, rule_desc in enumerate(rules_list):
        rule = GameRule(
            title=f"Regla {i+1}",
            content=rule_desc,
            rule_type="gameplay",
            game_id=game.id
        )
        db.add(rule)
    db.commit()

print("\nDatabase seeded successfully!")
db.close()
