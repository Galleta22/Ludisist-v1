from pydantic import BaseModel
from typing import Optional

class GameBase(BaseModel):
    name: str
    description: Optional[str] = ""
    min_players: int = 1
    max_players: int = 10
    playing_time: int = 0
    complexity_rating: float = 1.0
    image_url: Optional[str] = None
    game_metadata: Optional[dict] = {}

class GameCreate(GameBase):
    slug: Optional[str] = None

class GameUpdate(BaseModel):
    name: Optional[str]
    description: Optional[str]
    min_players: Optional[int]
    max_players: Optional[int]
    playing_time: Optional[int] = None
    complexity_rating: Optional[float] = None
    image_url: Optional[str] = None
    bgg_id: Optional[int] = None
    game_metadata: Optional[dict] = {}
