#!/bin/bash
set -e

WP_PATH="/var/www/wordpress"

read -r SQL_PASSWORD < "$SQL_PASSWORD_FILE"
read -r WP_ADMIN_PASSWORD < "$WP_ADMIN_PASSWORD_FILE"
read -r WP_SECOND_PASSWORD < "$WP_SECOND_PASSWORD_FILE"

: "${SQL_HOST:?Variable SQL_HOST non définie}"
: "${SQL_USER:?Variable SQL_USER non définie}"
: "${SQL_PASSWORD:?Variable SQL_PASSWORD non définie}"
: "${SQL_DATABASE:?Variable SQL_DATABASE non définie}"
: "${WP_ADMIN_USER:?Variable WP_ADMIN_USER non définie}"
: "${WP_ADMIN_EMAIL:?Variable WP_ADMIN_EMAIL non définie}"
: "${WP_SECOND_USER:?Variable WP_SECOND_USER non définie}"
: "${WP_SECOND_EMAIL:?Variable WP_SECOND_EMAIL non définie}"
: "${WP_SECOND_ROLE:?Variable WP_SECOND_ROLE non définie}"

echo "⏳ Attente MariaDB…"
until mysqladmin ping -h"$SQL_HOST" --user="$SQL_USER" --password="$SQL_PASSWORD" >/dev/null 2>&1; do
    sleep 1
done

cd $WP_PATH

if [ ! -f wp-config.php ]; then
    wp config create --allow-root \
        --dbname="$SQL_DATABASE" \
        --dbuser="$SQL_USER" \
        --dbpass="$SQL_PASSWORD" \
        --dbhost="$SQL_HOST":3306
fi

if ! wp core is-installed --allow-root; then
    wp core install --allow-root \
        --url="https://${DOMAIN_NAME}" \
        --title="Inception" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL"
fi

wp user create "$WP_SECOND_USER" "$WP_SECOND_EMAIL" \
    --role="$WP_SECOND_ROLE" \
    --user_pass="$WP_SECOND_PASSWORD" \
    --allow-root || true

exec php-fpm7.4 -F
