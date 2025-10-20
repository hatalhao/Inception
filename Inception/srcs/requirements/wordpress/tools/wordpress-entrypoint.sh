#!/bin/sh

set -e

echo "Starting WordPress setup..."

# Download wp-cli if not present
if [ ! -f /usr/local/bin/wp ]; then
    echo "Downloading WP-CLI..."
    curl -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
    chmod +x /usr/local/bin/wp
fi

echo "Testing WP-CLI..."
wp --info --allow-root || echo "WP-CLI test failed, but continuing..."

# Wait for database to be ready
echo "Waiting for database to be ready..."
while ! nc -z "mariadb" 3306; do
    echo "Database not ready, waiting..."
    sleep 2
done
echo "Database is ready!"

# Change to WordPress directory
cd /var/www/html

# Download WordPress core if not present
if [ ! -f index.php ]; then
    echo "Downloading WordPress core..."
    wp core download --allow-root
fi

# Create wp-config.php if it doesn't exist
if [ ! -f wp-config.php ]; then
    echo "Creating wp-config.php..."
    wp config create --allow-root \
        --dbname="$MYSQL_DATABASE" \
        --dbuser="$WORDPRESS_DB_USER" \
        --dbpass="$WORDPRESS_DB_PASSWORD" \
        --dbhost="$WORDPRESS_DB_HOST" \
        --dbcharset="utf8mb4"
fi

# Check if WordPress is installed in the database
if ! wp core is-installed --allow-root 2>/dev/null; then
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
chown -R nobody:nobody /var/www/html
chmod -R 755 /var/www/html

echo "WordPress setup completed successfully!"

# Start PHP-FPM
exec php-fpm -F