from sqlalchemy import Column, String, Integer, Float, DateTime, Boolean, ForeignKey, JSON, Text, Numeric, Date
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
import uuid
from app.database.base import Base

# ==================== USERS ====================
class User(Base):
    __tablename__ = "users"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    username = Column(String(100), unique=True, index=True, nullable=False)
    email = Column(String(100), unique=True, index=True, nullable=False)
    password = Column(String(255), nullable=False)
    role = Column(String(20), default="player", nullable=False)  # admin, facilitador, player
    experience_level = Column(String(20), default="beginner")  # beginner, intermediate, expert
    preferences = Column(JSON, default={})  # favoritas, tiempo max, etc
    stats = Column(JSON, default={})  # juegos jugados, categorías favoritas
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, server_default=func.now())
    last_active = Column(DateTime, server_default=func.now(), onupdate=func.now())
    
    # Relaciones
    game_session_associations = relationship(
        "UserGameSession", back_populates="user"
    )
    recommendations = relationship("UserRecommendation", back_populates="user")
    ai_interactions = relationship("AIInteraction", back_populates="user")


# ==================== GAME CATEGORIES ====================
class GameCategory(Base):
    __tablename__ = "game_categories"
    
    id = Column(Integer, primary_key=True)
    name = Column(String(100), unique=True, nullable=False)
    slug = Column(String(100), unique=True, nullable=False, index=True)
    description = Column(Text)
    icon_url = Column(String(255))
    created_at = Column(DateTime, server_default=func.now())
    
    # Relaciones
    games = relationship("Game", secondary="game_category_mapping", back_populates="categories")


# ==================== GAMES ====================
class Game(Base):
    __tablename__ = "games"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name = Column(String(255), nullable=False, index=True)
    slug = Column(String(255), unique=True, nullable=False, index=True)
    description = Column(Text)
    bgg_id = Column(Integer, unique=True, nullable=True)  # BoardGameGeek ID
    min_players = Column(Integer, default=1)
    max_players = Column(Integer, default=10)
    min_age = Column(Integer)
    playing_time = Column(Integer)  # minutos
    complexity_rating = Column(Float, default=1.0)  # 1.0-5.0
    image_url = Column(String(255))
    game_metadata = Column(JSON, default={})  # datos BGG, mecánicas, etc
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())
    
    # Relaciones
    rules = relationship("GameRule", back_populates="game", cascade="all, delete-orphan")
    categories = relationship("GameCategory", secondary="game_category_mapping", back_populates="games")
    inventory = relationship("CafeInventory", back_populates="game", cascade="all, delete-orphan")
    sessions = relationship("GameSession", back_populates="game", cascade="all, delete-orphan")
    recommendations = relationship("UserRecommendation", back_populates="game", cascade="all, delete-orphan")


# ==================== GAME CATEGORY MAPPING (Many-to-Many) ====================
class GameCategoryMapping(Base):
    __tablename__ = "game_category_mapping"
    
    game_id = Column(UUID(as_uuid=True), ForeignKey("games.id"), primary_key=True)
    category_id = Column(Integer, ForeignKey("game_categories.id"), primary_key=True)


# ==================== GAME RULES ====================
class GameRule(Base):
    __tablename__ = "game_rules"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    game_id = Column(UUID(as_uuid=True), ForeignKey("games.id"), nullable=False, index=True)
    rule_type = Column(String(50), nullable=False)  # setup, gameplay, scoring, faq, quick_start
    title = Column(String(255), nullable=False)
    content = Column(Text, nullable=False)
    ai_processed_content = Column(Text)  # DeepSeek procesado para búsqueda
    keywords = Column(JSON, default=[])  # búsqueda semántica
    difficulty_level = Column(Integer, default=1)  # 1-5 complejidad
    order = Column(Integer, default=0)  # para ordenar reglas
    is_official = Column(Boolean, default=True)  # True = regla oficial del juego, False = regla casera
    source = Column(String(50), default="bgg")  # bgg, admin, house, community
    added_by_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=True)  # quien agregó/modificó
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())
    
    # Relaciones
    game = relationship("Game", back_populates="rules")
    added_by = relationship("User", foreign_keys=[added_by_id])


# ==================== CAFE INVENTORY ====================
class CafeInventory(Base):
    __tablename__ = "cafe_inventory"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    game_id = Column(UUID(as_uuid=True), ForeignKey("games.id"), nullable=False, index=True)
    copies_available = Column(Integer, default=1)
    copies_total = Column(Integer, default=1)
    condition = Column(String(20), default="excellent")  # excellent, good, fair, poor
    location = Column(String(100))  # Estante A-3, Bodega, etc
    last_played = Column(DateTime)
    total_plays = Column(Integer, default=0)
    maintenance_notes = Column(Text)
    purchase_date = Column(Date)
    purchase_price = Column(Numeric(10, 2))
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())
    
    # Relaciones
    game = relationship("Game", back_populates="inventory")


