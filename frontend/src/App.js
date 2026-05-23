import React, { useState } from "react";
import { BrowserRouter as Router, Routes, Route, Navigate } from "react-router-dom";
import Login from "./components/Login";
import Register from "./components/Register";
import GameList from "./components/GameList";
import CreateGame from "./components/CreateGame";
import Navbar from "./components/Navbar";
import BannerInicio from "./components/BannerInicio";
import Reglas from "./components/Reglas";
import AdminPanel from "./components/AdminPanel";
import UserProfile from "./components/UserProfile";
import AIChat from "./components/AIChat";
import { getToken, logout, parseJwt } from "./services/auth";
import { ToastContainer } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";
import "./App.css";

export default function App() {
  const [loggedIn, setLoggedIn] = useState(!!getToken());

  const handleLogout = () => {
    logout();
    setLoggedIn(false);
  };

  const handleLogin = () => setLoggedIn(true);

  const user = loggedIn ? parseJwt(getToken()) : null;
  const userRole = user?.role || "";

  return (
    <Router>
      <ToastContainer position="bottom-right" autoClose={2600} />
      <Navbar loggedIn={loggedIn} onLogout={handleLogout} user={user} />
      <div className="container">
        <main>
          <Routes>
            <Route path="/" element={<BannerInicio user={user} />} />
            <Route path="/login" element={
              !loggedIn ? <Login onLogin={handleLogin} /> : <Navigate to="/" />
            } />
            <Route path="/register" element={
              !loggedIn ? <Register /> : <Navigate to="/" />
            } />
            <Route path="/juegos" element={<GameList />} />
            <Route path="/reglas" element={<Reglas />} />
            <Route path="/asistente" element={
              loggedIn ? <AIChat /> : <Navigate to="/login" />
            } />
            <Route path="/perfil" element={
              loggedIn ? <UserProfile /> : <Navigate to="/login" />
            } />

            <Route path="/admin" element={
              userRole === "admin" ? <AdminPanel /> : <Navigate to="/" />
            } />

            <Route path="*" element={<Navigate to="/" />} />
          </Routes>
        </main>
      </div>
    </Router>
  );
}
