FROM alpine:3.20

RUN apk update && apk upgrade && apk add redis

COPY tools/redis-entrypoint.sh /usr/bin/

RUN chmod +x /usr/bin/redis-entrypoint.sh

EXPOSE 6379

ENTRYPOINT [ "/usr/bin/redis-entrypoint.sh" ]
# CMD ["--bind", "0.0.0.0", "--protected-mode", "no"]