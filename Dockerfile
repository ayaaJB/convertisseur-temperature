# Image de base (contrainte du TP)
FROM python:3.12-slim

# Répertoire de travail
WORKDIR /app

# Installer UNIQUEMENT streamlit (contrainte : pas pytest)
RUN pip install --no-cache-dir "streamlit>=1.40"

# Copier uniquement les fichiers nécessaires (pas les tests)
COPY app.py .
COPY conversions.py .

# Exposer le port (contrainte)
EXPOSE 8501

# Lancer Streamlit en mode headless, accessible de l'extérieur
CMD ["streamlit", "run", "app.py", \
     "--server.port=8501", \
     "--server.address=0.0.0.0", \
     "--server.headless=true"]