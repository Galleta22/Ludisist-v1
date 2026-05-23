import React, { useEffect, useState, useCallback } from "react";
import { getToken } from "../services/auth";
import { toast } from "react-toastify";
import "./AdminPanel.css";
// Icon imports (optional, or use text) - Keeping it simple with text for now

import AuditLog from "./AuditLog";

export default function AdminPanel() {
  const [activeTab, setActiveTab] = useState("users");
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [form, setForm] = useState({
    username: "",
    email: "",
    password: "",
    role: "player",
    is_active: true
  });
  const [search, setSearch] = useState("");
  const [filterStatus, setFilterStatus] = useState("all"); // all, active, inactive
  const [sortBy, setSortBy] = useState("username"); // username, role
  const [showEditModal, setShowEditModal] = useState(false);
  const [editId, setEditId] = useState(null);

  const safeSetUsers = (data) => {
    if (Array.isArray(data)) setUsers(data);
    else if (Array.isArray(data?.users)) setUsers(data.users);
    else setUsers([]);
  };

  const fetchUsers = useCallback(async () => {
    setLoading(true);
    try {
      const baseUrl = process.env.REACT_APP_API_URL || "http://localhost:8000"; // Fixed localhost
      const res = await fetch(`${baseUrl}/users`, {
        headers: {
          Authorization: `Bearer ${getToken()}`
        }
      });
      const data = await res.json();
      safeSetUsers(data);
    } catch {
      toast.error("No se pudieron obtener los usuarios");
      setUsers([]);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    if (activeTab === "users") {
      fetchUsers();
    }
  }, [fetchUsers, activeTab]);

  const handleChange = (e) => {
    const value = e.target.type === 'checkbox' ? e.target.checked : e.target.value;
    setForm({ ...form, [e.target.name]: value });
  };

  const handleCreate = async (e) => {
    e.preventDefault();
    try {
      const baseUrl = process.env.REACT_APP_API_URL || "http://localhost:8000";
      const res = await fetch(`${baseUrl}/users`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${getToken()}`
        },
        body: JSON.stringify(form)
      });
      if (!res.ok) throw new Error();
      toast.success("Usuario creado exitosamente");
      setForm({ username: "", email: "", password: "", role: "player", is_active: true });
      fetchUsers();
    } catch {
      toast.error("Error al crear usuario");
    }
  };

  const handleEdit = (user) => {
    setEditId(user.id);
    setForm({
      username: user.username,
      email: user.email,
      password: "", // Don't fill password on edit
      role: user.role,
      is_active: user.is_active
    });
    setShowEditModal(true);
  };

  const handleUpdate = async (e) => {
    e.preventDefault();
    try {
      const baseUrl = process.env.REACT_APP_API_URL || "http://127.0.0.1:8000";
      const res = await fetch(`${baseUrl}/users/${editId}`, {
        method: "PUT",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${getToken()}`
        },
        body: JSON.stringify(form)
      });
      if (!res.ok) throw new Error();
      toast.success("Usuario actualizado");
      closeEditModal();
      fetchUsers();
    } catch {
      toast.error("Error al actualizar usuario");
    }
  };

  const handleDelete = async (id) => {
    if (!window.confirm("¿Estás seguro de eliminar este usuario?")) return;
    try {
      const baseUrl = process.env.REACT_APP_API_URL || "http://127.0.0.1:8000";
      const res = await fetch(`${baseUrl}/users/${id}`, {
        method: "DELETE",
        headers: { Authorization: `Bearer ${getToken()}` }
      });
      if (!res.ok) throw new Error();
      toast.success("Usuario eliminado");
      if (editId === id) setEditId(null);
      fetchUsers();
    } catch {
      toast.error("Error al eliminar usuario");
    }
  };

  const closeEditModal = () => {
    setEditId(null);
    setShowEditModal(false);
    setForm({ username: "", email: "", password: "", role: "player", is_active: true });
  };

  // Filter and Sort Logic
  const filteredUsers = users
    .filter(user => {
      const matchesSearch = user.username.toLowerCase().includes(search.toLowerCase()) ||
        user.email.toLowerCase().includes(search.toLowerCase());
      const matchesStatus = filterStatus === 'all'
        ? true
        : filterStatus === 'active' ? user.is_active : !user.is_active;
      return matchesSearch && matchesStatus;
    })
    .sort((a, b) => {
      if (sortBy === 'username') return a.username.localeCompare(b.username);
      if (sortBy === 'role') return a.role.localeCompare(b.role);
      return 0;
    });

  return (
    <div className="admin-container">
      <div className="admin-header">
        <h2>Panel de Administración</h2>
        <p style={{ color: "rgba(255,255,255,0.7)" }}>Gestión del sistema</p>

        <div className="admin-tabs">
          <button
            className={`tab-btn ${activeTab === "users" ? "active" : ""}`}
            onClick={() => setActiveTab("users")}
          >
            👥 Usuarios
          </button>
          <button
            className={`tab-btn ${activeTab === "audit" ? "active" : ""}`}
            onClick={() => setActiveTab("audit")}
          >
            📊 Historial (Logs)
          </button>
        </div>
      </div>

      {activeTab === "users" ? (
        <>
          <div className="glass-card">
            <h3>{editId ? "Editar Usuario" : "Añadir Nuevo Usuario"}</h3>
            <form onSubmit={editId ? handleUpdate : handleCreate} className="admin-form">
              <div className="form-group">
                <input
                  className="admin-input"
                  name="username"
                  placeholder="Nombre de usuario"
                  value={form.username}
                  onChange={handleChange}
                  required
                />
              </div>
              <div className="form-group">
                <input
                  className="admin-input"
                  name="email"
                  placeholder="Correo electrónico"
                  type="email"
                  value={form.email}
                  onChange={handleChange}
                  required
                />
              </div>
              <div className="form-group">
                <input
                  className="admin-input"
                  name="password"
                  placeholder={editId ? "Nueva contraseña (opcional)" : "Contraseña"}
                  type="password"
                  value={form.password}
                  onChange={handleChange}
                  required={!editId}
                />
              </div>
              <div className="form-group">
                <select
                  className="admin-select"
                  name="role"
                  value={form.role}
                  onChange={handleChange}
                >
                  <option value="player">Jugador (Player)</option>
                  <option value="admin">Administrador</option>
                  <option value="facilitador">Facilitador</option>
                </select>
              </div>

              {editId && (
                <div className="form-group" style={{ flexDirection: 'row', alignItems: 'center', gap: '10px' }}>
                  <label style={{ display: 'flex', alignItems: 'center', cursor: 'pointer', gap: '10px' }}>
                    <input
                      type="checkbox"
                      name="is_active"
                      checked={form.is_active}
                      onChange={(e) => setForm({ ...form, is_active: e.target.checked })}
                      style={{ width: '20px', height: '20px', cursor: 'pointer' }}
                    />
                    <span>Cuenta Activa (Permitir Acceso)</span>
                  </label>
                </div>
              )}
              <div className="form-group" style={{ flexDirection: "row", gap: "10px" }}>
                <button type="submit" className="btn-primary">
                  {editId ? "Guardar Cambios" : "Crear Usuario"}
                </button>
                {editId && (
                  <button
                    type="button"
                    className="btn-secondary"
                    onClick={() => {
                      setEditId(null);
                      setForm({ username: "", email: "", password: "", role: "player" });
                    }}
                  >
                    Cancelar
                  </button>
                )}
              </div>
            </form>
          </div>

          <div className="glass-card user-list-container">
            <h3 style={{ marginBottom: "1rem" }}>Usuarios Registrados</h3>

            {/* Search and Filters */}
            <div className="admin-toolbar" style={{ display: 'flex', gap: '1rem', marginBottom: '1.5rem', flexWrap: 'wrap' }}>
              <input
                className="admin-input"
                placeholder="🔍 Buscar por nombre o email..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                style={{ flex: 1, minWidth: '200px' }}
              />
              <select
                className="admin-select"
                value={filterStatus}
                onChange={(e) => setFilterStatus(e.target.value)}
              >
                <option value="all">Todos los Estados</option>
                <option value="active">Solo Activos</option>
                <option value="inactive">Solo Inactivos</option>
              </select>
              <select
                className="admin-select"
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value)}
              >
                <option value="username">Ordenar por Nombre (A-Z)</option>
                <option value="role">Ordenar por Rol</option>
              </select>
            </div>

            {loading && <div style={{ textAlign: "center", padding: "2rem" }}>Cargando datos...</div>}

            {!loading && users.length === 0 && (
              <div style={{ textAlign: "center", color: "rgba(255,255,255,0.5)", padding: "2rem" }}>
                No hay usuarios registrados aun.
              </div>
            )}

            {!loading && users.length > 0 && (
              <table className="user-table">
                <thead>
                  <tr>
                    <th>Usuario</th>
                    <th>Email</th>
                    <th>Rol</th>
                    <th>Estado</th>
                    <th>Acciones</th>
                  </tr>
                </thead>
                <tbody>
                  {filteredUsers.map((user) => (
                    <tr key={user.id} className={!user.is_active ? "user-inactive" : ""}>
                      <td>
                        <strong>{user.username}</strong>
                      </td>
                      <td>{user.email}</td>
                      <td>
                        <span className={`role-badge role-${user.role}`}>
                          {user.role}
                        </span>
                      </td>
                      <td>
                        <span className={`status-badge ${user.is_active ? "status-active" : "status-inactive"}`}>
                          {user.is_active ? "Activo" : "Inactivo"}
                        </span>
                      </td>
                      <td>
                        <button
                          className="btn-edit"
                          onClick={() => handleEdit(user)}
                        >
                          Editar
                        </button>
                        <button
                          className="btn-danger"
                          onClick={() => handleDelete(user.id)}
                        >
                          Eliminar
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </div>

          {/* Edit Modal */}
          {showEditModal && (
            <div className="modal-overlay">
              <div className="modal-content glass-card" style={{ maxWidth: '500px', margin: '0 1rem' }}>
                <h3 style={{ marginTop: 0 }}>Editar Usuario</h3>
                <form onSubmit={handleUpdate} className="admin-form" style={{ gridTemplateColumns: '1fr' }}>
                  <div className="form-group">
                    <label style={{ marginBottom: '0.5rem', color: '#94a3b8' }}>Nombre de usuario</label>
                    <input
                      className="admin-input"
                      name="username"
                      value={form.username}
                      onChange={handleChange}
                      required
                    />
                  </div>
                  <div className="form-group">
                    <label style={{ marginBottom: '0.5rem', color: '#94a3b8' }}>Email</label>
                    <input
                      className="admin-input"
                      name="email"
                      type="email"
                      value={form.email}
                      onChange={handleChange}
                      required
                    />
                  </div>
                  <div className="form-group">
                    <label style={{ marginBottom: '0.5rem', color: '#94a3b8' }}>Nueva Contraseña (Opcional)</label>
                    <input
                      className="admin-input"
                      name="password"
                      type="password"
                      placeholder="Dejar en blanco para no cambiar"
                      value={form.password}
                      onChange={handleChange}
                    />
                  </div>
                  <div className="form-group">
                    <label style={{ marginBottom: '0.5rem', color: '#94a3b8' }}>Rol</label>
                    <select
                      className="admin-select"
                      name="role"
                      value={form.role}
                      onChange={handleChange}
                    >
                      <option value="player">Jugador</option>
                      <option value="facilitador">Facilitador</option>
                      <option value="admin">Administrador</option>
                    </select>
                  </div>

                  <div className="form-group">
                    <label style={{ display: 'flex', alignItems: 'center', gap: '10px', cursor: 'pointer', background: 'rgba(255,255,255,0.05)', padding: '0.8rem', borderRadius: '8px' }}>
                      <input
                        type="checkbox"
                        name="is_active"
                        checked={form.is_active}
                        onChange={(e) => setForm({ ...form, is_active: e.target.checked })}
                        style={{ width: '20px', height: '20px' }}
                      />
                      <span>Cuenta Activa</span>
                    </label>
                  </div>

                  <div className="form-group" style={{ flexDirection: 'row', gap: '1rem', marginTop: '1rem', justifyContent: 'flex-end' }}>
                    <button type="button" className="btn-secondary" onClick={closeEditModal}>
                      Cancelar
                    </button>
                    <button type="submit" className="btn-primary">
                      Guardar Cambios
                    </button>
                  </div>
                </form>
              </div>
            </div>
          )}
        </>
      ) : (
        <AuditLog />
      )}
    </div>
  );
}
