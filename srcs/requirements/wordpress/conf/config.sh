#!/bin/bash
set -e

WP_PATH="/var/www/wordpress"

if [ -n "$SQL_PASSWORD_FILE" ]; then
    read -r SQL_PASSWORD < "$SQL_PASSWORD_FILE"
fi
if [ -n "$WP_ADMIN_PASSWORD_FILE" ]; then
    read -r WP_ADMIN_PASSWORD < "$WP_ADMIN_PASSWORD_FILE"
fi
if [ -n "$WP_SECOND_PASSWORD_FILE" ]; then
    read -r WP_SECOND_PASSWORD < "$WP_SECOND_PASSWORD_FILE"
fi

: "${SQL_HOST:?Variable SQL_HOST non définie}"
: "${SQL_USER:?Variable SQL_USER non définie}"
: "${SQL_PASSWORD:?Variable SQL_PASSWORD non définie}"
: "${SQL_DATABASE:?Variable SQL_DATABASE non définie}"
: "${WP_ADMIN_USER:?Variable WP_ADMIN_USER non définie}"
: "${WP_ADMIN_PASSWORD:?Variable WP_ADMIN_PASSWORD non définie}"
: "${WP_ADMIN_EMAIL:?Variable WP_ADMIN_EMAIL non définie}"
: "${WP_SECOND_USER:?Variable WP_SECOND_USER non définie}"
: "${WP_SECOND_PASSWORD:?Variable WP_SECOND_PASSWORD non définie}"
: "${WP_SECOND_EMAIL:?Variable WP_SECOND_EMAIL non définie}"
: "${WP_SECOND_ROLE:?Variable WP_SECOND_ROLE non définie}"

echo "⏳ Attente de la base de données MariaDB..."
until mysqladmin ping -h"$SQL_HOST" --user="$SQL_USER" --password="$SQL_PASSWORD" >/dev/null 2>&1; do
    sleep 1
done
echo "✅ MariaDB est prêt"

if [ ! -f "$WP_PATH/wp-config.php" ]; then
    echo "⚡ Création de wp-config.php"
    wp config create \
        --allow-root \
        --dbname="$SQL_DATABASE" \
        --dbuser="$SQL_USER" \
        --dbpass="$SQL_PASSWORD" \
        --dbhost="$SQL_HOST":3306 \
        --path="$WP_PATH"
fi

if ! wp core is-installed --allow-root --path="$WP_PATH"; then
    echo "⚡ Installation de WordPress"
    wp core install --allow-root \
        --url='https://jteste.42.fr' \
        --title='C Bo c inception' \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --path="$WP_PATH"
else
    echo "⚡ WordPress déjà installé, skipping install"
fi

ID=$(wp user get "$WP_ADMIN_USER" --field=ID --allow-root --path="$WP_PATH" 2>/dev/null || true)
if [ -n "$ID" ]; then
    echo "⚡ L'utilisateur admin '$WP_ADMIN_USER' existe déjà, mise à jour du mot de passe"
    wp user update "$ID" --user_pass="$WP_ADMIN_PASSWORD" --allow-root --path="$WP_PATH"
else
    echo "⚡ Création de l'utilisateur admin '$WP_ADMIN_USER'"
    wp user create "$WP_ADMIN_USER" "$WP_ADMIN_EMAIL" \
        --role=administrator \
        --user_pass="$WP_ADMIN_PASSWORD" \
        --allow-root \
        --path="$WP_PATH"
fi

ID=$(wp user get "$WP_SECOND_USER" --field=ID --allow-root --path="$WP_PATH" 2>/dev/null || true)
if [ -n "$ID" ]; then
    echo "⚡ L'utilisateur '$WP_SECOND_USER' existe déjà, mise à jour du mot de passe et rôle"
    wp user update "$ID" --user_pass="$WP_SECOND_PASSWORD" --role="$WP_SECOND_ROLE" --allow-root --path="$WP_PATH"
else
    echo "⚡ Création du deuxième utilisateur '$WP_SECOND_USER'"
    wp user create "$WP_SECOND_USER" "$WP_SECOND_EMAIL" \
        --role="$WP_SECOND_ROLE" \
        --user_pass="$WP_SECOND_PASSWORD" \
        --allow-root \
        --path="$WP_PATH"
fi

chown -R www-data:www-data /var/www/wordpress

exec /usr/sbin/php-fpm7.4 -F
