FROM alpine:3.20

RUN apk update && apk upgrade && \
    apk add --no-cache nginx vim curl openssl && rm -rf /var/cache/apk/*

RUN mkdir -p /etc/ssl/certs /etc/ssl/private

RUN mkdir -p /var/www/html && chown -R nginx:nginx /var/www/html

# Will need to add a 50x directory containing 50x pages

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]