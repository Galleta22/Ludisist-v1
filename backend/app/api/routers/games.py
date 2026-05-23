from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from app.api import deps
from app.models import Game, User, GameSession, GameRule, CafeInventory, UserRecommendation, AIInteraction, UserGameSession, Table, GameCategoryMapping
from app.schemas.game import GameCreate, GameUpdate
from app.api.routers.audit import log_action
from app.services import bgg as bgg_service

router = APIRouter()

@router.get("/", response_model=List[dict])
def list_games(db: Session = Depends(deps.get_db)):
    juegos = db.query(Game).all()
    # Map SQLAlchemy model to dict to ensure compatibility with frontend
    return [
        {
            "id": str(j.id), # Convert UUID to string
            "name": j.name,
            "description": j.description,
            "min_players": j.min_players,
            "max_players": j.max_players,
            "playing_time": j.playing_time,
            "complexity_rating": j.complexity_rating,
            "game_metadata": j.game_metadata,
            "image_url": j.image_url,
            "bgg_id": j.bgg_id
        }
        for j in juegos
    ]

@router.post("/", response_model=dict)
def create_game(game: GameCreate, db: Session = Depends(deps.get_db), user: User = Depends(deps.require_role("admin", "facilitador"))):
    # Auto-generate slug if not provided
    slug = game.slug if game.slug else game.name.lower().replace(" ", "-")
    
    db_game = db.query(Game).filter(Game.name == game.name).first()
    if db_game:
        raise HTTPException(status_code=400, detail="El juego ya existe")
    
    nuevo = Game(
        name=game.name,
        slug=slug,
        description=game.description,
        min_players=game.min_players,
        max_players=game.max_players,
        playing_time=game.playing_time,
        complexity_rating=game.complexity_rating,
        image_url=game.image_url,
        game_metadata=game.game_metadata
    )
    db.add(nuevo)
    db.commit()
    db.refresh(nuevo)
    
    # Log the action
    log_action(db, user, "CREATE", "Game", nuevo.id, nuevo.name, {
        "min_players": nuevo.min_players,
        "max_players": nuevo.max_players,
        "playing_time": nuevo.playing_time
    })
    
    return {
        "id": str(nuevo.id),
        "name": nuevo.name,
        "description": nuevo.description,
        "image_url": nuevo.image_url,
        "playing_time": nuevo.playing_time
    }

@router.put("/{game_id}", response_model=dict)
def update_game(game_id: str, update: GameUpdate, db: Session = Depends(deps.get_db), user: User = Depends(deps.require_role("admin", "facilitador"))):
    # Ensure game_id is handled as string (UUID)
    game = db.query(Game).filter(Game.id == game_id).first()
    if not game:
        raise HTTPException(status_code=404, detail="Juego no encontrado")
        
    # Store old values for audit
    old_values = {var: getattr(game, var) for var in update.dict(exclude_unset=True).keys()}
    
    for var, value in update.dict(exclude_unset=True).items():
        setattr(game, var, value)
        
    db.commit()
    db.refresh(game)
    
    # Log the update with old/new values
    log_action(db, user, "UPDATE", "Game", game.id, game.name, {
        "old_values": old_values,
        "new_values": update.dict(exclude_unset=True)
    })
    
    return {
        "id": str(game.id),
        "name": game.name
    }

@router.delete("/{game_id}", response_model=dict)
def delete_game(game_id: str, db: Session = Depends(deps.get_db), user: User = Depends(deps.require_role("admin"))):
    from sqlalchemy import text
    
    game = db.query(Game).filter(Game.id == game_id).first()
    if not game:
        raise HTTPException(status_code=404, detail="Juego no encontrado")
    
    # Store game name before deletion for audit
    game_name = game.name
    
    try:
        # Use raw SQL to bypass ORM cascade conflicts
        # 1. Get session IDs first
        sessions = db.execute(text("SELECT id FROM game_sessions WHERE game_id = :gid"), {"gid": game_id}).fetchall()
        session_ids = [str(s[0]) for s in sessions]
        
        if session_ids:
            session_id_list = ",".join([f"'{sid}'" for sid in session_ids])
            
            # 2. Delete AI interactions for sessions
            db.execute(text(f"DELETE FROM ai_interactions WHERE session_id IN ({session_id_list})"))
            
            # 3. Delete user-session associations
            db.execute(text(f"DELETE FROM user_game_session WHERE session_id IN ({session_id_list})"))
            
            # 4. Clear table references
            db.execute(text(f"UPDATE tables SET current_session_id = NULL WHERE current_session_id IN ({session_id_list})"))
            
            # 5. Delete sessions
            db.execute(text(f"DELETE FROM game_sessions WHERE id IN ({session_id_list})"))
        
        # 6. Delete rules
        db.execute(text("DELETE FROM game_rules WHERE game_id = :gid"), {"gid": game_id})
        
        # 7. Delete inventory
        db.execute(text("DELETE FROM cafe_inventory WHERE game_id = :gid"), {"gid": game_id})
        
        # 8. Delete recommendations
        db.execute(text("DELETE FROM user_recommendations WHERE game_id = :gid"), {"gid": game_id})
        
        # 9. Delete AI interactions directly linked to game
        db.execute(text("DELETE FROM ai_interactions WHERE game_id = :gid"), {"gid": game_id})
        
        # 10. Delete category mappings
        db.execute(text("DELETE FROM game_category_mapping WHERE game_id = :gid"), {"gid": game_id})
        
        # 11. Finally delete the game
        db.execute(text("DELETE FROM games WHERE id = :gid"), {"gid": game_id})
        
        db.commit()
        
        # Log the deletion
        log_action(db, user, "DELETE", "Game", game_id, game_name, {
            "sessions_deleted": len(session_ids)
        })
        
    except Exception as e:
        db.rollback()
        print(f"Error deleting game: {e}")
        raise HTTPException(status_code=500, detail=f"Error al eliminar: {str(e)}")
    
    return {"detail": "Juego eliminado"}


