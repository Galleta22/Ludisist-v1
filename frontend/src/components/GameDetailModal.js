import React from 'react';
import './GameDetailModal.css';

import { getToken } from "../services/auth";

export default function GameDetailModal({ game, onClose, isPlayer, onEdit, onDelete, onRules }) {
    if (!game) return null;
    const token = getToken();

    return (
        <div className="modal-overlay" onClick={(e) => {
            if (e.target.className === 'modal-overlay') onClose();
        }}>
            <div className="modal-content game-detail-modal">
                <button className="close-btn" onClick={onClose}>×</button>

                <div className="detail-layout">
                    <div
                        className="detail-image-container"
                        style={{
                            backgroundImage: `url(${game.image_url || "https://via.placeholder.com/400x250?text=Board+Game"})`
                        }}
                    >
                        <div className="detail-image-blur-overlay"></div>
                        <img
                            src={game.image_url || "https://via.placeholder.com/400x250?text=Board+Game"}
                            alt={game.name}
                            className="detail-image"
                            onError={(e) => { e.target.onerror = null; e.target.src = "https://via.placeholder.com/400x250?text=No+Image" }}
                        />
                    </div>

                    <div className="detail-info">
                        <h2>{game.name}</h2>

                        <div className="badges">
                            <span className="badge-complexity">
                                Complejidad: {game.complexity_rating}/5
                            </span>
                            <span className="badge-time">
                                ⏱ {game.playing_time} min
                            </span>
                            <span className="badge-players">
                                👥 {game.min_players}-{game.max_players}
                            </span>
                        </div>

                        <div className="detail-description">
                            <h3>Descripción</h3>
                            <p>{game.description}</p>
                        </div>

                        <div className="detail-actions">
                            {/* Actions visible only for logged in users */}
                            {token && (
                                <button onClick={() => onRules(game)} className="btn btn-secondary">
                                    Ver Reglas
                                </button>
                            )}

                            {/* Actions of admin/facilitator - only if logged in AND not player */}
                            {token && !isPlayer && (
                                <>
                                    <button onClick={() => onEdit(game)} className="btn btn-primary">
                                        Editar Juego
                                    </button>
                                    <button onClick={() => onDelete(game.id)} className="btn btn-danger">
                                        Eliminar
                                    </button>
                                </>
                            )}

                            {/* Guest Message */}
                            {!token && (
                                <p style={{ color: '#94a3b8', fontStyle: 'italic', marginTop: '1rem' }}>
                                    Inicia sesión para ver reglas y herramientas.
                                </p>
                            )}
                        </div>
                    </div>
                </div>
            </div>
        </div>
    );
}
