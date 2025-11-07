# Étape 1: Image de base Python
FROM python:3.11-slim

# Étape 2: Définir le répertoire de travail
WORKDIR /usr/src/app

# Étape 3: Copier et installer les dépendances
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Étape 4: Copier le code source
COPY src/ .

# Étape 5: Exposer le port standard pour les applications web
EXPOSE 8080

# Étape 6: Commande de démarrage avec Uvicorn (serveur ASGI de production)
# Le port 8080 est utilisé pour la cohérence avec le reste du projet
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