# ==================== BGG INTEGRATION ====================

@router.get("/bgg/search", response_model=List[dict])
def bgg_search(query: str = Query(..., min_length=2), exact: bool = Query(False)):
    """Search BoardGameGeek for games by name."""
    results = bgg_service.search_games(query, exact=exact)
    if not results:
        raise HTTPException(status_code=404, detail="No se encontraron juegos en BGG")
    return results


@router.get("/bgg-detail/{bgg_id}", response_model=dict)
def bgg_detail(bgg_id: int):
    """Get full BGG game details for preview."""
    details = bgg_service.get_game_details(bgg_id)
    if not details:
        raise HTTPException(status_code=404, detail="Juego no encontrado en BGG")
    return details


@router.post("/bgg-import/{bgg_id}", response_model=dict)
def bgg_import(
    bgg_id: int,
    db: Session = Depends(deps.get_db),
    user: User = Depends(deps.require_role("admin", "facilitador"))
):
    """Import a game from BoardGameGeek by its BGG ID."""
    details = bgg_service.get_game_details(bgg_id)
    if not details:
        raise HTTPException(status_code=404, detail="Juego no encontrado en BGG")

    # Check if already exists by bgg_id
    existing = db.query(Game).filter(Game.bgg_id == bgg_id).first()
    if existing:
        raise HTTPException(status_code=400, detail=f"El juego ya existe como '{existing.name}'")

    # Check if name already exists
    existing_name = db.query(Game).filter(Game.name == details["name"]).first()
    if existing_name:
        raise HTTPException(status_code=400, detail=f"Ya existe un juego con el nombre '{details['name']}'")

    slug = details["name"].lower().replace(" ", "-").replace(":", "").replace("'", "")
    slug = slug.replace("é", "e").replace("í", "i").replace("ó", "o").replace("ú", "u").replace("ñ", "n")

    game = Game(
        name=details["name"],
        slug=slug,
        description=details["description"][:2000] if details["description"] else "",
        bgg_id=details["bgg_id"],
        min_players=details["min_players"],
        max_players=details["max_players"],
        playing_time=details["playing_time"],
        min_age=details["min_age"],
        complexity_rating=details["complexity_rating"] or 1.0,
        image_url=details["image_url"],
        game_metadata={
            "bgg_id": details["bgg_id"],
            "thumbnail_url": details["thumbnail_url"],
            "categories": details["categories"],
            "mechanics": details["mechanics"],
            "designers": details["designers"],
            "publishers": details["publishers"],
            "year_published": details["year_published"],
            "average_rating": details["average_rating"],
            "bgg_url": details["bgg_url"],
        }
    )
    db.add(game)
    db.commit()
    db.refresh(game)

    log_action(db, user, "BGG_IMPORT", "Game", game.id, game.name, {
        "bgg_id": bgg_id,
        "categories": details["categories"],
        "mechanics": details["mechanics"],
    })

    return {
        "id": str(game.id),
        "name": game.name,
        "image_url": game.image_url,
        "bgg_id": game.bgg_id,
    }


