from pydantic import BaseModel
from typing import Optional

class RuleBase(BaseModel):
    title: str
    content: str
    rule_type: str = "gameplay"
    game_id: str  # UUID as string
    is_official: bool = True
    source: str = "bgg"

class RuleCreate(RuleBase):
    pass

class RuleUpdate(BaseModel):
    title: Optional[str]
    content: Optional[str]
    rule_type: Optional[str]
    is_official: Optional[bool]
    source: Optional[str]
