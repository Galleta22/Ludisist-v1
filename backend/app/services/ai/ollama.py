import logging
import requests
import json
from typing import Optional
from app.core.config import settings
from .base import AIProvider

logger = logging.getLogger(__name__)

OLLAMA_BASE_URL = "http://localhost:11434"
DEFAULT_MODEL = "gemma3:latest"


class OllamaProvider(AIProvider):
    """AI provider using Ollama for local LLMs (Gemma, Llama, Mistral, etc.)."""

    def __init__(self):
        self.base_url = settings.OLLAMA_BASE_URL or OLLAMA_BASE_URL
        self.model = settings.AI_MODEL or DEFAULT_MODEL
        self._available = None

    @property
    def name(self) -> str:
        return f"Ollama ({self.model})"

    def _call(self, prompt: str, system_prompt: Optional[str] = None, **kwargs) -> Optional[str]:
        try:
            payload = {
                "model": kwargs.get("model", self.model),
                "prompt": prompt,
                "stream": False,
                "options": {
                    "temperature": kwargs.get("temperature", 0.7),
                    "num_predict": kwargs.get("max_tokens", 1024),
                }
            }
            if system_prompt:
                payload["system"] = system_prompt

            resp = requests.post(
                f"{self.base_url}/api/generate",
                json=payload,
                timeout=kwargs.get("timeout", 600),
            )

            if resp.status_code != 200:
                logger.warning(f"Ollama returned {resp.status_code}: {resp.text[:200]}")
                return None

            data = resp.json()
            return data.get("response", "").strip()

        except requests.ConnectionError:
            logger.error(f"Cannot connect to Ollama at {self.base_url}")
            return None
        except Exception as e:
            logger.error(f"Ollama error: {e}")
            return None

    def ask(self, prompt: str, system_prompt: Optional[str] = None, **kwargs) -> str:
        result = self._call(prompt, system_prompt, **kwargs)
        if result is None:
            return (
                f"[Ollama no disponible] Asegúrate de que Ollama esté corriendo "
                f"en {self.base_url} y que el modelo '{self.model}' esté descargado. "
                f"Comando: ollama pull {self.model}"
            )
        return result

    def process_rules(self, rules_text: str) -> str:
        prompt = (
            "Procesa el siguiente texto de reglas de juego de mesa y extrae:\n"
            "1. Un resumen en 3-5 líneas\n"
            "2. Palabras clave relevantes (separadas por coma)\n"
            "3. Secciones principales (separadas por línea)\n\n"
            f"Reglas:\n{rules_text}"
        )
        return self.ask(prompt, system_prompt="Eres un asistente especializado en juegos de mesa.")

    def health_check(self) -> bool:
        if self._available is not None:
            return self._available
        try:
            resp = requests.get(f"{self.base_url}/api/tags", timeout=5)
            self._available = resp.status_code == 200
            return self._available
        except requests.ConnectionError:
            self._available = False
            return False
