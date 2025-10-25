FROM alpine:3.20


RUN apk update && apk upgrade && apk add --no-cache \
	php83 php83-fpm php83-mysqli php83-json \
	php83-curl php83-dom php83-exif php83-phar \
	php83-fileinfo php83-mbstring wget \
	php83-openssl php83-xml php83-zip curl \
	mariadb-client netcat-openbsd

WORKDIR /var/www/html

COPY ./tools/setup-wordpress.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/setup-wordpress.sh

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/setup-wordpress.sh"]