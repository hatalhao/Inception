FROM nginx:alpine3.22

WORKDIR /app/

RUN apk upgrade && apk add vim curl

VOLUME [ "/app/" ]

VOLUME [ "/etc/nginx/conf.d/" ]

EXPOSE 9000