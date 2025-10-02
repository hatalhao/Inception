FROM redis:alpine

# =============================================================================
# INSTALL ADDITIONAL PACKAGES
# =============================================================================
RUN apk update && apk upgrade && \
    rm -rf /var/cache/apk/*

# =============================================================================
# SETUP CONFIGURATION
# =============================================================================
# Create Redis configuration directory
RUN mkdir -p /etc/redis

# Copy configuration files
COPY conf/redis.conf /etc/redis/redis.conf
COPY tools/setup-redis.sh /usr/local/bin/setup-redis.sh

# Make setup script executable
RUN chmod +x /usr/local/bin/setup-redis.sh

# =============================================================================
# USER AND PERMISSIONS
# =============================================================================
# Create data directory with proper permissions
RUN mkdir -p /data && \
    chown redis:redis /data

# =============================================================================
# EXPOSE PORT
# =============================================================================
EXPOSE 6379

# =============================================================================
# HEALTH CHECK
# =============================================================================
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD redis-cli ping || exit 1

# =============================================================================
# START REDIS
# =============================================================================
CMD ["/usr/local/bin/setup-redis.sh"]