FROM debian:bullseye

RUN apt update -y \
	&& apt upgrade -y \
	&& apt-get install -y mariadb-server \
	&& rm -rf /var/lib/apt/lists/*

# Config MariaDB
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf

# Script d'initialisation
COPY tools/install.sh /etc/mysql/install.sh
RUN chmod +x /etc/mysql/install.sh

ENTRYPOINT ["/etc/mysql/install.sh"]

