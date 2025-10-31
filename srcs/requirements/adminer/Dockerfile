FROM alpine:3.20

RUN apk add --no-cache \
    php83 \
    php83-session \
    php83-mysqli \
    php83-pgsql \
    php83-sqlite3 \
    php83-json \
    php83-mbstring \
    wget

WORKDIR /var/www/html/

RUN mkdir -p /var/www/html

RUN wget -O /var/www/html/adminer.php https://www.adminer.org/latest.php && \
    chmod 644 /var/www/html/adminer.php

EXPOSE 8080

CMD ["php83", "-S", "0.0.0.0:8080", "-t", "/var/www/html"]