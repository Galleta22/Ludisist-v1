from app.database.session import SessionLocal
from app.models import Game, Rule
import sys

def seed_more_games():
    db = SessionLocal()
    
    games_data = [
        {
            "name": "Dobble",
            "description": "Juego de agudeza visual y velocidad. Encuentra el único símbolo idéntico entre dos cartas antes que tus oponentes.",
            "min": 2, "max": 8, "time": 15, "comp": 1.0,
            "rules": [
                ("Coincidencia", "Mecánica", "Siempre hay UN solo símbolo igual entre cualquier par de cartas."),
                ("Torre Infernal", "Modo", "Roba cartas del mazo central si encuentras tu coincidencia. Gana quien tenga más."),
                ("El Foso", "Modo", "Descarta tus cartas al centro coincidiendo con la carta superior."),
                ("Patata Caliente", "Modo", "Pasa tu carta al vecino si coincide con la suya. Gana quien no tenga cartas.")
            ]
        },
        {
            "name": "Sí, Señor Oscuro",
            "description": "Juego de improvisación y excusas. Los esbirros deben justificar ante los demás por qué falló la misión del Señor Oscuro, culpando a otros.",
            "min": 4, "max": 6, "time": 30, "comp": 1.2,
            "rules": [
                ("Excusa", "Acción", "Juega una carta de excusa para inventar una historia y salvar tu pellejo."),
                ("Culpar", "Acción", "Usa cartas de acción para pasar el turno (y la culpa) a otro jugador."),
                ("Mirada Fulminante", "Castigo", "Si el Señor Oscuro no cree tu excusa o te quedas sin cartas, recibes una Mirada."),
                ("Ruego", "Final", "Con 3 Miradas estás muerto. Puedes suplicar por tu vida (pero morirás igual).")
            ]
        },
        {
            "name": "Jungle Speed",
            "description": "Juego de reflejos y observación. Deshazte de tus cartas agarrando el tótem cuando veas dos símbolos iguales.",
            "min": 2, "max": 10, "time": 15, "comp": 1.2,
            "rules": [
                ("Revelar", "Turno", "Todos voltean una carta a la vez hacia afuera prestando atención."),
                ("Duelo", "Evento", "Si dos cartas tienen el mismo símbolo (el color no importa), duelo por el tótem."),
                ("Error", "Castigo", "Si agarras el tótem cuando no toca o se cae, te llevas todas las cartas descartadas."),
                ("Flechas", "Especial", "Flechas hacia dentro: todos a por el tótem. Flechas colores: duelo por colores.")
            ]
        },
        {
            "name": "Exploding Kittens",
            "description": "Una versión gatuna de la ruleta rusa. Roba cartas hasta que te salga un gato explosivo y pierdas, a menos que lo desactives.",
            "min": 2, "max": 5, "time": 15, "comp": 1.1,
            "rules": [
                ("Robar", "Turno", "Terminas tu turno robando una carta. Si es un Exploding Kitten, mueres."),
                ("Desactivar", "Defensa", "Usa punteros láser o bocatas de hierba gatera para evitar explotar."),
                ("Ataque", "Acción", "Obliga al siguiente jugador a jugar dos turnos seguidos."),
                ("Predicción", "Acción", "Mira las siguientes 3 cartas del mazo para ver si viene un gato.")
            ]
        },
        {
            "name": "The Mind",
            "description": "Juego cooperativo de telepatía limitada. Deben jugar cartas del 1 al 100 en orden ascendente sin hablar ni hacerse señas.",
            "min": 2, "max": 4, "time": 20, "comp": 1.1,
            "rules": [
                ("Silencio", "Restricción", "Prohibido hablar, hacer gestos o señas secretas sobre tus cartas."),
                ("Jugar", "Acción", "Cualquiera puede jugar su carta más baja cuando CREA que es el momento."),
                ("Fallo", "Castigo", "Si alguien juega una carta menor a la tuya, pierden una vida."),
                ("Ninja", "Ayuda", "Gasta una estrella ninja para que todos descarten su carta más baja.")
            ]
        },
        {
            "name": "Love Letter",
            "description": "Juego de riesgo y deducción. Intenta entregar tu carta de amor a la princesa eliminando a los rivales.",
            "min": 2, "max": 4, "time": 20, "comp": 1.2,
            "rules": [
                ("Mano", "Mecánica", "Solo tienes una carta en mano. Roba una, juega una."),
                ("Guardia", "Efecto", "Nombra un número (no guardia) y un jugador. Si tiene esa carta, queda eliminado."),
                ("Princesa", "Restricción", "Si descartas a la Princesa (valor 8), quedas eliminado."),
                ("Barón", "Efecto", "Compara cartas con otro jugador. El número más bajo queda eliminado.")
            ]
        },
        {
            "name": "Coup",
            "description": "Juego de identidades ocultas y faroles. Elimina la influencia de los demás siendo el último con cartas en mano.",
            "min": 2, "max": 6, "time": 15, "comp": 1.4,
            "rules": [
                ("Influencia", "Recurso", "Tus 2 cartas boca abajo son tus vidas. Si pierdes un desafío, volteas una."),
                ("Acción", "Turno", "Toma monedas o usa poderes de personajes (aunque no los tengas)."),
                ("Desafío", "Mecánica", "Si crees que alguien miente sobre su personaje, desafíalo. El perdedor pierde una carta."),
                ("Golpe de Estado", "Acción", "Paga 7 monedas para eliminar irrevocablemente la influencia de un rival.")
            ]
        },
        {
            "name": "Sushi Go!",
            "description": "Juego rápido de cartas (draft). Pásate cartas de sushi para crear el menú más delicioso y puntuar.",
            "min": 2, "max": 5, "time": 15, "comp": 1.1,
            "rules": [
                ("Draft", "Mecánica", "Elige una carta, pásale el resto al vecino. Repite hasta que no queden."),
                ("Maki", "Puntuación", "Quien tenga más rollitos de Maki al final de ronda gana puntos extra."),
                ("Sashimi", "Set", "Necesitas 3 cartas de Sashimi para ganar 10 puntos. 1 o 2 no valen nada."),
                ("Postre", "Especial", "El pudin se guarda hasta el final de la partida (3 rondas).")
            ]
        },
        {
            "name": "Bang!",
            "description": "Spaghetti Western de roles ocultos. El Sheriff debe sobrevivir, los Forajidos matarlo y el Renegado ser el último en pie.",
            "min": 4, "max": 7, "time": 30, "comp": 1.6,
            "rules": [
                ("Roles", "Inicio", "Solo el Sheriff se revela. Los demás (Alguacil, Forajido, Renegado) son secretos."),
                ("Bang!", "Acción", "Usa cartas Bang! para disparar a jugadores a tu alcance (distancia)."),
                ("Esquivar", "Defensa", "Usa cartas 'Fallaste' para evitar perder vidas."),
                ("Muerte", "Final", "Si pierdes todas tus vidas, revelas tu rol y sales del juego.")
            ]
        },
        {
            "name": "Hanabi",
            "description": "Cooperativo donde todos ven tus cartas menos tú. Intenten lanzar los fuegos artificiales en orden correcto.",
            "min": 2, "max": 5, "time": 25, "comp": 1.7,
            "rules": [
                ("Ceguera", "Restricción", "Sujeta tus cartas al revés. No puedes mirarlas."),
                ("Pista", "Acción", "Gasta una ficha azul para decir a otro qué cartas tiene de un color O número."),
                ("Jugar", "Acción", "Juega una carta a las pilas centrales. Si falla (orden incorrecto), explota una mecha."),
                ("Descarte", "Acción", "Descarta una carta para recuperar una ficha de pista azul.")
            ]
        }
    ]

    print(f"Starting seed for {len(games_data)} party games...")
    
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
                image_url=None, # Frontend will use placeholders until updated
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
    print("Seeding seeded party games complete!")

if __name__ == "__main__":
    seed_more_games()
