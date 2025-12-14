FROM alpine:3.20

RUN apk update && apk upgrade && apk add --no-cache \
    php83 php83-fpm php83-mysqli php83-json \
    php83-curl php83-redis php83-dom php83-exif php83-phar \
    php83-fileinfo php83-mbstring wget \
    php83-openssl php83-xml php83-zip curl \
    php83-gd php83-iconv php83-tokenizer php83-ctype \
    php83-simplexml php83-xmlreader php83-xmlwriter php83-intl \
    mariadb-client netcat-openbsd ca-certificates

RUN addgroup -g 1000 wpuser && adduser -u 1000 -G wpuser -s /bin/sh -D wpuser

WORKDIR /var/www/html

COPY ./tools/wordpress-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/wordpress-entrypoint.sh

EXPOSE 9000

ENTRYPOINT ["wordpress-entrypoint.sh"]