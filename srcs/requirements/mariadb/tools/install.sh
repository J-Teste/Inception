#!/bin/bash
set -e

echo "🚀 Lancement de MariaDB (init)..."

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
chown -R mysql:mysql /var/lib/mysql

# Lire les secrets
read -r MYSQL_ROOT_PASSWORD < "$MYSQL_ROOT_PASSWORD_FILE"
read -r MYSQL_PASSWORD < "$MYSQL_PASSWORD_FILE"

: "${MYSQL_DATABASE:?MYSQL_DATABASE manquant}"
: "${MYSQL_USER:?MYSQL_USER manquant}"
: "${MYSQL_ROOT_PASSWORD:?root password vide}"
: "${MYSQL_PASSWORD:?user password vide}"

# Démarrer MariaDB en arrière-plan
mysqld_safe --skip-networking &
pid="$!"

# Attendre que MariaDB réponde
until mysqladmin ping --silent >/dev/null 2>&1; do
	echo "⏳ Attente de MariaDB..."
	sleep 1
done

# Choisir la bonne commande mysql root (sans mdp au 1er boot, avec mdp après)
MYSQL_ROOT_CMD=(mysql -u root)
if ! "${MYSQL_ROOT_CMD[@]}" -e "SELECT 1;" >/dev/null 2>&1; then
	MYSQL_ROOT_CMD=(mysql -u root -p"${MYSQL_ROOT_PASSWORD}")
fi

echo "🛠 Initialisation DB..."

# Si on arrive ici en root sans mot de passe, on pose le mot de passe root une seule fois
if [ "${MYSQL_ROOT_CMD[2]-}" = "" ]; then
	mysql -u root <<EOF
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF
	MYSQL_ROOT_CMD=(mysql -u root -p"${MYSQL_ROOT_PASSWORD}")
fi

# Init idempotente (peut être relancée sans casser)
"${MYSQL_ROOT_CMD[@]}" <<EOF
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOF

# Stop l'instance d'init
mysqladmin -u root -p"${MYSQL_ROOT_PASSWORD}" shutdown

# Lancer MariaDB en premier plan
exec mysqld_safe
