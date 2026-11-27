# Image officielle Python légère (basée sur Debian slim)
FROM python:3.11-slim

# Répertoire de travail à l'intérieur du conteneur
WORKDIR /app

# Copie des dépendances en premier pour profiter du cache Docker (layer caching)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copie du code de l'application
COPY app/ ./app/

# Version de l'application injectée dans l'environnement (lue par app/main.py)
ENV APP_VERSION=1.0.0

# Port d'écoute du serveur FastAPI / Uvicorn
EXPOSE 8000

# Sonde de santé interne utilisée par Docker
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health')" || exit 1

# Commande de démarrage de l'API sur toutes les interfaces réseau du conteneur
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
