FROM alpine:3.20

RUN apk update && apk upgrade && \
    apk add --no-cache nginx vim curl openssl && rm -rf /var/cache/apk/* && \
    mkdir -p /etc/ssl/certs /etc/ssl/private /var/www/html
    
# USER nginx

WORKDIR /var/www/html

COPY --chown=nginx:nginx ./conf/nginx.conf /etc/nginx/nginx.conf
COPY --chown=nginx:nginx ./conf/default.conf /etc/nginx/http.d/default.conf
COPY --chown=nginx:nginx ./tools/nginx-entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/nginx-entrypoint.sh

RUN chown -R nginx:nginx /etc/nginx/nginx.conf /etc/nginx/http.d/default.conf
# RUN chown -R nginx:nginx /var/www/html/*
# RUN chown nginx:nginx /run/secrets/cert_secret

EXPOSE 443

CMD ["nginx-entrypoint.sh"]