@router.post("/{game_id}/bgg-sync", response_model=dict)
def bgg_sync(
    game_id: str,
    db: Session = Depends(deps.get_db),
    user: User = Depends(deps.require_role("admin", "facilitador"))
):
    """Sync game metadata from BoardGameGeek using the game's bgg_id."""
    game = db.query(Game).filter(Game.id == game_id).first()
    if not game:
        raise HTTPException(status_code=404, detail="Juego no encontrado")

    # Use bgg_id if available, otherwise search by name
    bgg_id = game.bgg_id
    if not bgg_id:
        result = bgg_service.search_and_pick_first(game.name)
        if not result:
            raise HTTPException(status_code=404, detail="No se encontró el juego en BGG. Asigna un bgg_id manualmente.")
        bgg_id = result["bgg_id"]

    details = bgg_service.get_game_details(bgg_id)
    if not details:
        raise HTTPException(status_code=404, detail=f"No se pudieron obtener datos de BGG para ID {bgg_id}")

    old_image = game.image_url
    old_metadata = dict(game.game_metadata or {})

    game.bgg_id = details["bgg_id"]
    game.image_url = details["image_url"] or game.image_url
    game.description = details["description"][:2000] if details["description"] else game.description
    game.min_players = details["min_players"]
    game.max_players = details["max_players"]
    game.playing_time = details["playing_time"]
    game.min_age = details["min_age"]
    game.complexity_rating = details["complexity_rating"] or game.complexity_rating

    # Merge metadata
    merged_meta = dict(old_metadata)
    merged_meta.update({
        "bgg_id": details["bgg_id"],
        "thumbnail_url": details["thumbnail_url"],
        "categories": details["categories"],
        "mechanics": details["mechanics"],
        "designers": details["designers"],
        "publishers": details["publishers"],
        "year_published": details["year_published"],
        "average_rating": details["average_rating"],
        "bgg_url": details["bgg_url"],
    })
    game.game_metadata = merged_meta

    db.commit()
    db.refresh(game)

    log_action(db, user, "BGG_SYNC", "Game", game.id, game.name, {
        "bgg_id": bgg_id,
        "image_updated": old_image != game.image_url,
    })

    return {
        "id": str(game.id),
        "name": game.name,
        "image_url": game.image_url,
        "bgg_id": game.bgg_id,
        "metadata_updated": True,
    }


@router.post("/bgg-sync-selected", response_model=dict)
def bgg_sync_selected(
    payload: dict,
    db: Session = Depends(deps.get_db),
    user: User = Depends(deps.require_role("admin", "facilitador"))
):
    """Sync multiple games from BGG. Accepts {game_ids: [str]}."""
    game_ids = payload.get("game_ids", [])
    if not game_ids:
        raise HTTPException(status_code=400, detail="No se proporcionaron IDs de juegos")

    results = {"success": [], "errors": []}
    for gid in game_ids:
        game = db.query(Game).filter(Game.id == gid).first()
        if not game:
            results["errors"].append({"id": gid, "error": "Juego no encontrado"})
            continue
        if not game.bgg_id:
            results["errors"].append({"id": gid, "name": game.name, "error": "Sin bgg_id asignado"})
            continue
        try:
            details = bgg_service.get_game_details(game.bgg_id)
            if not details:
                results["errors"].append({"id": gid, "name": game.name, "error": "No se pudieron obtener datos de BGG"})
                continue
            old_meta = dict(game.game_metadata or {})
            game.image_url = details["image_url"] or game.image_url
            game.description = details["description"][:2000] if details["description"] else game.description
            game.min_players = details["min_players"]
            game.max_players = details["max_players"]
            game.playing_time = details["playing_time"]
            game.min_age = details["min_age"]
            game.complexity_rating = details["complexity_rating"] or game.complexity_rating
            merged_meta = dict(old_meta)
            merged_meta.update({
                "bgg_id": details["bgg_id"],
                "thumbnail_url": details["thumbnail_url"],
                "categories": details["categories"],
                "mechanics": details["mechanics"],
                "designers": details["designers"],
                "publishers": details["publishers"],
                "year_published": details["year_published"],
                "average_rating": details["average_rating"],
                "bgg_url": details["bgg_url"],
            })
            game.game_metadata = merged_meta
            db.commit()
            results["success"].append({"id": gid, "name": game.name, "bgg_id": game.bgg_id})
        except Exception as e:
            db.rollback()
            results["errors"].append({"id": gid, "name": game.name, "error": str(e)})

    log_action(db, user, "BGG_SYNC_SELECTED", "Game", None,
               f"Synced {len(results['success'])} games, {len(results['errors'])} errors", {})

    return results


@router.post("/{game_id}/translate-description", response_model=dict)
def translate_description(
    game_id: str,
    db: Session = Depends(deps.get_db),
    user: User = Depends(deps.require_role("admin", "facilitador")),
):
    """Translate a game's description to Spanish using AI."""
    from app.services.ai.factory import get_provider

    game = db.query(Game).filter(Game.id == game_id).first()
    if not game:
        raise HTTPException(status_code=404, detail="Juego no encontrado")

    if not game.description:
        raise HTTPException(status_code=400, detail="El juego no tiene descripción")

    provider = get_provider()
    prompt = (
        f"Traduce al español el siguiente texto de descripción de un juego de mesa. "
        f"Responde SOLO con la traducción, sin añadir nada más:\n\n{game.description}"
    )
    translated = provider.ask(prompt, system_prompt="Eres un traductor experto. Traduce siempre al español.")
    if not translated or translated.startswith("[Ollama no disponible"):
        raise HTTPException(status_code=503, detail=f"Error del proveedor AI: {translated}")

    game.description = translated[:2000]
    db.commit()
    db.refresh(game)

    log_action(db, user, "TRANSLATE_DESC", "Game", game.id, game.name, {})

    return {"id": str(game.id), "name": game.name, "description": game.description}
