FROM alpine:3.20


RUN apk update && apk upgrade && apk add --no-cache \
	php php-fpm php-mysqli php-json \
	php-curl php-dom php-exif php-phar \
	php-fileinfo php-mbstring wget \
	php-openssl php-xml php-zip curl mysql-client \
	mariadb-client netcat-openbsd

RUN apk add wget

WORKDIR /var/www/html

COPY ./tools/wordpress-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/wordpress-entrypoint.sh

RUN ls -la /usr/local/bin/wordpress-entrypoint.sh


EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/wordpress-entrypoint.sh"]
