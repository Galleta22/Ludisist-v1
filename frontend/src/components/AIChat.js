import React, { useState, useRef, useEffect } from "react";
import { getToken, parseJwt } from "../services/auth";
import MarkdownRenderer from "./MarkdownRenderer";
import { toast } from "react-toastify";
import "./AIChat.css";

const API_URL = process.env.REACT_APP_API_URL || "http://localhost:8000";

const STORAGE_KEY = "ludisist_chat_messages";

function loadSavedMessages() {
    try {
        const saved = sessionStorage.getItem(STORAGE_KEY);
        if (saved) {
            const parsed = JSON.parse(saved);
            if (Array.isArray(parsed) && parsed.length > 0) return parsed;
        }
    } catch {}
    return [
        {
            role: "ai",
            text: "¡Hola! Soy el asistente de Ludisist. Puedes preguntarme sobre reglas de juegos, recomendaciones o lo que necesites.",
        },
    ];
}

export default function AIChat() {
    const [messages, setMessages] = useState(loadSavedMessages);
    const [input, setInput] = useState("");
    const [loading, setLoading] = useState(false);
    const messagesEndRef = useRef(null);
    const inputRef = useRef(null);

    const token = getToken();
    const user = token ? parseJwt(token) : null;

    useEffect(() => {
        try { sessionStorage.setItem(STORAGE_KEY, JSON.stringify(messages)); } catch {}
    }, [messages]);

    useEffect(() => {
        messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
    }, [messages]);

    useEffect(() => {
        inputRef.current?.focus();
    }, []);

    const sendMessage = async () => {
        const text = input.trim();
        if (!text || loading) return;

        setInput("");
        setMessages(prev => [...prev, { role: "user", text }]);
        setLoading(true);

        try {
            const res = await fetch(`${API_URL}/ai/query`, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json",
                    Authorization: `Bearer ${token}`,
                },
                body: JSON.stringify({ query: text }),
            });

            if (!res.ok) {
                const err = await res.json().catch(() => ({ detail: "Error de conexión" }));
                throw new Error(err.detail || "Error al consultar");
            }

            const data = await res.json();
            setMessages(prev => [...prev, { role: "ai", text: data.response }]);
        } catch (err) {
            toast.error(err.message);
            setMessages(prev => [
                ...prev,
                { role: "ai", text: `⚠️ Error: ${err.message}` },
            ]);
        } finally {
            setLoading(false);
        }
    };

    const handleKeyDown = (e) => {
        if (e.key === "Enter" && !e.shiftKey) {
            e.preventDefault();
            sendMessage();
        }
    };

    return (
        <div className="ai-chat-container">
            <div className="chat-header">
                <div className="chat-header-info">
                    <span className="chat-icon">🤖</span>
                    <div>
                        <h2>Asistente IA</h2>
                        <p className="chat-subtitle">
                            {user?.sub || "Usuario"} · {user?.role || "invitado"}
                        </p>
                    </div>
                </div>
                <span className="model-badge">Ollama (gemma4)</span>
            </div>

            <div className="chat-messages">
                {messages.map((msg, i) => (
                    <div key={i} className={`message-row ${msg.role === "user" ? "user" : "ai"}`}>
                        <div className={`message-bubble ${msg.role === "user" ? "user-bubble" : "ai-bubble"}`}>
                            {msg.role === "ai" ? (
                                <MarkdownRenderer content={msg.text} />
                            ) : (
                                <p style={{ margin: 0 }}>{msg.text}</p>
                            )}
                        </div>
                    </div>
                ))}

                {loading && (
                    <div className="message-row ai">
                        <div className="message-bubble ai-bubble">
                            <div className="typing-indicator">
                                <span></span><span></span><span></span>
                            </div>
                        </div>
                    </div>
                )}

                <div ref={messagesEndRef} />
            </div>

            <div className="chat-input-bar">
                <input
                    ref={inputRef}
                    type="text"
                    className="chat-input"
                    placeholder="Escribe tu pregunta..."
                    value={input}
                    onChange={(e) => setInput(e.target.value)}
                    onKeyDown={handleKeyDown}
                    disabled={loading}
                />
                <button
                    className="chat-send-btn"
                    onClick={sendMessage}
                    disabled={loading || !input.trim()}
                >
                    {loading ? "..." : "Enviar"}
                </button>
            </div>
        </div>
    );
}
