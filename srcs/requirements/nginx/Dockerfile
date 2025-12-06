FROM alpine:3.20

RUN apk update && apk upgrade && \
    apk add --no-cache nginx vim curl openssl && rm -rf /var/cache/apk/* && \
    mkdir -p /etc/ssl/certs /etc/ssl/private /var/www/html && \
    chown -R nginx:nginx /var/www/html

COPY ./conf/nginx.conf /etc/nginx/nginx.conf
COPY ./conf/default.conf /etc/nginx/http.d/default.conf

# RUN cp /run/secrets/cert_secret
RUN chown -R nginx:nginx /etc/nginx/nginx.conf /etc/nginx/http.d/default.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]