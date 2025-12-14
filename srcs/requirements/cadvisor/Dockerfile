FROM alpine:latest

RUN apk add --no-cache ca-certificates device-mapper findutils zfs libc6-compat curl

ARG CADVISOR_VERSION=v0.49.1
ADD https://github.com/google/cadvisor/releases/download/${CADVISOR_VERSION}/cadvisor-${CADVISOR_VERSION}-linux-amd64 /usr/bin/cadvisor

RUN chmod +x /usr/bin/cadvisor

EXPOSE 8081

ENTRYPOINT ["/usr/bin/cadvisor"]

CMD ["-logtostderr", "--docker_only=true", "--port=8081"]