# ==================== TABLES (Mesas del Café) ====================
class Table(Base):
    __tablename__ = "tables"
    
    id = Column(Integer, primary_key=True)
    table_number = Column(Integer, unique=True, nullable=False)
    capacity = Column(Integer, nullable=False)
    is_available = Column(Boolean, default=True)
    current_session_id = Column(UUID(as_uuid=True), ForeignKey("game_sessions.id"), nullable=True)
    reserved_until = Column(DateTime)
    location = Column(String(100))  # Zona A, Zona B, etc
    amenities = Column(JSON, default=[])  # Toma de corriente, Sillas premium, etc
    created_at = Column(DateTime, server_default=func.now())


# ==================== USER_GAME_SESSION (Many-to-Many) ====================
class UserGameSession(Base):
    __tablename__ = "user_game_session"
    
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), primary_key=True)
    session_id = Column(UUID(as_uuid=True), ForeignKey("game_sessions.id"), primary_key=True)

    user = relationship("User", back_populates="game_session_associations")
    game_session = relationship("GameSession", back_populates="user_associations")


# ==================== GAME SESSIONS ====================
class GameSession(Base):
    __tablename__ = "game_sessions"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    game_id = Column(UUID(as_uuid=True), ForeignKey("games.id"), nullable=False, index=True)
    table_id = Column(Integer, ForeignKey("tables.id"), nullable=True)
    cafe_location = Column(String(100), default="Monster Dojo")
    players = Column(JSON)  # [{user_id, username, score}]
    facilitator_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=True)
    start_time = Column(DateTime, nullable=False, server_default=func.now())
    end_time = Column(DateTime)
    rating = Column(Integer)  # 1-5 valoración partida
    feedback = Column(Text)
    table_number = Column(Integer)
    facilitator_notes = Column(Text)
    is_completed = Column(Boolean, default=False)
    created_at = Column(DateTime, server_default=func.now())
    
    # Relaciones
    game = relationship("Game", back_populates="sessions")
    table = relationship("Table", foreign_keys=[table_id])
    facilitator = relationship("User", foreign_keys=[facilitator_id])
    user_associations = relationship(
        "UserGameSession", back_populates="game_session", cascade="all, delete-orphan"
    )
    ai_interactions = relationship("AIInteraction", back_populates="session", cascade="all, delete-orphan")


# ==================== AI INTERACTIONS ====================
class AIInteraction(Base):
    __tablename__ = "ai_interactions"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    session_id = Column(UUID(as_uuid=True), ForeignKey("game_sessions.id"), nullable=True, index=True)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False, index=True)
    game_id = Column(UUID(as_uuid=True), ForeignKey("games.id"), nullable=True, index=True)
    query = Column(Text, nullable=False)
    response = Column(Text, nullable=False)
    context = Column(JSON, default={})  # regla_id, session_id, etc
    response_time_ms = Column(Integer)
    was_helpful = Column(Boolean, nullable=True)
    feedback = Column(Text)
    model_used = Column(String(50), default="gemma4")
    created_at = Column(DateTime, server_default=func.now(), index=True)
    
    # Relaciones
    user = relationship("User", back_populates="ai_interactions")
    session = relationship("GameSession", back_populates="ai_interactions")


# ==================== USER RECOMMENDATIONS ====================
class UserRecommendation(Base):
    __tablename__ = "user_recommendations"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False, index=True)
    game_id = Column(UUID(as_uuid=True), ForeignKey("games.id"), nullable=False, index=True)
    recommendation_type = Column(String(50), nullable=False)  # collaborative, content-based, hybrid
    score = Column(Float, nullable=False)  # 0.0-1.0
    reason = Column(Text)
    generated_at = Column(DateTime, server_default=func.now())
    was_accepted = Column(Boolean, nullable=True)
    
    # Relaciones
    user = relationship("User", back_populates="recommendations")
    game = relationship("Game", back_populates="recommendations")


# ==================== AUDIT LOG ====================
class AuditLog(Base):
    __tablename__ = "audit_logs"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    timestamp = Column(DateTime, server_default=func.now(), index=True)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=True)
    username = Column(String(100))
    action = Column(String(50), nullable=False, index=True)
    entity_type = Column(String(50), nullable=False, index=True)
    entity_id = Column(String(100))
    entity_name = Column(String(200))
    details = Column(JSON, default={})
    ip_address = Column(String(50))

    user = relationship("User", backref="audit_logs")


# Alias for backward compatibility
Rule = GameRule
