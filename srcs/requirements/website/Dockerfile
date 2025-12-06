FROM alpine:3.20

RUN apk update && apk add --no-cache curl nginx && mkdir -p /var/www/website

COPY ./index.html /var/www/website/
COPY ./style.css /var/www/website/
COPY conf/default.conf /etc/nginx/http.d/default.conf

EXPOSE 80

ENTRYPOINT [ "nginx" ]

CMD ["-g", "daemon off;"]