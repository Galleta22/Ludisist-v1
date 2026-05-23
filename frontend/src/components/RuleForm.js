import React, { useState, useEffect } from "react";
import "./RuleForm.css";

const SOURCE_OPTIONS = [
    { value: "bgg", label: "Oficial (BGG)" },
    { value: "admin", label: "Admin" },
    { value: "house", label: "Casera (House Rule)" },
    { value: "community", label: "Comunidad" },
];

export default function RuleForm({ rule, games, onSave, onCancel, fixedGameId }) {
    const [form, setForm] = useState({
        title: "",
        content: "",
        rule_type: "gameplay",
        game_id: fixedGameId || "",
        is_official: true,
        source: "bgg",
    });

    useEffect(() => {
        if (rule) {
            setForm({
                title: rule.title || "",
                content: rule.content || "",
                rule_type: rule.rule_type || "gameplay",
                game_id: rule.game_id || fixedGameId || "",
                is_official: rule.is_official !== undefined ? rule.is_official : true,
                source: rule.source || "bgg",
            });
        } else if (fixedGameId) {
            setForm(prev => ({ ...prev, game_id: fixedGameId }));
        }
    }, [rule, fixedGameId]);

    const handleChange = e => {
        const value = e.target.type === 'checkbox' ? e.target.checked : e.target.value;
        setForm({ ...form, [e.target.name]: value });
    };

    const handleSubmit = e => {
        e.preventDefault();
        if (!form.title.trim() || !form.content.trim() || !form.game_id) {
            alert("Por favor completa todos los campos");
            return;
        }
        onSave(form);
    };

    const ruleTypes = [
        { value: "setup", label: "Preparación" },
        { value: "gameplay", label: "Jugabilidad" },
        { value: "scoring", label: "Puntuación" },
        { value: "faq", label: "FAQ" },
        { value: "quick_start", label: "Inicio Rápido" },
    ];

    return (
        <form onSubmit={handleSubmit} className="rule-form">
            <h3>{rule ? "Editar Regla" : "Nueva Regla"}</h3>

            {!fixedGameId && (
                <div className="form-group">
                    <label>Juego</label>
                    <select name="game_id" value={form.game_id} onChange={handleChange} required>
                        <option value="">Selecciona un juego...</option>
                        {games.map(g => (
                            <option key={g.id} value={g.id}>{g.name}</option>
                        ))}
                    </select>
                </div>
            )}

            <div className="form-group">
                <label>Título</label>
                <input
                    type="text"
                    name="title"
                    placeholder="Ej: Cómo ganar puntos"
                    value={form.title}
                    onChange={handleChange}
                    required
                />
            </div>

            <div className="form-group">
                <label>Tipo de Regla</label>
                <select name="rule_type" value={form.rule_type} onChange={handleChange}>
                    {ruleTypes.map(rt => (
                        <option key={rt.value} value={rt.value}>{rt.label}</option>
                    ))}
                </select>
            </div>

            <div className="form-group">
                <label>Origen</label>
                <select name="source" value={form.source} onChange={handleChange}>
                    {SOURCE_OPTIONS.map(so => (
                        <option key={so.value} value={so.value}>{so.label}</option>
                    ))}
                </select>
            </div>

            <div className="form-group" style={{ flexDirection: 'row', alignItems: 'center', gap: '0.75rem' }}>
                <label style={{ margin: 0, display: 'flex', alignItems: 'center', gap: '0.5rem', cursor: 'pointer' }}>
                    <input
                        type="checkbox"
                        name="is_official"
                        checked={form.is_official}
                        onChange={(e) => {
                            setForm({ ...form, is_official: e.target.checked });
                            if (e.target.checked && form.source === "house") {
                                setForm(prev => ({ ...prev, is_official: true, source: "bgg" }));
                            } else if (!e.target.checked && form.source === "bgg") {
                                setForm(prev => ({ ...prev, is_official: false, source: "house" }));
                            }
                        }}
                        style={{ width: '18px', height: '18px' }}
                    />
                    <span>Regla Oficial</span>
                </label>
                <span style={{ fontSize: '0.8rem', color: form.is_official ? '#4ade80' : '#fca5a5' }}>
                    {form.is_official ? "Parte del juego original" : "Regla casera / variante"}
                </span>
            </div>

            <div className="form-group">
                <label>Contenido</label>
                <textarea
                    name="content"
                    placeholder="Describe la regla en detalle..."
                    value={form.content}
                    onChange={handleChange}
                    rows={5}
                    required
                />
            </div>

            <div className="form-actions">
                <button type="button" onClick={onCancel} className="btn-secondary">
                    Cancelar
                </button>
                <button type="submit" className="btn-primary">
                    {rule ? "Guardar Cambios" : "Crear Regla"}
                </button>
            </div>
        </form>
    );
}
