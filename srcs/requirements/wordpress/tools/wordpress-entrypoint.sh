#!/bin/sh

echo "Starting WordPress setup..."

echo "Downloading WP-CLI..."
wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -O /usr/local/bin/wp
chmod +x /usr/local/bin/wp

echo "Waiting for database to be ready..."
while ! nc -z mariadb 3306; do
    sleep 1
done
echo "Database is ready!"

cd /var/www/html

if [ ! -f wp-config.php ]; then
    echo "Installing WordPress..."
    
    echo "Downloading WordPress core..."
    php -d memory_limit=512M /usr/local/bin/wp core download --allow-root
    
    echo "Creating wp-config.php..."
    wp config create \
        --dbname="${WORDPRESS_DB_NAME}" \
        --dbuser="${WORDPRESS_DB_USER}" \
        --dbpass="${WORDPRESS_DB_PASSWORD}" \
        --dbhost="${MYSQL_DATABASE}" \
        --allow-root
    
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

sed -i 's/listen = 127.0.0.1:9000/listen = 9000/g' /etc/php*/php-fpm.d/www.conf

wp theme install inspiro --activate --allow-root

echo "Starting PHP-FPM..."
exec php-fpm83 -F