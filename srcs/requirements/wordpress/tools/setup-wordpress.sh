#!/bin/bash

# WordPress setup script for Inception project
# This script downloads wp-cli and sets up WordPress automatically

set -e

echo "Starting WordPress setup..."

# Download wp-cli if not present
if [ ! -f /usr/local/bin/wp ]; then
    echo "Downloading WP-CLI..."
    curl -O https://raw.githubusercontent.com/wp-cli/wp-cli/v2.8.1/bin/wp
    chmod +x wp
    mv wp /usr/local/bin/
fi

# Wait for database to be ready
echo "Waiting for database to be ready..."
until wp db check --allow-root --path=/var/www/html 2>/dev/null; do
    echo "Database not ready, waiting..."
    sleep 2
done

# Change to WordPress directory
cd /var/www/html

# Check if WordPress is already installed
if ! wp core is-installed --allow-root 2>/dev/null; then
    echo "Installing WordPress..."
    
    # Download WordPress core if not present
    if [ ! -f wp-config.php ]; then
        echo "Downloading WordPress core..."
        wp core download --allow-root
        
        # Create wp-config.php
        wp config create --allow-root \
            --dbname="$WORDPRESS_DB_NAME" \
            --dbuser="$WORDPRESS_DB_USER" \
            --dbpass="$WORDPRESS_DB_PASSWORD" \
            --dbhost="$WORDPRESS_DB_HOST" \
            --dbcharset="utf8mb4"
    fi
    
    # Install WordPress
    echo "Running WordPress installation..."
    wp core install --allow-root \
        --url="https://$DOMAIN_NAME" \
        --title="Inception WordPress" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL"
    
    echo "WordPress installation completed!"
else
    echo "WordPress is already installed."
fi

# Set proper permissions
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html

echo "WordPress setup completed successfully!"

# Start PHP-FPM
exec php-fpm