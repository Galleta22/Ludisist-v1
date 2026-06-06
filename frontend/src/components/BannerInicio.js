import React from "react";
import { Link } from "react-router-dom";
import "./BannerInicio.css";

// Import the Hero Image (ensure it's moved to src/assets or referenced correctly)
// For this environment, we'll use the relative path assuming we move it, 
// OR simpler: inline style background or direct import if strict.
// Let's use a specialized CSS class that will load the image.

export default function BannerInicio({ user }) {
  const loggedIn = !!user;
  return (
    <div className="landing-page">
      <div className="hero-section" style={{ backgroundImage: "url(/assets/hero_board_games_banner_1765570274220.png)" }}>
        <div className="hero-overlay"></div>
        <div className="hero-content">
          <h1 className="hero-title">
            Descubre el <span className="text-gradient">Universo de Tablero</span>
          </h1>
          <p className="hero-subtitle">
            Tu compañero inteligente para juegos de mesa. Gestiona tu colección, consulta reglas al instante y lleva tus partidas al siguiente nivel.
          </p>

          <div className="hero-actions">
            <Link to="/juegos" className="btn btn-primary btn-lg glow-effect">
              Explorar Catálogo
            </Link>
            {!loggedIn && (
              <Link to="/login" className="btn btn-outline btn-lg">
                Unirse Ahora
              </Link>
            )}
          </div>
        </div>
      </div>

      <div className="features-section">
        <h2 className="section-title">¿Qué es <span style={{ color: '#4ade80' }}>Ludisist</span>?</h2>
        <div className="features-grid">
          <div className="feature-card">
            <div className="feature-icon">🎲</div>
            <h3>Catálogo Extenso</h3>
            <p>Accede a una base de datos con tus juegos favoritos, desde clásicos hasta las últimas novedades.</p>
          </div>
          <div className="feature-card">
            <div className="feature-icon">📚</div>
            <h3>Reglas Claras</h3>
            <p>Olvídate de discutir por las reglas. Consulta manuales resumidos y busca dudas específicas al instante.</p>
          </div>
          <div className="feature-card">
            <div className="feature-icon">🚀</div>
            <h3>IA en Desarrollo</h3>
            <p>Estamos trabajando en un asistente inteligente que pronto te ayudará a resolver dudas complejas en tiempo real.</p>
          </div>
        </div>
      </div>
    </div>
  );
}
