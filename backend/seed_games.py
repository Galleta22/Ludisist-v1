from app.database.session import SessionLocal
from app.models import Game, Rule
import sys

def seed_games():
    db = SessionLocal()
    
    games_data = [
        {
            "name": "Ticket to Ride",
            "description": "Una aventura en tren a través de Norteamérica. Los jugadores acumulan cartas de vagones para cubrir rutas ferroviarias entre ciudades.",
            "min": 2, "max": 5, "time": 60, "comp": 1.8,
            "rules": [
                ("Robar Cartas", "Turno", "Puedes robar 2 cartas de vagón del mazo o de las visibles."),
                ("Cubrir Ruta", "Acción", "Entrega cartas del mismo color para cubrir una ruta y puntuar."),
                ("Locomotoras", "Especial", "Las locomotoras son comodines y sirven para cualquier color."),
                ("Túneles", "Especial", "Pagar túneles puede requerir cartas extra aleatorias.")
            ]
        },
        {
            "name": "Pandemic",
            "description": "Juego cooperativo donde los jugadores son especialistas tratando de detener 4 plagas mortales antes de que acaben con la humanidad.",
            "min": 2, "max": 4, "time": 45, "comp": 2.4,
            "rules": [
                ("Acciones", "Turno", "Tienes 4 acciones: mover, tratar enfermedad, intercambiar carta o construir centro."),
                ("Epidemia", "Evento", "Al robar carta Epidemia: aumenta infección y vuelve a infectar ciudad descartada."),
                ("Cura", "Objetivo", "Descarta 5 cartas del mismo color en un centro de investigación para hallar una cura."),
                ("Derrota", "Final", "Pierden si se agotan los cubos, el mazo de jugadores o hay 8 brotes.")
            ]
        },
        {
            "name": "Carcassonne",
            "description": "Juego de colocación de losetas donde construyes ciudades, caminos y monasterios en la campiña francesa medieval.",
            "min": 2, "max": 5, "time": 35, "comp": 1.9,
            "rules": [
                ("Colocar Loseta", "Turno", "Debes conectar la loseta nueva coherentemente (camino con camino, etc)."),
                ("Seguidor", "Acción", "Puedes poner un meeple en la loseta que acabas de jugar."),
                ("Puntar", "Mecánica", "Si cierras una ciudad o camino, recuperas tu meeple y sumas puntos."),
                ("Granjeros", "Especial", "Los granjeros se acuestan en el campo y puntúan al final del juego.")
            ]
        },
        {
            "name": "7 Wonders",
            "description": "Lidera una de las 7 grandes ciudades del mundo antiguo. Desarrolla tu civilización militar, científica y culturalmente.",
            "min": 3, "max": 7, "time": 30, "comp": 2.3,
            "rules": [
                ("Draft", "Mecánica", "Elige una carta de tu mano y pasa el resto al vecino."),
                ("Recursos", "Economía", "Algunas cartas dan recursos (madera, piedra) para construir otras gratis."),
                ("Maravilla", "Objetivo", "Puedes sepultar una carta para construir una etapa de tu Maravilla."),
                ("Guerra", "Fase", "Al final de cada era, comparas escudos militares con tus vecinos.")
            ]
        },
        {
            "name": "Dominion",
            "description": "El padre de los juegos de construcción de mazos. Empiezas con poco dinero y tierras, y compras cartas para mejorar tu reino.",
            "min": 2, "max": 4, "time": 30, "comp": 2.1,
            "rules": [
                ("Acción", "Fase", "Juega una carta de Acción de tu mano para obtener beneficios o más acciones."),
                ("Compra", "Fase", "Usa cartas de Tesoro para comprar nuevas cartas del suministro."),
                ("Limpieza", "Fase", "Descarta tu mano y las cartas jugadas, y roba 5 nuevas."),
                ("Victoria", "Objetivo", "Las cartas de Finca/Ducado/Provincia dan puntos pero no hacen nada en mano.")
            ]
        },
        {
            "name": "Codenames",
            "description": "Juego de palabras por equipos. Los espías maestros dan pistas de una palabra para que su equipo adivine sus agentes.",
            "min": 4, "max": 8, "time": 15, "comp": 1.3,
            "rules": [
                ("Pista", "Turno", "El espía maestro dice UNA palabra y un NÚMERO (ej: 'Nanimales 3')."),
                ("Adivinar", "Acción", "El equipo toca las cartas que cree relacionadas. Si fallan, acaba el turno."),
                ("Asesino", "Peligro", "Si el equipo toca la carta del Asesino (negra), pierden inmediatamente."),
                ("Neutral", "Efecto", "Si tocan un inocente, acaba el turno.")
            ]
        },
        {
            "name": "Azul",
            "description": "Eres un artista decorando el Palacio Real de Évora. Selecciona azulejos de colores y completa patrones.",
            "min": 2, "max": 4, "time": 45, "comp": 1.8,
            "rules": [
                ("Oferta de Fábrica", "Turno", "Toma todos los azulejos de un color de una fábrica, el resto va al centro."),
                ("Muro", "Mecánica", "Debes llenar filas de izquierda a derecha. Si sobra, rompes azulejos (puntos negativos)."),
                ("Alicatado", "Fase", "Al final de ronda, mueve azulejos completos a tu pared y puntúa."),
                ("Primer Jugador", "Bonus", "Quien toma primero del centro recibe la ficha de -1 punto pero empieza la siguiente ronda.")
            ]
        },
        {
            "name": "Splendor",
            "description": "Eres un rico comerciante del renacimiento. Adquiere minas, barcos y caravanas para ganar prestigio.",
            "min": 2, "max": 4, "time": 30, "comp": 1.8,
            "rules": [
                ("Fichas", "Acción", "Toma 3 fichas de distinto color o 2 del mismo (si hay 4+)."),
                ("Comprar", "Acción", "Paga fichas para adquirir una carta del centro. La carta da descuento permanente."),
                ("Reservar", "Acción", "Reserva una carta en tu mano y gana una ficha de oro (comodín)."),
                ("Nobles", "Bonus", "Si tienes suficientes cartas de ciertos colores, un Noble te visita (3 puntos).")
            ]
        },
        {
            "name": "Dixit",
            "description": "Juego de narración con cartas ilustradas oníricas. Da una pista sutil para que algunos (pero no todos) adivinen tu carta.",
            "min": 3, "max": 6, "time": 30, "comp": 1.2,
            "rules": [
                ("Cuentacuentos", "Turno", "El turno activo dice una frase sobre su carta y la pone boca abajo."),
                ("Engaño", "Mecánica", "Los otros jugadores ponen una carta suya que pegue con la frase."),
                ("Votación", "Fase", "Se revelan todas y se vota cuál es la del cuentacuentos."),
                ("Puntuación", "Sistema", "Si todos o ninguno aciertan, el cuentacuentos gana 0. Si solo algunos, gana puntos.")
            ]
        },
        {
            "name": "King of Tokyo",
            "description": "Monstruos gigantes se pegan en Tokio. Lanza dados, compra poderes y sé el último en pie o el primero en 20 estrellas.",
            "min": 2, "max": 6, "time": 30, "comp": 1.5,
            "rules": [
                ("Dados", "Turno", "Tienes 3 lanzamientos para buscar Ataque, Energía, Cura o Puntos."),
                ("Tokio", "Posición", "Si atacas y Tokio está vacío, entras. Si estás dentro, atacas a TODOS los de fuera."),
                ("Curación", "Restricción", "No puedes curarte (corazones) si estás dentro de Tokio."),
                ("Poderes", "Opción", "Gasta cubos de energía para comprar cartas de evolución permanente.")
            ]
        }
    ]

    print(f"Starting seed for {len(games_data)} games...")
    
    for g_data in games_data:
        try:
            # Check exist
            existing = db.query(Game).filter(Game.name == g_data["name"]).first()
            if existing:
                print(f"Skipping {g_data['name']} (Already exists)")
                continue
                
            # Create Game
            new_game = Game(
                name=g_data["name"],
                description=g_data["description"],
                min_players=g_data["min"],
                max_players=g_data["max"],
                playing_time=g_data["time"],
                complexity_rating=g_data["comp"],
                image_url=None, # Frontend will use placeholders
                slug=g_data["name"].lower().replace(" ", "-")
            )
            db.add(new_game)
            db.commit()
            db.refresh(new_game)
            print(f"Created Game: {new_game.name}")
            
            # Create Rules
            for title, rtype, content in g_data["rules"]:
                rule = Rule(
                    game_id=new_game.id,
                    title=title,
                    rule_type=rtype,
                    content=content
                )
                db.add(rule)
            db.commit()
            print(f"  + Added {len(g_data['rules'])} rules")
            
        except Exception as e:
            print(f"Error creating {g_data['name']}: {e}")
            db.rollback()

    db.close()
    print("Seeding complete!")

if __name__ == "__main__":
    seed_games()
