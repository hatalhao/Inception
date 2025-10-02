FROM alpine:3.18

# =============================================================================
# INSTALL PACKAGES
# =============================================================================
RUN apk add --no-cache \
    vsftpd \
    shadow \
    && rm -rf /var/cache/apk/*

# =============================================================================
# CREATE FTP USER
# =============================================================================
# Create ftpuser with home directory and shell access for password changes
RUN adduser -D -h /var/ftp/ftpuser -s /bin/ash ftpuser

# =============================================================================
# SETUP DIRECTORIES
# =============================================================================
# Create FTP directories
RUN mkdir -p /var/ftp/ftpuser && \
    chown ftpuser:ftpuser /var/ftp/ftpuser && \
    mkdir -p /etc/vsftpd && \
    mkdir -p /var/log

# =============================================================================
# COPY CONFIGURATION FILES
# =============================================================================
COPY conf/vsftpd.conf /etc/vsftpd/vsftpd.conf
COPY tools/setup-ftp.sh /usr/local/bin/setup-ftp.sh

# Make setup script executable
RUN chmod +x /usr/local/bin/setup-ftp.sh

# =============================================================================
# EXPOSE PORTS
# =============================================================================
# FTP control port and passive data ports
EXPOSE 21 21100-21110

# =============================================================================
# START FTP SERVER
# =============================================================================
CMD ["/usr/local/bin/setup-ftp.sh"]