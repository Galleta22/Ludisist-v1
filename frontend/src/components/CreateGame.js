import React, { useState } from "react";
import { getToken, parseJwt } from "../services/auth";
import { toast } from "react-toastify";

const API_URL = process.env.REACT_APP_API_URL || "http://localhost:8000";

function ManualCreate({ onCreated, onCancel }) {
  const [form, setForm] = useState({
    name: "",
    description: "",
    min_players: 2,
    max_players: 10,
    playing_time: 60,
    complexity_rating: 1.0,
    image_url: ""
  });

  const handleChange = e => {
    setForm({ ...form, [e.target.name]: e.target.value });
  };

  const handleSubmit = async e => {
    e.preventDefault();
    try {
      const res = await fetch(`${API_URL}/games`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${getToken()}`
        },
        body: JSON.stringify(form)
      });
      if (!res.ok) {
        const errorData = await res.json();
        const msg = typeof errorData.detail === 'object'
          ? JSON.stringify(errorData.detail)
          : (errorData.detail || "Error al crear juego");
        throw new Error(msg);
      }
      toast.success("¡Juego creado correctamente!");
      if (onCreated) onCreated();
    } catch (err) {
      toast.error(err.message || "No tienes permisos o currió un error");
    }
  };

  const handleFileChange = async (e) => {
    const file = e.target.files[0];
    if (!file) return;

    const formData = new FormData();
    formData.append("file", file);

    try {
      const res = await fetch(`${API_URL}/upload`, {
        method: "POST",
        body: formData,
      });

      if (!res.ok) throw new Error("Error al subir imagen");

      const data = await res.json();
      setForm({ ...form, image_url: data.url });
      toast.success("Imagen subida correctamente");
    } catch (error) {
      toast.error("Error al subir la imagen");
    }
  };

  return (
    <form onSubmit={handleSubmit} className="modal-form">
      <div className="form-group">
        <label>Nombre del Juego</label>
        <input type="text" name="name" placeholder="Ej: Catan" value={form.name} onChange={handleChange} required />
      </div>

      <div className="form-group">
        <label>Imagen</label>
        <div style={{ display: 'flex', gap: '1rem', alignItems: 'center' }}>
          <input type="file" accept="image/*" onChange={handleFileChange} style={{ color: '#fff' }} />
          {form.image_url && <span style={{ color: '#4ade80' }}>✓ Subida</span>}
        </div>
        <input type="text" name="image_url" placeholder="O pega una URL..." value={form.image_url} onChange={handleChange} style={{ marginTop: '0.5rem' }} />
      </div>

      <div className="form-group">
        <label>Descripcín</label>
        <textarea name="description" placeholder="Breve reseña del juego..." value={form.description} onChange={handleChange} />
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '1rem' }}>
        <div className="form-group">
          <label>Min Jugadores</label>
          <input type="number" name="min_players" value={form.min_players} onChange={handleChange} required min="1" />
        </div>
        <div className="form-group">
          <label>Max Jugadores</label>
          <input type="number" name="max_players" value={form.max_players} onChange={handleChange} required min="1" />
        </div>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '1rem' }}>
        <div className="form-group">
          <label>Duracin (min)</label>
          <input type="number" name="playing_time" value={form.playing_time} onChange={handleChange} required min="1" />
        </div>
        <div className="form-group">
          <label>Complejidad (1-5)</label>
          <input type="number" name="complexity_rating" value={form.complexity_rating} step="0.1" min="1" max="5" onChange={handleChange} />
        </div>
      </div>

      <div className="modal-actions">
        {onCancel && (
          <button type="button" onClick={onCancel} className="btn-lg btn-secondary">Cancelar</button>
        )}
        <button type="submit" className="btn-lg btn-primary">Crear Juego</button>
      </div>
    </form>
  );
}

function PreviewCard({ detail, onImport, importing }) {
  const getComplexityLabel = (r) => {
    if (!r) return "N/A";
    if (r <= 1.5) return "Baja";
    if (r <= 2.5) return "Media-Baja";
    if (r <= 3.5) return "Media";
    if (r <= 4.5) return "Alta";
    return "Muy Alta";
  };

  return (
    <div style={{
      background: 'rgba(0,0,0,0.2)', borderRadius: '12px', overflow: 'hidden',
      border: '1px solid rgba(255,255,255,0.1)', marginTop: '0.75rem',
    }}>
      {detail.image_url && (
        <img src={detail.image_url} alt={detail.name}
          style={{ width: '100%', height: '180px', objectFit: 'cover' }}
          onError={(e) => { e.target.style.display = 'none' }}
        />
      )}
      <div style={{ padding: '1rem' }}>
        <h3 style={{ margin: '0 0 0.5rem', color: '#f8fafc' }}>{detail.name}</h3>
        <p style={{ color: '#94a3b8', fontSize: '0.85rem', lineHeight: 1.4, margin: '0 0 0.75rem' }}>
          {detail.description ? detail.description.substring(0, 200) + (detail.description.length > 200 ? '...' : '') : 'Sin descripcin'}
        </p>
        <div style={{ display: 'flex', gap: '1rem', flexWrap: 'wrap', marginBottom: '0.75rem', fontSize: '0.85rem' }}>
          <span style={{ color: '#64748b' }}>Jugadores: <strong style={{ color: '#e2e8f0' }}>{detail.min_players}-{detail.max_players}</strong></span>
          <span style={{ color: '#64748b' }}>Duracin: <strong style={{ color: '#e2e8f0' }}>{detail.playing_time}min</strong></span>
          <span style={{ color: '#64748b' }}>Complejidad: <strong style={{ color: '#e2e8f0' }}>{getComplexityLabel(detail.complexity_rating)}</strong></span>
        </div>
        <button
          type="button" className="btn-lg btn-primary"
          onClick={() => onImport(detail.bgg_id)}
          disabled={importing === detail.bgg_id}
          style={{ width: '100%', padding: '0.6rem' }}
        >
          {importing === detail.bgg_id ? "Importando..." : "Importar juego"}
        </button>
      </div>
    </div>
  );
}

function BGGImport({ onCreated, onCancel }) {
  const [searchQuery, setSearchQuery] = useState("");
  const [results, setResults] = useState([]);
  const [searching, setSearching] = useState(false);
  const [importing, setImporting] = useState(null);
  const [preview, setPreview] = useState(null);
  const [loadingPreview, setLoadingPreview] = useState(false);

  const handleSearch = async () => {
    if (!searchQuery.trim()) return;
    setSearching(true);
    setResults([]);
    setPreview(null);
    try {
      const res = await fetch(`${API_URL}/games/bgg/search?query=${encodeURIComponent(searchQuery.trim())}`, {
        headers: { Authorization: `Bearer ${getToken()}` },
      });
      if (!res.ok) {
        const err = await res.json().catch(() => ({}));
        throw new Error(err.detail || "Error al buscar en BGG");
      }
      const data = await res.json();
      setResults(Array.isArray(data) ? data : []);
      if (data.length === 0) toast.info("Sin resultados en BGG");
    } catch (err) {
      toast.error(err.message);
    } finally {
      setSearching(false);
    }
  };

  const handlePreview = async (bggId) => {
    setLoadingPreview(true);
    setPreview(null);
    try {
      const res = await fetch(`${API_URL}/games/bgg-detail/${bggId}`, {
        headers: { Authorization: `Bearer ${getToken()}` },
      });
      if (!res.ok) throw new Error("Error al obtener detalle");
      const data = await res.json();
      setPreview(data);
    } catch (err) {
      toast.error(err.message);
    } finally {
      setLoadingPreview(false);
    }
  };

  const handleImport = async (bggId) => {
    setImporting(bggId);
    try {
      const res = await fetch(`${API_URL}/games/bgg-import/${bggId}`, {
        method: "POST",
        headers: { Authorization: `Bearer ${getToken()}` },
      });
      if (!res.ok) {
        const err = await res.json().catch(() => ({}));
        throw new Error(err.detail || "Error al importar");
      }
      toast.success("¡Juego importado correctamente!");
      if (onCreated) onCreated();
    } catch (err) {
      toast.error(err.message);
    } finally {
      setImporting(null);
    }
  };

  const handleKeyDown = (e) => {
    if (e.key === "Enter") handleSearch();
  };

  return (
    <div className="modal-form">
      <div className="form-group">
        <label>Buscar en BoardGameGeek</label>
        <input
          type="text"
          placeholder="Nombre del juego..."
          value={searchQuery}
          onChange={(e) => setSearchQuery(e.target.value)}
          onKeyDown={handleKeyDown}
          style={{ width: '100%', boxSizing: 'border-box' }}
        />
        <button
          type="button"
          className="btn-lg btn-primary"
          onClick={handleSearch}
          disabled={searching || !searchQuery.trim()}
          style={{ width: '100%', marginTop: '0.5rem' }}
        >
          {searching ? "Buscando..." : "Buscar"}
        </button>
      </div>

      {searchQuery && results.length > 0 && (
        <p style={{ color: '#64748b', fontSize: '0.85rem', margin: '0 0 0.5rem' }}>
          Resultados para "<strong style={{ color: '#94a3b8' }}>{searchQuery}</strong>":
        </p>
      )}

      {results.length > 0 && (
        <div style={{ marginTop: '0.5rem', maxHeight: preview ? '200px' : '350px', overflowY: 'auto' }}>
          {results.map((game, i) => (
            <div
              key={game.bgg_id || i}
              onClick={() => handlePreview(game.bgg_id)}
              style={{
                display: 'flex', justifyContent: 'space-between', alignItems: 'center',
                padding: '0.65rem 0.75rem', borderBottom: '1px solid rgba(255,255,255,0.05)',
                cursor: 'pointer', borderRadius: '6px',
                background: preview?.bgg_id === game.bgg_id ? 'rgba(79,172,254,0.1)' : 'transparent',
              }}
              onMouseEnter={(e) => { if (preview?.bgg_id !== game.bgg_id) e.currentTarget.style.background = 'rgba(255,255,255,0.03)' }}
              onMouseLeave={(e) => { if (preview?.bgg_id !== game.bgg_id) e.currentTarget.style.background = 'transparent' }}
            >
              <div>
                <div style={{ color: '#f8fafc', fontWeight: 600, fontSize: '0.9rem' }}>{game.name}</div>
                <div style={{ color: '#64748b', fontSize: '0.75rem' }}>ID: {game.bgg_id} · {game.year || '?'}</div>
              </div>
              <button
                type="button"
                className="btn-sm btn-primary"
                onClick={(e) => { e.stopPropagation(); handlePreview(game.bgg_id) }}
                style={{ padding: '0.35rem 0.7rem', fontSize: '0.75rem', flexShrink: 0 }}
              >
                {loadingPreview ? "..." : "Ver detalle"}
              </button>
            </div>
          ))}
        </div>
      )}

      {preview && (
        <PreviewCard detail={preview} onImport={handleImport} importing={importing} />
      )}

      <div className="modal-actions" style={{ marginTop: '1rem' }}>
        {onCancel && (
          <button type="button" onClick={onCancel} className="btn-lg btn-secondary">Cancelar</button>
        )}
      </div>
    </div>
  );
}

export default function CreateGame({ onCreated, onCancel }) {
  const [tab, setTab] = useState("manual");
  const userRole = parseJwt(getToken())?.role;
  if (userRole !== "admin" && userRole !== "facilitador") return null;

  return (
    <div>
      <h2 style={{ textAlign: 'center', marginBottom: '1.5rem', color: '#fff' }}>Nuevo Juego</h2>
      <div style={{ display: 'flex', gap: 0, marginBottom: '1.5rem', borderBottom: '2px solid rgba(255,255,255,0.1)' }}>
        <button
          onClick={() => setTab("manual")}
          style={{
            flex: 1, padding: '0.7rem', cursor: 'pointer', border: 'none',
            background: tab === "manual" ? 'rgba(79,172,254,0.15)' : 'transparent',
            color: tab === "manual" ? '#4facfe' : '#94a3b8',
            fontWeight: 600, fontSize: '0.9rem',
            borderBottom: tab === "manual" ? '2px solid #4facfe' : '2px solid transparent',
            marginBottom: '-2px', transition: 'all 0.2s',
          }}
        >
          Crear Manualmente
        </button>
        <button
          onClick={() => setTab("bgg")}
          style={{
            flex: 1, padding: '0.7rem', cursor: 'pointer', border: 'none',
            background: tab === "bgg" ? 'rgba(79,172,254,0.15)' : 'transparent',
            color: tab === "bgg" ? '#4facfe' : '#94a3b8',
            fontWeight: 600, fontSize: '0.9rem',
            borderBottom: tab === "bgg" ? '2px solid #4facfe' : '2px solid transparent',
            marginBottom: '-2px', transition: 'all 0.2s',
          }}
        >
          Importar de BGG
        </button>
      </div>

      {tab === "manual" ? (
        <ManualCreate onCreated={onCreated} onCancel={onCancel} />
      ) : (
        <BGGImport onCreated={onCreated} onCancel={onCancel} />
      )}
    </div>
  );
}
