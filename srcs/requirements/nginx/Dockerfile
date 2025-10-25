FROM alpine:3.20

RUN apk update && apk upgrade && \
    apk add --no-cache nginx vim curl openssl && rm -rf /var/cache/apk/*

RUN mkdir -p /etc/ssl/certs /etc/ssl/private

RUN mkdir -p /var/www/html && chown -R nginx:nginx /var/www/html



COPY ./conf/nginx.conf /etc/nginx/nginx.conf
COPY ./conf/default.conf /etc/nginx/http.d/default.conf

RUN chown -R nginx:nginx /etc/nginx/nginx.conf
RUN chown -R nginx:nginx /etc/nginx/http.d/default.conf
# Will need to add a 50x directory containing 50x pages

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]