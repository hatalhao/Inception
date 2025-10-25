#!/bin/sh

echo "Starting WordPress setup..."

# Download and install WP-CLI properly
echo "Downloading WP-CLI..."
wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -O /usr/local/bin/wp
chmod +x /usr/local/bin/wp

# Wait for database
echo "Waiting for database to be ready..."
while ! nc -z mariadb 3306; do
    sleep 1
done
echo "Database is ready!"

# Navigate to WordPress directory
cd /var/www/html

# Download WordPress if not already present
if [ ! -f wp-config.php ]; then
    echo "Installing WordPress..."
    
    # Download WordPress core with increased memory limit
    echo "Downloading WordPress core..."
    php -d memory_limit=512M /usr/local/bin/wp core download --allow-root
    
    # Create wp-config.php
    echo "Creating wp-config.php..."
    wp config create \
        --dbname="${WORDPRESS_DB_NAME}" \
        --dbuser="${WORDPRESS_DB_USER}" \
        --dbpass="${WORDPRESS_DB_PASSWORD}" \
        --dbhost="${WORDPRESS_DB_HOST}" \
        --allow-root
    
    # Install WordPress
    echo "Installing WordPress site..."
    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="Inception WordPress" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --allow-root
    
    echo "WordPress installation complete!"
else
    echo "WordPress already installed, skipping setup..."
fi

# Configure PHP-FPM to listen on port 9000
sed -i 's/listen = 127.0.0.1:9000/listen = 9000/g' /etc/php*/php-fpm.d/www.conf

echo "Starting PHP-FPM..."
exec php-fpm83 -F