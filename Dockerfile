# Utilisation d'une image de Ruby officielle comme base
FROM ruby:3.1.4

# Installation de la version spécifique de Bundler
RUN gem install bundler:2.3.3

# Installation des dépendances système nécessaires
RUN apt-get update && \
    apt-get install -y \
    build-essential \
    nodejs \
    postgresql-client

# Création du répertoire de travail dans le conteneur
WORKDIR /app

# Copie des fichiers Gemfile et Gemfile.lock dans le répertoire de travail
COPY Gemfile Gemfile.lock ./

# Copie du reste des fichiers de l'application dans le répertoire de travail
COPY . .

# Exposition du port 3000 utilisé par Rails
EXPOSE 3000

# Commande pour démarrer le serveur Rails
CMD ["rails", "server", "-b", "0.0.0.0"]
