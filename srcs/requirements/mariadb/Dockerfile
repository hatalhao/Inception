FROM alpine:3.20

RUN apk update && apk upgrade && \
    apk add --no-cache mariadb mariadb-client

# RUN mkdir -p /etc/mysql/conf.d

COPY conf/50-server.cnf /etc/my.cnf.d/

RUN cat /etc/my.cnf.d/50-server.cnf > /etc/my.cnf.d/mariadb-server.cnf

COPY tools/mariadb-entrypoint.sh /usr/local/bin/

RUN chmod +x /usr/local/bin/mariadb-entrypoint.sh

ENTRYPOINT [ "/usr/local/bin/mariadb-entrypoint.sh" ]

EXPOSE 3306