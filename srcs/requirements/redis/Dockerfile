FROM alpine:3.20

RUN apk update && apk upgrade && apk add redis

EXPOSE 6379

CMD ["redis-server", "--protected-mode", "yes"]