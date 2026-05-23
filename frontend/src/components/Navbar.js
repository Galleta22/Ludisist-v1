import React from "react";
import { Link, useNavigate, useLocation } from "react-router-dom";
import "./Navbar.css";

export default function Navbar({ onLogout, user, loggedIn }) {
  const navigate = useNavigate();
  const location = useLocation();
  const [showDropdown, setShowDropdown] = React.useState(false);

  // Toggle function for better React handling than direct DOM manipulation
  const toggleDropdown = () => setShowDropdown(!showDropdown);

  // Derive userRole from the user object
  const userRole = user?.role;

  const handleLogout = () => {
    onLogout();
    navigate("/");
  };

  const isActive = (path) => location.pathname === path ? "nav-link active" : "nav-link";

  return (
    <header>
      <div className="container navbar-content">
        <div className="logo-container">
          <Link to="/" className="logo">
            Ludisist <span className="logo-dot">.</span>
          </Link>
        </div>

        <nav>
          <ul className="nav-links">
            <li><Link to="/" className={isActive("/")}>Inicio</Link></li>
            <li><Link to="/juegos" className={isActive("/juegos")}>Catálogo</Link></li>
            <li><Link to="/reglas" className={isActive("/reglas")}>Reglas</Link></li>
            {loggedIn && (
              <li><Link to="/asistente" className={isActive("/asistente")}>Asistente IA</Link></li>
            )}
            {userRole === "admin" && (
              <li><Link to="/admin" className={isActive("/admin")}>Admin</Link></li>
            )}
          </ul>
        </nav>

        <div className="nav-actions">
          {loggedIn && user ? (
            <div className="user-menu-container">
              <button
                className="user-menu-btn"
                onClick={toggleDropdown}
                onBlur={() => setTimeout(() => setShowDropdown(false), 200)}
              >
                <div className="user-avatar-small" style={{ fontSize: '1.2rem', background: 'transparent', boxShadow: 'none' }}>
                  {user.role === 'admin' ? '🧙‍♂️' : user.role === 'facilitador' ? '🌿' : '🗡️'}
                </div>
                <span>{user.sub}</span>
                <span style={{ fontSize: '0.8em', opacity: 0.7 }}>▼</span>
              </button>

              {showDropdown && (
                <div className="dropdown-menu">
                  <Link to="/perfil" className="dropdown-item">
                    <span style={{ marginRight: '8px' }}>👤</span> Administrar cuenta
                  </Link>
                  <div className="dropdown-divider"></div>
                  <button onClick={handleLogout} className="dropdown-item">
                    <span style={{ marginRight: '8px' }}>🚪</span> Cerrar Sesión
                  </button>
                </div>
              )}
            </div>
          ) : (
            location.pathname !== "/login" && (
              <Link to="/login" className="btn btn-primary btn-sm">
                Iniciar Sesión
              </Link>
            )
          )}
        </div>
      </div>
    </header>
  );
}
