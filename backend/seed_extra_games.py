from app.database.session import SessionLocal
from app.models import Game, Rule

def seed_extra_games():
    db = SessionLocal()
    
    games_data = [
        {
            "name": "Terraforming Mars",
            "description": "Compite como una corporación para transformar Marte en un planeta habitable. Gestiona recursos, juega proyectos y eleva la temperatura, oxígeno y océanos.",
            "min": 1, "max": 5, "time": 120, "comp": 3.2,
            "rules": [
                ("Generación", "Turno", "Cada ronda produce recursos según tu nivel de terraformación y producción."),
                ("Proyectos", "Acción", "Compra y juega cartas de proyecto para obtener ventajas o aumentar parámetros globales."),
                ("Hitos", "Puntuación", "Reclama hitos y recompensas por lograr objetivos específicos antes que otros."),
                ("Final", "Condición", "El juego termina cuando los 3 parámetros globales (Oxígeno, Temperatura, Océanos) están al máximo.")
            ]
        },
        {
            "name": "Scythe",
            "description": "Juego de estrategia en una Europa distópica de 1920 con mechs gigantes. Conquista territorios, recluta reclutas y gestiona recursos.",
            "min": 1, "max": 5, "time": 115, "comp": 3.4,
            "rules": [
                ("Tablero", "Mecánica", "Elige una acción de tu tablero de jugador (mover, producir, etc.) y ejecútala."),
                ("Recursos", "Economía", "Los trabajadores producen recursos (madera, comida, metal, petróleo) en el mapa."),
                ("Combate", "Interacción", "Usa cartas de combate y poder militar para expulsar a oponentes de territorios."),
                ("Estrellas", "Objetivo", "Coloca tus 6 estrellas completando logros para detonar el final del juego.")
            ]
        },
        {
            "name": "Root",
            "description": "Guerra asimétrica en el bosque. Juega como el Marquesado (industrial), el Nido de Águilas (burocracia), la Alianza (guerrilla) o el Vagabundo (aventurero).",
            "min": 2, "max": 4, "time": 90, "comp": 3.7,
            "rules": [
                ("Asimetría", "Regla", "Cada facción tiene reglas de movimiento, combate y puntuación completamente diferentes."),
                ("Dominio", "Victoria", "Gana llegando a 30 puntos o jugando una carta de Dominio si controlas los claros requeridos."),
                ("Cartas", "Uso", "Las cartas sirven para fabricar objetos, realizar acciones especiales o pagar costes."),
                ("Combate", "Mecánica", "Lanza dos dados: el atacante toma el mayor, el defensor el menor. Causa bajas.")
            ]
        },
        {
            "name": "Everdell",
            "description": "Construye una ciudad de criaturas del bosque bajo el Árbol Eterno. Coloca trabajadores y juega cartas para crear la mejor civilización.",
            "min": 1, "max": 4, "time": 60, "comp": 2.8,
            "rules": [
                ("Colocación", "Acción", "Envía trabajadores a recolectar recursos (bayas, madera, resina, guijarros)."),
                ("Jugar Carta", "Acción", "Paga recursos para añadir edificios o criaturas a tu ciudad (máximo 15 cartas)."),
                ("Estaciones", "Ronda", "Recupera trabajadores al cambiar de estación (primavera, verano, otoño)."),
                ("Eventos", "Puntuación", "Cumple requisitos específicos para reclamar eventos especiales y ganar puntos.")
            ]
        },
        {
            "name": "The Crew",
            "description": "Juego cooperativo de bazas en el espacio. Cumple misiones específicas ganando las cartas correctas en el orden correcto.",
            "min": 2, "max": 5, "time": 20, "comp": 2.0,
            "rules": [
                ("Misión", "Objetivo", "Cada jugador debe ganar ciertas cartas específicas según la misión actual."),
                ("Comunicación", "Restricción", "Silencio total. Solo puedes dar una pista por misión usando tu ficha de radio."),
                ("Bazas", "Mecánica", "Sigue el palo del líder. El triunfo (cohetes) gana a cualquier palo."),
                ("Fallo", "Derrota", "Si alguien gana una carta que no debía, la misión falla inmediatamente.")
            ]
        },
        {
            "name": "Decrypto",
            "description": "Juego de comunicación en equipos. Transmite códigos a tus compañeros sin que el equipo rival intercepte tus palabras clave.",
            "min": 3, "max": 8, "time": 30, "comp": 1.8,
            "rules": [
                ("Código", "Mecánica", "Recibes un código (ej. 1-4-2) y debes dar pistas para tus palabras clave 1, 4 y 2."),
                ("Interceptar", "Acción", "El equipo rival escucha tus pistas e intenta adivinar tu código numérico."),
                ("Ficha Blanca", "Victoria", "Gana 2 fichas de intercepción adivinando el código rival."),
                ("Ficha Negra", "Derrota", "Si tu propio equipo no adivina tu código, recibes una ficha de fracaso.")
            ]
        },
        {
            "name": "Skull",
            "description": "La quintaesencia del farol. Apuesta cuántas cartas puedes voltear sin encontrar una calavera.",
            "min": 3, "max": 6, "time": 30, "comp": 1.1,
            "rules": [
                ("Colocar", "Turno", "Pon una carta (flor o calavera) boca abajo en tu pila."),
                ("Desafío", "Apuesta", "En lugar de colocar, apuesta cuántas cartas puedes voltear sin ver una calavera."),
                ("Voltear", "Acción", "Si ganas la apuesta, voltea cartas (empezando por las tuyas)."),
                ("Calavera", "Castigo", "Si revelas una calavera, pierdes una de tus cartas al azar.")
            ]
        },
        {
            "name": "Secret Hitler",
            "description": "Deducción social y política. Los liberales deben aprobar leyes sensatas o encontrar a Hitler. Los fascistas deben sembrar el caos.",
            "min": 5, "max": 10, "time": 45, "comp": 1.7,
            "rules": [
                ("Roles", "Oculto", "Los fascistas se conocen entre sí (menos Hitler en juegos grandes). Los liberales no saben nada."),
                ("Elección", "Fase", "El Presidente nomina un Canciller. Todos votan Ja! o Nein!"),
                ("Legislación", "Acción", "Presidente y Canciller aprueban una ley (Liberal o Fascista) del mazo."),
                ("Poderes", "Efecto", "A medida que avanza el fascismo, el Presidente gana poderes (investigar, ejecutar).")
            ]
        },
        {
            "name": "Blood Rage",
            "description": "Vikingos luchando por la gloria antes del Ragnarök. Saquea, lucha y cumple misiones divinas con miniaturas increíbles.",
            "min": 2, "max": 4, "time": 90, "comp": 2.9,
            "rules": [
                ("Draft", "Fase", "Elige cartas de regalos de los dioses (mejoras, combates, misiones)."),
                ("Invasión", "Acción", "Coloca figuras en el tablero pagando furia."),
                ("Saqueo", "Combate", "Inicia saqueos para mejorar estadísticas. Los demás pueden unirse a la pelea."),
                ("Ragnarök", "Muerte", "Una provincia es destruida cada ronda. Las figuras que mueren ahí van al Valhalla con gloria.")
            ]
        },
        {
            "name": "Takenoko",
            "description": "Cuida del jardín del Emperador y alimenta a su oso panda gigante. Cultiva bambú y riega parcelas.",
            "min": 2, "max": 4, "time": 45, "comp": 1.9,
            "rules": [
                ("Clima", "Dado", "Lanza el dado del clima para obtener bonificaciones (sol, lluvia, viento...)."),
                ("Cultivar", "Acción", "El jardinero hace crecer bambú en la parcela donde está y adyacentes."),
                ("Comer", "Acción", "El panda se come el bambú donde está y te da los trozos."),
                ("Objetivos", "Puntuación", "Completa cartas de objetivo (parcelas, bambú comido, altura de bambú).")
            ]
        }
    ]

    print(f"Starting seed for {len(games_data)} modern games...")
    
    for g_data in games_data:
        try:
            existing = db.query(Game).filter(Game.name == g_data["name"]).first()
            if existing:
                print(f"Skipping {g_data['name']} (Exists)")
                continue
                
            new_game = Game(
                name=g_data["name"],
                description=g_data["description"],
                min_players=g_data["min"],
                max_players=g_data["max"],
                playing_time=g_data["time"],
                complexity_rating=g_data["comp"],
                image_url=None, 
                slug=g_data["name"].lower().replace(" ", "-")
            )
            db.add(new_game)
            db.commit()
            db.refresh(new_game)
            print(f"Created: {new_game.name}")
            
            for title, rtype, content in g_data["rules"]:
                rule = Rule(
                    game_id=new_game.id,
                    title=title,
                    rule_type=rtype,
                    content=content
                )
                db.add(rule)
            db.commit()
            
        except Exception as e:
            print(f"Error {g_data['name']}: {e}")
            db.rollback()

    db.close()
    print("Modern classics seeded!")

if __name__ == "__main__":
    seed_extra_games()
