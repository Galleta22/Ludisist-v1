import React, { useEffect, useState } from "react";
import { getToken } from "../services/auth";
import { getRules, createRule, updateRule, deleteRule } from "../services/api";
import RuleForm from "./RuleForm";
import MarkdownRenderer from "./MarkdownRenderer";
import { toast } from "react-toastify";
import "./Reglas.css";

const RULE_TYPE_LABELS = {
    setup: "Preparación",
    gameplay: "Jugabilidad",
    scoring: "Puntuación",
    faq: "FAQ",
    quick_start: "Inicio Rápido",
};

const RULE_TYPE_COLORS = {
    setup: "#22c55e",
    gameplay: "#3b82f6",
    scoring: "#f59e0b",
    faq: "#a855f7",
    quick_start: "#ec4899",
};

const SOURCE_LABELS = {
    bgg: "BGG",
    admin: "Admin",
    house: "Casera",
    community: "Comunidad",
};

export default function Reglas() {
    const [rules, setRules] = useState([]);
    const [games, setGames] = useState([]);
    const [loading, setLoading] = useState(true);
    const [showForm, setShowForm] = useState(false);
    const [editingRule, setEditingRule] = useState(null);
    const [searchTerm, setSearchTerm] = useState("");
    const [selectedGameId, setSelectedGameId] = useState("");
    const [expandedIds, setExpandedIds] = useState(new Set());

    const fetchData = async () => {
        try {
            const token = getToken();
            const headers = { Authorization: `Bearer ${token}` };
            const validBaseUrl = process.env.REACT_APP_API_URL || "http://127.0.0.1:8000";

            const [rulesRes, gamesRes] = await Promise.all([
                fetch(`${validBaseUrl}/rules`, { headers }),
                fetch(`${validBaseUrl}/games`, { headers })
            ]);

            const rulesData = await rulesRes.json();
            const gamesData = await gamesRes.json();

            setRules(Array.isArray(rulesData) ? rulesData : []);
            setGames(Array.isArray(gamesData) ? gamesData : []);
        } catch (error) {
            console.error("Error fetching rules/games", error);
            toast.error("Error al cargar datos");
        } finally {
            setLoading(false);
        }
    };

    useEffect(() => {
        fetchData();
    }, []);

    const handleCreate = async (formData) => {
        try {
            await createRule(formData);
            toast.success("¡Regla creada!");
            setShowForm(false);
            fetchData();
        } catch (err) {
            toast.error(err.message);
        }
    };

    const handleUpdate = async (formData) => {
        try {
            await updateRule(editingRule.id, formData);
            toast.success("¡Regla actualizada!");
            setEditingRule(null);
            fetchData();
        } catch (err) {
            toast.error(err.message);
        }
    };

    const handleDelete = async (ruleId) => {
        if (!window.confirm("¿Seguro que deseas eliminar esta regla?")) return;
        try {
            await deleteRule(ruleId);
            toast.success("Regla eliminada");
            fetchData();
        } catch (err) {
            toast.error(err.message);
        }
    };

    const toggleExpand = (ruleId) => {
        setExpandedIds(prev => {
            const next = new Set(prev);
            if (next.has(ruleId)) next.delete(ruleId);
            else next.add(ruleId);
            return next;
        });
    };

    // Filter rules based on search term and selected game
    const filteredRules = rules.filter(rule => {
        const matchesSearch = searchTerm === "" ||
            rule.title.toLowerCase().includes(searchTerm.toLowerCase()) ||
            rule.content.toLowerCase().includes(searchTerm.toLowerCase());
        const matchesGame = selectedGameId === "" || rule.game_id === selectedGameId;
        return matchesSearch && matchesGame;
    });

    // Group filtered rules by game
    const rulesByGame = games.map(game => {
        return {
            ...game,
            gameRules: filteredRules.filter(r => r.game_id === game.id)
        };
    }).filter(g => g.gameRules.length > 0);

    // Get game name by id
    const getGameName = (gameId) => {
        const game = games.find(g => g.id === gameId);
        return game ? game.name : "Juego Desconocido";
    };

    // Helper to check role
    const parseJwt = (token) => {
        try {
            return JSON.parse(atob(token.split('.')[1]));
        } catch (e) {
            return null;
        }
    };

    const token = getToken();
    const user = token ? parseJwt(token) : null;
    const isPlayer = user?.role === 'player';

    if (!token) {
        return (
            <div className="reglas-container" style={{ textAlign: 'center', padding: '4rem 2rem' }}>
                <div style={{ maxWidth: '600px', margin: '0 auto', background: '#1e293b', padding: '3rem', borderRadius: '16px', border: '1px solid #334155' }}>
                    <h2 style={{ fontSize: '2.5rem', marginBottom: '1.5rem', color: '#60a5fa' }}>👋 ¡Hola, Jugador!</h2>
                    <p style={{ fontSize: '1.2rem', color: '#cbd5e1', marginBottom: '1rem', lineHeight: '1.6' }}>
                        Para ver los reglamentos detallados y acceder a funciones exclusivas, te invitamos a unirte a nuestra comunidad.
                    </p>
                    <p style={{ fontSize: '1rem', color: '#94a3b8', marginBottom: '2rem', fontStyle: 'italic' }}>
                        🚀 Próximamente: ¡Un asistente de IA que te enseñará a jugar!
                    </p>
                    <div style={{ display: 'flex', gap: '1rem', justifyContent: 'center' }}>
                        <a href="/login" className="btn-primary" style={{ padding: '0.8rem 2rem', textDecoration: 'none', display: 'inline-block', borderRadius: '50px' }}>
                            Crear Cuenta o Iniciar Sesión
                        </a>
                    </div>
                </div>
            </div>
        );
    }

    return (
        <div className="reglas-container">
            <div className="reglas-header">
                <div>
                    <h2>Reglamento de Juegos</h2>
                    <p>Consulta las reglas específicas para cada juego de nuestra colección.</p>
                </div>
                {!isPlayer && (
                    <button className="btn-primary btn-nueva-regla" onClick={() => setShowForm(true)}>
                        + Nueva Regla
                    </button>
                )}
            </div>

            {/* Search and Filter Controls */}
            <div className="search-filter-bar">
                <input
                    type="text"
                    placeholder="🔍 Buscar en reglas..."
                    className="search-input"
                    value={searchTerm}
                    onChange={(e) => setSearchTerm(e.target.value)}
                />
                <select
                    className="game-filter"
                    value={selectedGameId}
                    onChange={(e) => setSelectedGameId(e.target.value)}
                >
                    <option value="">Todos los juegos</option>
                    {games.map(g => (
                        <option key={g.id} value={g.id}>{g.name}</option>
                    ))}
                </select>
                {(searchTerm || selectedGameId) && (
                    <button
                        className="clear-filters-btn"
                        onClick={() => { setSearchTerm(""); setSelectedGameId(""); }}
                    >
                        ✕ Limpiar
                    </button>
                )}
            </div>

            {/* Create Modal */}
            {showForm && (
                <div className="modal-overlay" onClick={(e) => {
                    if (e.target.className === 'modal-overlay') setShowForm(false);
                }}>
                    <div className="modal-content">
                        <RuleForm
                            games={games}
                            onSave={handleCreate}
                            onCancel={() => setShowForm(false)}
                        />
                    </div>
                </div>
            )}

            {/* Edit Modal */}
            {editingRule && (
                <div className="modal-overlay" onClick={(e) => {
                    if (e.target.className === 'modal-overlay') setEditingRule(null);
                }}>
                    <div className="modal-content">
                        <RuleForm
                            rule={editingRule}
                            games={games}
                            onSave={handleUpdate}
                            onCancel={() => setEditingRule(null)}
                        />
                    </div>
                </div>
            )}

            {loading ? (
                <div className="loading">Cargando reglamento...</div>
            ) : (
                <div className="rules-grid">
                    {rulesByGame.map(game => (
                        <div key={game.id} className="rule-card">
                            <div className="rule-card-header">
                                <h3>{game.name}</h3>
                                <span className="rule-count">{game.gameRules.length} Reglas</span>
                            </div>
                            <div className="rule-list">
                                {game.gameRules.map(rule => {
                                    const isExpanded = expandedIds.has(rule.id);
                                    const typeColor = RULE_TYPE_COLORS[rule.rule_type] || "#a855f7";
                                    return (
                                        <div key={rule.id} className="rule-item-card">
                                            <div
                                                className="rule-item-header"
                                                onClick={() => toggleExpand(rule.id)}
                                            >
                                                <div className="rule-item-header-left">
                                                    <span
                                                        className="expand-icon"
                                                        style={{ transform: isExpanded ? "rotate(90deg)" : "rotate(0deg)" }}
                                                    >
                                                        ▶
                                                    </span>
                                                    <strong>{rule.title}</strong>
                                                    <span
                                                        className="rule-type-badge"
                                                        style={{
                                                            background: typeColor + "22",
                                                            color: typeColor,
                                                            border: `1px solid ${typeColor}44`,
                                                        }}
                                                    >
                                                        {RULE_TYPE_LABELS[rule.rule_type] || rule.rule_type}
                                                    </span>
                                                    {rule.is_official === false && (
                                                        <span className="house-rule-badge">
                                                            {SOURCE_LABELS[rule.source] || "Casera"}
                                                        </span>
                                                    )}
                                                </div>
                                                {!isPlayer && (
                                                    <div className="rule-actions" onClick={e => e.stopPropagation()}>
                                                        <button
                                                            className="btn-edit"
                                                            onClick={() => setEditingRule(rule)}
                                                            title="Editar"
                                                        >
                                                            ✏️
                                                        </button>
                                                        <button
                                                            className="btn-delete"
                                                            onClick={() => handleDelete(rule.id)}
                                                            title="Eliminar"
                                                        >
                                                            🗑️
                                                        </button>
                                                    </div>
                                                )}
                                            </div>
                                            {isExpanded && (
                                                <div className="rule-item-body">
                                                    <MarkdownRenderer content={rule.content} />
                                                </div>
                                            )}
                                        </div>
                                    );
                                })}
                            </div>
                        </div>
                    ))}

                    {rulesByGame.length === 0 && (
                        <div className="no-rules">
                            {searchTerm || selectedGameId
                                ? "No se encontraron reglas con esos filtros."
                                : "No hay reglas registradas aún. ¡Crea la primera!"}
                        </div>
                    )}
                </div>
            )}
        </div>
    );
}
