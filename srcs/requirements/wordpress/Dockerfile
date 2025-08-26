FROM debian:bullseye

RUN apt update -y && apt upgrade -y \
    && apt-get install -y wget php7.4 php7.4-fpm php-mysql mariadb-client msmtp \
    && rm -rf /var/lib/apt/lists/*

# Télécharger et installer WordPress
RUN wget https://fr.wordpress.org/wordpress-6.0-fr_FR.tar.gz -P /var/www \
    && cd /var/www \
    && tar -xzf wordpress-6.0-fr_FR.tar.gz \
    && rm wordpress-6.0-fr_FR.tar.gz \
    && chown -R www-data:www-data /var/www/wordpress

# Config PHP
COPY /conf/php.ini /etc/php/7.4/fpm/php.ini

# WP-CLI
RUN wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Script d'initialisation
COPY /conf/config.sh /etc/config.sh
RUN chmod +x /etc/config.sh

COPY conf/www.conf /etc/php/7.4/fpm/pool.d/www.conf
RUN chmod +x /etc/php/7.4/fpm/pool.d/www.conf
RUN chown -R www-data:www-data /var/www/wordpress
RUN mkdir -p /run/php

WORKDIR /var/www/wordpress


# Lancer le script d'installation puis PHP-FPM
ENTRYPOINT [ "/etc/config.sh" ]
