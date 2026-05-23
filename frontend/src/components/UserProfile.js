import React from "react";
import { getToken, parseJwt, logout } from "../services/auth";
import { deleteAccount } from "../services/api";
import "./UserProfile.css";

export default function UserProfile() {
    const [showDeleteModal, setShowDeleteModal] = React.useState(false);
    const [passwordConfirm, setPasswordConfirm] = React.useState("");

    const token = getToken();
    const user = token ? parseJwt(token) : null;

    if (!user) return <div className="loading">Cargando perfil...</div>;

    const getRoleLabel = (role) => {
        switch (role) {
            case 'admin': return '🧙‍♂️ Dungeon Master';
            case 'facilitador': return '🌿 Healer';
            default: return '🗡️ Jugador';
        }
    };

    const getRoleClass = (role) => {
        switch (role) {
            case 'admin': return 'dm';
            case 'facilitador': return 'healer';
            default: return 'player';
        }
    };

    const handleDeleteAccount = async () => {
        try {
            await deleteAccount(passwordConfirm);
            logout();
            window.location.href = "/";
        } catch (e) {
            alert(e.message);
        }
    };

    return (
        <div className="profile-container">
            <div className="profile-header-card">
                <div className="avatar-large">
                    {user.sub.charAt(0).toUpperCase()}
                </div>
                <div className="profile-info">
                    <h1>{user.sub}</h1>
                    <span className={`role-badge ${getRoleClass(user.role)}`}>
                        {getRoleLabel(user.role)}
                    </span>
                    <p style={{ color: '#94a3b8', marginTop: '0.5rem' }}>{user.email || "usuario@ludisist.com"}</p>
                </div>
            </div>

            <h2 style={{ marginBottom: '1.5rem', borderBottom: '1px solid #334155', paddingBottom: '0.5rem' }}>
                Estadísticas de Aventura
            </h2>

            <div className="stats-grid">
                <div className="stat-card">
                    <div className="stat-value">0</div>
                    <div className="stat-label">Juegos Visitados</div>
                </div>
                <div className="stat-card">
                    <div className="stat-value">0</div>
                    <div className="stat-label">Reglas Consultadas</div>
                </div>
                <div className="stat-card">
                    <div className="stat-value">Nvl. 1</div>
                    <div className="stat-label">Nivel de Experiencia</div>
                </div>
            </div>

            <div className="construction-notice">
                <h3>🚧 En Construcción</h3>
                <p>Estamos recopilando tus hazañas. Pronto verás aquí tu historial completo de juegos y logros.</p>
            </div>

            <div style={{ marginTop: '3rem', borderTop: '1px solid #334155', paddingTop: '2rem' }}>
                <h3 style={{ color: '#ef4444', marginBottom: '1rem' }}>Zona de Peligro</h3>
                <p style={{ color: '#94a3b8', marginBottom: '1rem' }}>
                    Si decides eliminar tu cuenta, esta se desactivará y perderás acceso inmediatamente.
                </p>
                <button
                    onClick={() => setShowDeleteModal(true)}
                    className="btn-danger-outline"
                    style={{
                        background: 'rgba(239, 68, 68, 0.1)',
                        color: '#ef4444',
                        border: '1px solid rgba(239, 68, 68, 0.3)',
                        padding: '0.8rem 1.5rem',
                        borderRadius: '8px',
                        cursor: 'pointer',
                        fontWeight: '600',
                        fontSize: '0.9rem'
                    }}
                >
                    ⚠️ Solicitar Baja de Cuenta
                </button>
            </div>

            {/* Modal de Confirmación */}
            {showDeleteModal && (
                <div className="modal-overlay">
                    <div className="modal-content" style={{ borderColor: '#ef4444', background: '#1e293b' }}>
                        <h2 style={{ color: '#ef4444', marginTop: 0 }}>¿Estás seguro?</h2>
                        <p style={{ color: '#cbd5e1', marginBottom: '1.5rem' }}>
                            Esta acción desactivará tu cuenta. Para confirmar, por favor ingresa tu contraseña.
                        </p>

                        <input
                            type="password"
                            placeholder="Contraseña actual"
                            className="form-control"
                            value={passwordConfirm}
                            onChange={(e) => setPasswordConfirm(e.target.value)}
                            style={{
                                width: '100%',
                                padding: '0.8rem',
                                marginBottom: '1rem',
                                background: '#0f172a',
                                border: '1px solid #334155',
                                color: 'white',
                                borderRadius: '6px'
                            }}
                        />

                        <div className="modal-actions" style={{ display: 'flex', justifyContent: 'flex-end', gap: '1rem' }}>
                            <button
                                className="btn-secondary"
                                onClick={() => { setShowDeleteModal(false); setPasswordConfirm(''); }}
                                style={{ padding: '0.6rem 1.2rem', cursor: 'pointer' }}
                            >
                                Cancelar
                            </button>
                            <button
                                className="btn-danger"
                                onClick={handleDeleteAccount}
                                disabled={!passwordConfirm}
                                style={{
                                    background: '#ef4444',
                                    color: 'white',
                                    border: 'none',
                                    padding: '0.6rem 1.2rem',
                                    borderRadius: '6px',
                                    cursor: 'pointer',
                                    opacity: !passwordConfirm ? 0.5 : 1
                                }}
                            >
                                Confirmar Baja
                            </button>
                        </div>
                    </div>
                </div>
            )}
        </div>
    );
}
