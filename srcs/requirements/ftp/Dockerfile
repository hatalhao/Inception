FROM alpine:3.20

RUN apk add --no-cache vsftpd && rm -rf /var/cache/apk/* && \
    mkdir -p /var/www/wordpress /etc/vsftpd /var/log /var/run/vsftpd/empty && \
    adduser -D -h /var/www/wordpress -s /bin/ash ftpuser && \
    chown ftpuser:ftpuser /var/www/wordpress && \
    echo "/bin/ash" >> /etc/shells

COPY conf/vsftpd.conf /etc/vsftpd/vsftpd.conf
COPY tools/setup-ftp.sh /usr/local/bin/setup-ftp.sh

RUN chmod +x /usr/local/bin/setup-ftp.sh

EXPOSE 21

CMD ["/usr/local/bin/setup-ftp.sh"]