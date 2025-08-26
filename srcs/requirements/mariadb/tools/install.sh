#!/bin/bash
set -e

echo "🚀 Lancement de MariaDB..."

# S'assurer que le dossier du socket existe
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld

# Lancer MariaDB en arrière-plan
mysqld_safe --skip-networking &
pid="$!"

# Attendre que le serveur soit prêt
until mysqladmin ping --silent; do
    echo "⏳ Attente de MariaDB..."
    sleep 1
done

echo "✅ MariaDB est prêt, initialisation des utilisateurs et bases..."

# Créer la base si elle n'existe pas
mysql -u root -e "CREATE DATABASE IF NOT EXISTS \`${SQL_DATABASE}\`;"

# Créer l'utilisateur si nécessaire et appliquer les droits
mysql -u root -e "CREATE USER IF NOT EXISTS '${SQL_USER}'@'%' IDENTIFIED BY '${SQL_PASSWORD}';"
mysql -u root -e "CREATE USER IF NOT EXISTS '${SQL_USER}'@'wordpress' IDENTIFIED BY '${SQL_PASSWORD}';"
mysql -u root -e "GRANT ALL PRIVILEGES ON \`${SQL_DATABASE}\`.* TO '${SQL_USER}'@'%' ;"
mysql -u root -e "GRANT ALL PRIVILEGES ON \`${SQL_DATABASE}\`.* TO '${SQL_USER}'@'wordpress' ;"
mysql -u root -e "FLUSH PRIVILEGES;"

echo "✅ Initialisation terminée."

# Arrêter le serveur de configuration
mysqladmin -u root shutdown

# Relancer MariaDB normalement
exec mysqld_safe

