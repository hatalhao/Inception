FROM alpine:3.20

RUN apk add --no-cache vsftpd shadow && rm -rf /var/cache/apk/* && \
    mkdir -p /var/ftp/ftpuser/uploads /etc/vsftpd /var/log && \
    adduser -D -h /var/ftp/ftpuser -s /bin/ash ftpuser && \
    chown ftpuser:ftpuser /var/ftp/ftpuser

COPY conf/vsftpd.conf /etc/vsftpd/vsftpd.conf
COPY tools/setup-ftp.sh /usr/local/bin/setup-ftp.sh

RUN chmod +x /usr/local/bin/setup-ftp.sh

EXPOSE 21 21100-21110

CMD ["/usr/local/bin/setup-ftp.sh"]