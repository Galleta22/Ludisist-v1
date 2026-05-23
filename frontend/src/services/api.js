import { getToken } from "./auth";

const BASE_URL = process.env.REACT_APP_API_URL || "http://localhost:8000";
const API_URL = `${BASE_URL}/games`;

export async function getGames() {
    const response = await fetch(API_URL);
    if (!response.ok) {
        throw new Error("Error al obtener juegos");
    }
    return await response.json();
}

export async function deleteGame(id) {
    const token = getToken();
    const response = await fetch(`${API_URL}/${id}`, {
        method: "DELETE",
        headers: {
            "Authorization": `Bearer ${token}`,
        },
    });

    if (!response.ok) {
        // Intentar leer mensaje de error del backend
        try {
            const err = await response.json();
            throw new Error(err.detail || "Error al eliminar juego");
        } catch (e) {
            // Validate if it was the previous throw
            if (e.message !== "Error al eliminar juego" && e.message !== "[object Object]") throw e;

            // If json failed, try text
            const text = await response.text();
            throw new Error(text || `Error al eliminar juego (${response.status})`);
        }
    }
    return await response.json();
}

export async function createGame(gameData) {
    const token = getToken();
    const response = await fetch(API_URL, {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
            "Authorization": `Bearer ${token}`,
        },
        body: JSON.stringify(gameData),
    });

    if (!response.ok) {
        try {
            const err = await response.json();
            throw new Error(err.detail || "Error al crear juego");
        } catch (e) {
            throw new Error("Error al crear juego");
        }
    }
    return await response.json();
}

export async function updateGame(id, gameData) {
    const token = getToken();
    const response = await fetch(`${API_URL}/${id}`, {
        method: "PUT",
        headers: {
            "Content-Type": "application/json",
            "Authorization": `Bearer ${token}`,
        },
        body: JSON.stringify(gameData),
    });

    if (!response.ok) {
        try {
            const err = await response.json();
            throw new Error(err.detail || "Error al actualizar juego");
        } catch (e) {
            throw new Error("Error al actualizar juego");
        }
    }
    return await response.json();
}

// ==================== RULES API ====================
const RULES_URL = `${BASE_URL}/rules`;

export async function getRules() {
    const token = getToken();
    const response = await fetch(RULES_URL, {
        headers: { "Authorization": `Bearer ${token}` }
    });
    if (!response.ok) {
        throw new Error("Error al obtener reglas");
    }
    return await response.json();
}

export async function createRule(ruleData) {
    const token = getToken();
    const response = await fetch(RULES_URL, {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
            "Authorization": `Bearer ${token}`,
        },
        body: JSON.stringify(ruleData),
    });

    if (!response.ok) {
        try {
            const err = await response.json();
            throw new Error(err.detail || "Error al crear regla");
        } catch (e) {
            if (e.message.includes("Error al crear")) throw e;
            throw new Error("Error al crear regla");
        }
    }
    return await response.json();
}

export async function updateRule(id, ruleData) {
    const token = getToken();
    const response = await fetch(`${RULES_URL}/${id}`, {
        method: "PUT",
        headers: {
            "Content-Type": "application/json",
            "Authorization": `Bearer ${token}`,
        },
        body: JSON.stringify(ruleData),
    });

    if (!response.ok) {
        try {
            const err = await response.json();
            throw new Error(err.detail || "Error al actualizar regla");
        } catch (e) {
            if (e.message.includes("Error al actualizar")) throw e;
            throw new Error("Error al actualizar regla");
        }
    }
    return await response.json();
}

export async function deleteRule(id) {
    const token = getToken();
    const response = await fetch(`${RULES_URL}/${id}`, {
        method: "DELETE",
        headers: {
            "Authorization": `Bearer ${token}`,
        },
    });

    if (!response.ok) {
        try {
            const err = await response.json();
            throw new Error(err.detail || "Error al eliminar regla");
        } catch (e) {
            if (e.message.includes("Error al eliminar")) throw e;
            throw new Error("Error al eliminar regla");
        }
    }
    return await response.json();
}

export async function deleteAccount(password) {
    const token = getToken();
    const response = await fetch(`${BASE_URL}/users/me/deactivate`, {
        method: "POST",
        headers: {
            "Content-Type": "application/json",
            "Authorization": `Bearer ${token}`,
        },
        body: JSON.stringify({ password }),
    });

    if (!response.ok) {
        const err = await response.json();
        throw new Error(err.detail || "Error al desactivar la cuenta");
    }
    return await response.json();
}
