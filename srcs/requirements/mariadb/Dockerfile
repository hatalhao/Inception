FROM mariadb:lts

RUN apt-get update && apt-get install -y \
    vim && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /etc/mysql/conf.d

COPY conf/50-server.cnf /etc/mysql/conf.d/

EXPOSE 3306