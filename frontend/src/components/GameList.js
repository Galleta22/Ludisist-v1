import React, { useEffect, useState } from "react";
import { getGames, deleteGame, getRules } from "../services/api";
import { getToken, parseJwt } from "../services/auth";
import EditGame from "./EditGame";
import CreateGame from "./CreateGame";
import GameRulesModal from "./GameRulesModal";
import GameDetailModal from "./GameDetailModal";
import { toast } from "react-toastify";
import "./GameList.css";

const API_URL = process.env.REACT_APP_API_URL || "http://localhost:8000";

export default function GameList() {
  const [games, setGames] = useState([]);
  const [rules, setRules] = useState([]);
  const [editingGame, setEditingGame] = useState(null);
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [syncing, setSyncing] = useState(false);
  const [syncProgress, setSyncProgress] = useState(0);
  const [syncTotal, setSyncTotal] = useState(0);
  const [searchTerm, setSearchTerm] = useState("");
  const [rulesGame, setRulesGame] = useState(null);
  const [selectedGame, setSelectedGame] = useState(null);
  const [sortOption, setSortOption] = useState("name_asc");
  const [showSyncModal, setShowSyncModal] = useState(false);
  const [selectedSyncIds, setSelectedSyncIds] = useState({});

  const token = getToken();
  const user = token ? parseJwt(token) : null;
  const isLoggedIn = !!token;
  const userRole = user?.role || null;
  // If not logged in, they are not a "player" in system sense, but a guest. 
  // isPlayer is used to hide admin buttons. 
  // We need a specific check for hiding ALL buttons for guests.
  const isGuest = !isLoggedIn;
  const isPlayer = userRole === 'player';

  const fetchGames = async () => {
    try {
      const data = await getGames();
      setGames(Array.isArray(data) ? data : []);
    } catch (error) {
      console.error("Fetch games error:", error);
      toast.error("Error al cargar juegos");
      setGames([]);
    }
  };

  const fetchRules = async () => {
    try {
      const data = await getRules();
      setRules(Array.isArray(data) ? data : []);
    } catch (error) {
      console.error("Fetch rules error:", error);
    }
  };

  const getRuleCount = (gameId) => {
    return rules.filter(r => r.game_id === gameId).length;
  };

  useEffect(() => {
    fetchGames();
    fetchRules();
  }, []);

  const openSyncModal = () => {
    const initialSelected = {};
    games.forEach(g => { if (g.bgg_id) initialSelected[g.id] = true; });
    setSelectedSyncIds(initialSelected);
    setShowSyncModal(true);
  };

  const toggleSyncSelection = (id) => {
    setSelectedSyncIds(prev => ({ ...prev, [id]: !prev[id] }));
  };

  const selectAllSync = () => {
    const all = {};
    games.forEach(g => { if (g.bgg_id) all[g.id] = true; });
    setSelectedSyncIds(all);
  };

  const deselectAllSync = () => {
    setSelectedSyncIds({});
  };

  const runSyncSelected = async () => {
    const ids = Object.entries(selectedSyncIds).filter(([, v]) => v).map(([k]) => k);
    if (ids.length === 0) {
      toast.info("Seleccioná al menos un juego");
      return;
    }
    setSyncing(true);
    setSyncProgress(0);
    setSyncTotal(ids.length);
    try {
      const res = await fetch(`${API_URL}/games/bgg-sync-selected`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${getToken()}`
        },
        body: JSON.stringify({ game_ids: ids })
      });
      if (!res.ok) throw new Error("Error en sincronización");
      const result = await res.json();
      if (result.success) {
        toast.success(`${result.success.length} de ${ids.length} juegos sincronizados`);
        if (result.errors && result.errors.length > 0) {
          result.errors.forEach(e => console.warn(`Sync error: ${e.name || e.id} - ${e.error}`));
        }
      }
    } catch (err) {
      toast.error(err.message || "Error al sincronizar");
    }
    fetchGames();
    setSyncing(false);
    setShowSyncModal(false);
  };

  const handleDelete = async (id) => {
    if (!window.confirm("¿Seguro que deseas eliminar este juego?")) return;
    try {
      await deleteGame(id);
      toast.success("Juego eliminado");
      fetchGames();
    } catch (error) {
      console.error(error);
      toast.error(error.message || "Error al eliminar");
    }
  };

  const getGameImage = (game) => {
    return game.image_url || "https://via.placeholder.com/400x250?text=Board+Game";
  };

  const getComplexityLabel = (rating) => {
    if (!rating) return "N/A";
    if (rating <= 1.5) return "Baja";
    if (rating <= 2.5) return "Media - Baja";
    if (rating <= 3.5) return "Media";
    if (rating <= 4.5) return "Alta";
    return "Muy Alta";
  };

  const filteredGames = games
    .filter((g) => g.name.toLowerCase().includes(searchTerm.toLowerCase()))
    .sort((a, b) => {
      switch (sortOption) {
        case "name_asc":
          return a.name.localeCompare(b.name);
        case "name_desc":
          return b.name.localeCompare(a.name);
        case "created_desc":
          return new Date(b.created_at) - new Date(a.created_at);
        case "updated_desc":
          return new Date(b.updated_at) - new Date(a.updated_at);
        default:
          return 0;
      }
    });

  return (
    <div className="game-list-container">
      <div className="list-header">
        <div className="header-top-row">
          <h2 style={{ color: 'white', margin: 0 }}>Catálogo</h2>
          <div className="search-wrapper">
            <input
              type="text"
              placeholder="Buscar juegos..."
              className="search-input"
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
            />
            {searchTerm && (
              <button className="search-clear" onClick={() => setSearchTerm("")}>✕</button>
            )}
          </div>
        </div>
        <div className="header-bottom-row">
          <div className="toolbar-group">
            <select className="toolbar-select" value={sortOption} onChange={(e) => setSortOption(e.target.value)}>
              <option value="name_asc">A-Z</option>
              <option value="name_desc">Z-A</option>
              <option value="created_desc">Más Nuevos</option>
              <option value="updated_desc">Recientes (Edición)</option>
            </select>
            {!isGuest && !isPlayer && (
              <>
                <button className="toolbar-btn toolbar-btn-primary" onClick={() => setShowCreateModal(!showCreateModal)}>
                  + Nuevo Juego
                </button>
                <button className="toolbar-btn toolbar-btn-outline" onClick={openSyncModal} disabled={syncing}>
                  {syncing ? `Sincronizando (${syncProgress}/${syncTotal})...` : "Sincronizar con BGG"}
                </button>
              </>
            )}
          </div>
        </div>
      </div>

      {/* Create Modal */}
      {showCreateModal && (
        <div className="modal-overlay" onClick={(e) => {
          if (e.target.className === 'modal-overlay') setShowCreateModal(false);
        }}>
          <div className="modal-content">
            <CreateGame
              onCreated={() => {
                setShowCreateModal(false);
                fetchGames();
              }}
              onCancel={() => setShowCreateModal(false)}
            />
          </div>
        </div>
      )}

      {/* Edit Modal */}
      {editingGame && (
        <div className="modal-overlay" onClick={(e) => {
          if (e.target.className === 'modal-overlay') setEditingGame(null);
        }}>
          <div className="modal-content">
            <EditGame
              game={editingGame}
              onClose={() => setEditingGame(null)}
              onCancel={() => setEditingGame(null)}
              onUpdate={fetchGames}
            />
          </div>
        </div>
      )}

      {/* Rules Modal */}
      {rulesGame && (
        <div className="modal-overlay" onClick={(e) => {
          if (e.target.className === 'modal-overlay') setRulesGame(null);
        }}>
          <div className="modal-content">
            <GameRulesModal
              game={rulesGame}
              onClose={() => setRulesGame(null)}
            />
          </div>
        </div>
      )}

      {/* Detail Modal */}
      <GameDetailModal
        game={selectedGame}
        onClose={() => setSelectedGame(null)}
        isPlayer={isPlayer}
        onEdit={(g) => {
          setSelectedGame(null); // Close detail
          setEditingGame(g);     // Open edit
        }}
        onDelete={(id) => {
          setSelectedGame(null); // Close detail
          handleDelete(id);      // Trigger delete confirmation
        }}
        onRules={(g) => {
          setSelectedGame(null); // Close detail
          setRulesGame(g);       // Open rules
        }}
      />

      {/* Games Grid */}
      <div className="games-grid">
        {filteredGames.map((game) => (
          <div key={game.id} className="game-card" onClick={() => setSelectedGame(game)}>
            <div className="game-image-container">
              <img
                src={getGameImage(game)}
                alt={game.name}
                className="game-image"
                onError={(e) => { e.target.onerror = null; e.target.src = "https://via.placeholder.com/400x250?text=No+Image" }}
              />
            </div>

            <div className="card-content">
              <div className="card-header">
                <h3>{game.name}</h3>
                <span className={`complexity-badge ${game.complexity_rating < 2.5 ? 'baja' : game.complexity_rating < 4 ? 'media' : 'alta'}`}>
                  {getComplexityLabel(game.complexity_rating)}
                </span>
              </div>

              <p className="description">{game.description}</p>

              <div className="game-stats">
                <div className="stat">
                  <span className="label">Jugadores</span>
                  <span className="value">{game.min_players}-{game.max_players}</span>
                </div>
                <div className="stat">
                  <span className="label">Duración</span>
                  <span className="value">{game.playing_time}m</span>
                </div>
              </div>

              <div className="card-actions" onClick={(e) => e.stopPropagation()}>
                {/* Admin Actions */}
                {!isGuest && !isPlayer && (
                  <button
                    onClick={() => setEditingGame(game)}
                    className="btn btn-primary btn-sm"
                  >
                    Editar
                  </button>
                )}

                {/* Rules Button - Only for logged in users */}
                {!isGuest && (
                  <button
                    onClick={() => setRulesGame(game)}
                    className="btn btn-secondary btn-sm"
                  >
                    Reglas de casa ({getRuleCount(game.id)})
                  </button>
                )}

                {/* Admin Actions */}
                {!isGuest && !isPlayer && (
                  <button
                    onClick={() => handleDelete(game.id)}
                    className="btn btn-danger btn-sm"
                  >
                    Eliminar
                  </button>
                )}

                {/* Guest Message (Optional, or just empty) */}
                {isGuest && (
                  <span style={{ fontSize: '0.8rem', color: '#94a3b8', fontStyle: 'italic' }}>
                    Inicia sesión para ver acciones
                  </span>
                )}
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Sync Modal */}
      {showSyncModal && (
        <div className="modal-overlay" onClick={(e) => { if (e.target.className === 'modal-overlay') setShowSyncModal(false); }}>
          <div className="modal-content" style={{ maxWidth: "600px" }}>
            <div className="modal-form">
              <h2>Sincronizar con BGG</h2>
              <p style={{ color: "#94a3b8", marginBottom: "1rem" }}>
                Seleccioná los juegos para actualizar sus datos desde BoardGameGeek
                (imagen, jugadores, duración, complejidad).
              </p>
              <div style={{ display: "flex", gap: "0.5rem", marginBottom: "1rem" }}>
                <button type="button" className="btn btn-secondary btn-sm" onClick={selectAllSync}>Seleccionar todos</button>
                <button type="button" className="btn btn-secondary btn-sm" onClick={deselectAllSync}>Deseleccionar todos</button>
              </div>
              <div style={{ maxHeight: "400px", overflowY: "auto", border: "1px solid #334155", borderRadius: "8px" }}>
                {games.map(g => (
                  <label key={g.id} style={{
                    display: "flex", alignItems: "center", gap: "0.75rem",
                    padding: "0.6rem 0.75rem", cursor: "pointer",
                    borderBottom: "1px solid #1e293b",
                    opacity: g.bgg_id ? 1 : 0.4,
                    background: selectedSyncIds[g.id] ? "#1e293b" : "transparent"
                  }}>
                    <input
                      type="checkbox"
                      checked={!!selectedSyncIds[g.id]}
                      onChange={() => toggleSyncSelection(g.id)}
                      disabled={!g.bgg_id}
                    />
                    {g.image_url && (
                      <img src={g.image_url} alt="" style={{ width: "40px", height: "40px", objectFit: "cover", borderRadius: "4px" }}
                        onError={(e) => e.target.style.display = "none"}
                      />
                    )}
                    <div style={{ flex: 1 }}>
                      <span style={{ color: "#fff" }}>{g.name}</span>
                      <small style={{ color: "#64748b", marginLeft: "0.5rem" }}>
                        {g.bgg_id ? `BGG: ${g.bgg_id}` : "Sin vínculo BGG"}
                      </small>
                    </div>
                  </label>
                ))}
              </div>
              <div className="modal-actions" style={{ marginTop: "1rem" }}>
                <button type="button" onClick={() => setShowSyncModal(false)} className="btn-lg btn-secondary">
                  Cancelar
                </button>
                <button type="button" onClick={runSyncSelected} className="btn-lg btn-primary" disabled={syncing}>
                  {syncing ? `Sincronizando (${syncProgress}/${syncTotal})...` : "Sincronizar seleccionados"}
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
