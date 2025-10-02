FROM wordpress:php8.4-fpm

# Install required packages
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy setup script
COPY tools/setup-wordpress.sh /usr/local/bin/setup-wordpress.sh
RUN chmod +x /usr/local/bin/setup-wordpress.sh

# Set working directory
WORKDIR /var/www/html

EXPOSE 9000

# Use our setup script as entrypoint
CMD ["/usr/local/bin/setup-wordpress.sh"]