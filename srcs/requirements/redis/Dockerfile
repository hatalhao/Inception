FROM alpine:3.20

RUN apk update && apk upgrade && apk add redis && \
    mkdir -p /etc/redis /data && chown redis:redis /data

COPY conf/redis.conf /etc/redis/redis.conf
# I will move that into a bind mount with rx perms
COPY tools/setup-redis.sh /usr/local/bin/setup-redis.sh

RUN chmod +x /usr/local/bin/setup-redis.sh

EXPOSE 6379

CMD ["/usr/local/bin/setup-redis.sh"]