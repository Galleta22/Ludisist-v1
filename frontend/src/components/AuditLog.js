import React, { useState, useEffect } from "react";
import { getToken } from "../services/auth";
import { toast } from "react-toastify";
import "./AuditLog.css";

export default function AuditLog() {
    const [logs, setLogs] = useState([]);
    const [summary, setSummary] = useState(null);
    const [loading, setLoading] = useState(true);
    const [filters, setFilters] = useState({
        entity_type: "",
        action: "",
        days: 7
    });

    const fetchLogs = async () => {
        try {
            const token = getToken();
            const params = new URLSearchParams();
            if (filters.entity_type) params.append("entity_type", filters.entity_type);
            if (filters.action) params.append("action", filters.action);
            params.append("days", filters.days);

            const baseUrl = process.env.REACT_APP_API_URL || "http://127.0.0.1:8000";
            const response = await fetch(`${baseUrl}/audit-logs?${params}`, {
                headers: { Authorization: `Bearer ${token}` }
            });

            if (!response.ok) throw new Error("Error al cargar logs");
            const data = await response.json();
            setLogs(data);
        } catch (err) {
            toast.error(err.message);
        } finally {
            setLoading(false);
        }
    };

    const fetchSummary = async () => {
        try {
            const token = getToken();
            const baseUrl = process.env.REACT_APP_API_URL || "http://127.0.0.1:8000";
            const response = await fetch(`${baseUrl}/audit-logs/summary?days=1`, {
                headers: { Authorization: `Bearer ${token}` }
            });

            if (response.ok) {
                const data = await response.json();
                setSummary(data);
            }
        } catch (err) {
            console.error("Error fetching summary:", err);
        }
    };

    useEffect(() => {
        fetchLogs();
        fetchSummary();
    }, [filters]);

    const handleExport = async () => {
        try {
            const token = getToken();
            const params = new URLSearchParams();
            if (filters.entity_type) params.append("entity_type", filters.entity_type);
            if (filters.action) params.append("action", filters.action);
            params.append("days", filters.days);

            const baseUrl = process.env.REACT_APP_API_URL || "http://127.0.0.1:8000";
            const response = await fetch(`${baseUrl}/audit-logs/export-pdf?${params}`, {
                headers: { Authorization: `Bearer ${token}` }
            });

            if (!response.ok) throw new Error("Error al exportar PDF");

            // Create blob and download
            const blob = await response.blob();
            const url = window.URL.createObjectURL(blob);
            const a = document.createElement("a");
            a.href = url;
            a.download = `reporte_ludisist_${new Date().toISOString().slice(0, 10)}.pdf`;
            document.body.appendChild(a);
            a.click();
            window.URL.revokeObjectURL(url);
            document.body.removeChild(a);

            toast.success("Reporte PDF descargado exitosamente");
        } catch (err) {
            toast.error("Error al descargar reporte");
            console.error(err);
        }
    };

    const formatDate = (isoString) => {
        const date = new Date(isoString);
        return date.toLocaleString("es-ES", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit"
        });
    };

    const getActionBadgeClass = (action) => {
        switch (action) {
            case "CREATE": return "badge-success";
            case "UPDATE": return "badge-warning";
            case "DELETE": return "badge-danger";
            case "LOGIN": return "badge-info";
            case "LOGIN_FAILED": return "badge-danger";
            default: return "badge-default";
        }
    };

    const getEntityIcon = (entityType) => {
        switch (entityType) {
            case "Game": return "🎮";
            case "Rule": return "📋";
            case "User": return "👤";
            case "Session": return "🎯";
            default: return "📝";
        }
    };

    return (
        <div className="audit-log-container">
            <div className="audit-header">
                <h2>📊 Historial de Actividad</h2>
                <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                    <p style={{ margin: 0 }}>Registro de todos los cambios del sistema</p>
                    <button onClick={handleExport} className="btn-primary" style={{ fontSize: "0.9rem" }}>
                        📥 Exportar Reporte
                    </button>
                </div>
            </div>

            {/* Summary Cards */}
            {summary && (
                <div className="summary-cards">
                    <div className="summary-card">
                        <span className="summary-label">Hoy</span>
                        <span className="summary-value">
                            {Object.values(summary.actions).reduce((a, b) => a + b, 0)} acciones
                        </span>
                    </div>
                    {Object.entries(summary.actions).map(([action, count]) => (
                        <div key={action} className="summary-card">
                            <span className="summary-label">{action}</span>
                            <span className="summary-value">{count}</span>
                        </div>
                    ))}
                </div>
            )}

            {/* Filters */}
            <div className="filters-bar">
                <select
                    value={filters.entity_type}
                    onChange={(e) => setFilters({ ...filters, entity_type: e.target.value })}
                >
                    <option value="">Todas las entidades</option>
                    <option value="Game">Juegos</option>
                    <option value="Rule">Reglas</option>
                    <option value="User">Usuarios</option>
                    <option value="Session">Sesiones</option>
                </select>

                <select
                    value={filters.action}
                    onChange={(e) => setFilters({ ...filters, action: e.target.value })}
                >
                    <option value="">Todas las acciones</option>
                    <option value="CREATE">Crear</option>
                    <option value="UPDATE">Actualizar</option>
                    <option value="DELETE">Eliminar</option>
                    <option value="LOGIN">Login</option>
                </select>

                <select
                    value={filters.days}
                    onChange={(e) => setFilters({ ...filters, days: parseInt(e.target.value) })}
                >
                    <option value="1">Último día</option>
                    <option value="7">Última semana</option>
                    <option value="30">Último mes</option>
                    <option value="90">Últimos 3 meses</option>
                </select>
            </div>

            {/* Logs Table */}
            {loading ? (
                <div className="loading">Cargando historial...</div>
            ) : (
                <div className="logs-table-container">
                    <table className="logs-table">
                        <thead>
                            <tr>
                                <th>Fecha</th>
                                <th>Usuario</th>
                                <th>Acción</th>
                                <th>Entidad</th>
                                <th>Nombre</th>
                                <th>Detalles</th>
                            </tr>
                        </thead>
                        <tbody>
                            {logs.map(log => (
                                <tr key={log.id}>
                                    <td className="date-cell">{formatDate(log.timestamp)}</td>
                                    <td>{log.username}</td>
                                    <td>
                                        <span className={`action-badge ${getActionBadgeClass(log.action)}`}>
                                            {log.action}
                                        </span>
                                    </td>
                                    <td>
                                        <span className="entity-cell">
                                            {getEntityIcon(log.entity_type)} {log.entity_type}
                                        </span>
                                    </td>
                                    <td className="entity-name">{log.entity_name || "-"}</td>
                                    <td className="details-cell">
                                        {log.details && Object.keys(log.details).length > 0 ? (
                                            <details>
                                                <summary>Ver detalles</summary>
                                                <pre>{JSON.stringify(log.details, null, 2)}</pre>
                                            </details>
                                        ) : "-"}
                                    </td>
                                </tr>
                            ))}
                        </tbody>
                    </table>

                    {logs.length === 0 && (
                        <div className="no-logs">No hay registros para estos filtros.</div>
                    )}
                </div>
            )}
        </div>
    );
}
