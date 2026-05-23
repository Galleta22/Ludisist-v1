import sys
import os
from dotenv import load_dotenv
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
# Import from app.models to get the UUID-based models (Active schema)
from app.models import Game, GameRule as Rule, Base

# Force utf-8 output
sys.stdout.reconfigure(encoding='utf-8')

load_dotenv()
url = os.getenv("DATABASE_URL")
if not url:
    print("DATABASE_URL not found!")
    sys.exit(1)

engine = create_engine(url)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
db = SessionLocal()

from sqlalchemy import text

print("Using Database URL:", url)

try:
    print("Resetting Game tables (Schema Correction)...")
    with engine.connect() as connection:
        connection.execute(text("DROP TABLE IF EXISTS rules CASCADE"))
        connection.execute(text("DROP TABLE IF EXISTS game_rules CASCADE"))
        connection.execute(text("DROP TABLE IF EXISTS games CASCADE"))
        connection.commit()
    print("Dropped old tables.")
    
    # Create tables based on the imported models (from app.models)
    print("Recreating tables...")
    Base.metadata.create_all(bind=engine)
    print("Tables created.")

except Exception as e:
    print(f"Error resetting tables: {e}")
    # If this fails, we might stop, but let's try to proceed or just exit
    # sys.exit(1)

print("Starting Seed...")

games_data = [
    {
        "name": "Catan",
        "description": "Juego de estrategia donte los jugadores recolectan recursos y los usan para construir carreteras, asentamientos y ciudades.",
        "min_players": 3,
        "max_players": 4,
        "duration_minutes": 60, # Note: Model uses playing_time
        "complexity": "Media", # Model uses complexity_rating (float)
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
        "min_players": 2,
        "max_players": 6,
        "duration_minutes": 120,
        "complexity": "Media",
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
        "min_players": 2,
        "max_players": 8,
        "duration_minutes": 90,
        "complexity": "Baja",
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
        "min_players": 3,
        "max_players": 6,
        "duration_minutes": 45,
        "complexity": "Baja",
        "rules": [
            "Muévete por a mansión lanzando dados.",
            "Haz una sugerencia al entrar a una habitación (Personaje + Arma + Habitación).",
            "Los otros jugadores deben refutar tu sugerencia si tienen una carta que coincida.",
            "Gana quien haga la acusación correcta final."
        ]
    },
    {
        "name": "Uno",
        "description": "Juego de cartas rápido y divertido. El objetivo es ser el primero en quedarse sin cartas.",
        "min_players": 2,
        "max_players": 10,
        "duration_minutes": 20,
        "complexity": "Baja",
        "rules": [
            "Juega una carta que coincida en color o número con la del centro.",
            "Usa cartas de acción (Salta, Reversa, Roba 2) para molestar.",
            "Debes gritar '¡Uno!' cuando te quede una sola carta.",
            "Si no tienes carta para jugar, roba una del mazo."
        ]
    }
]

print("\nSeeding database with UUID models...")
for g_data in games_data:
    rules_list = g_data.pop("rules")
    
    # Map fields to match the complex UUID model structure in __init__.py
    # id (uuid) - auto
    # name
    # slug - REQUIRED
    # description
    # playing_time
    # complexity_rating (Float)
    # min_players
    # max_players
    
    duration = g_data.pop("duration_minutes")
    complexity_str = g_data.pop("complexity")
    
    # Calculate complexity float
    complexity_rating = 1.0
    if complexity_str == "Media": complexity_rating = 2.5
    if complexity_str == "Alta": complexity_rating = 4.0
    
    game = Game(
        name=g_data["name"],
        slug=g_data["name"].lower().replace(" ", "-"),
        description=g_data["description"],
        min_players=g_data["min_players"],
        max_players=g_data["max_players"],
        playing_time=duration,
        complexity_rating=complexity_rating,
        # Store the display complexity in metadata if we want to preserve "Media" vs number
        game_metadata={"complexity_label": complexity_str}
    )
    
    try:
        db.add(game)
        db.commit()
        db.refresh(game)
        print(f"Created Game: {game.name} (ID: {game.id})")
        
        for i, rule_desc in enumerate(rules_list):
            rule = Rule(
                game_id=game.id,
                title=f"Regla {i+1}",
                content=rule_desc,
                rule_type="gameplay",
                order=i
            )
            db.add(rule)
        db.commit()
    except Exception as e:
        print(f"Error inserting {g_data['name']}: {e}")
        db.rollback()

print("\n✅ Database seeded successfully (V2)!")
db.close()
