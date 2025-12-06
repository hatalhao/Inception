FROM alpine:3.20

RUN apk update && apk add --no-cache curl nginx && mkdir -p /var/www/website

COPY ./index.html /var/www/website/
COPY ./style.css /var/www/website/

# Run The Container in the foreground