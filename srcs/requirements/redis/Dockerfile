FROM alpine:3.20

RUN apk update && apk upgrade && apk add redis

RUN mkdir -p /etc/redis

COPY conf/redis.conf /etc/redis/redis.conf
COPY tools/setup-redis.sh /usr/local/bin/setup-redis.sh

RUN chmod +x /usr/local/bin/setup-redis.sh

RUN mkdir -p /data && \
    chown redis:redis /data

EXPOSE 6379

CMD ["/usr/local/bin/setup-redis.sh"]