FROM debian:bullseye
RUN apt update -y
RUN apt upgrade -y
RUN apt-get install mariadb-server -y
COPY conf/50-server.cnf etc/mysql/mariadb.conf.d/50-server.cnf
COPY /tools/install.sh etc/mysql/install.sh
RUN chmod +x etc/mysql/install.sh
ENTRYPOINT ["etc/mysql/install.sh"]
