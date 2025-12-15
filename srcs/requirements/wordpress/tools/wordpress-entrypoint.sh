#!/bin/sh

echo "Starting WordPress setup..."

echo "Downloading WP-CLI..."
wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -O /usr/local/bin/wp
chmod +x /usr/local/bin/wp

cd /var/www/html

if [ ! -f wp-config.php ]; then
    echo "Installing WordPress..."
    
    echo "Downloading WordPress core..."
    php -d memory_limit=512M /usr/local/bin/wp core download --allow-root

    echo "Creating wp-config.php..."
    wp config create \
        --dbname="${WORDPRESS_DB_NAME}" \
        --dbuser="${WORDPRESS_DB_USER}" \
        --dbpass="$(cat /run/secrets/db_password)" \
        --dbhost="${MYSQL_HOST}" \
        --allow-root || echo "Failed to create wp-config.php"
    
    echo "Installing WordPress site..."
    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="Inception WordPress" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="$(cat /run/secrets/wordpress_admin_secret)" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --allow-root || echo "Failed to install WordPress core"
    
    wp user create "${WP_USER}" "${WP_USER_EMAIL}" --role=author --user_pass="$(cat /run/secrets/wordpress_user_secret)" --allow-root || echo "Failed to create regular user"
    sed -i 's/listen = 127.0.0.1:9000/listen = 9000/g' /etc/php*/php-fpm.d/www.conf || echo "Failed to set PHP-FPM listen address"
    sed -i 's/user = nobody/user = wpuser/g' /etc/php*/php-fpm.d/www.conf || echo "Failed to set PHP-FPM user"
    sed -i 's/group = nobody/group = wpuser/g' /etc/php*/php-fpm.d/www.conf || echo "Failed to set PHP-FPM group"

    echo "Configuring PHP upload limits..."
    sed -i 's/upload_max_filesize = .*/upload_max_filesize = 64M/g' /etc/php*/php.ini || echo "Failed to set upload_max_filesize"
    sed -i 's/post_max_size = .*/post_max_size = 64M/g' /etc/php*/php.ini || echo "Failed to set post_max_size"
    sed -i 's/max_execution_time = .*/max_execution_time = 300/g' /etc/php*/php.ini || echo "Failed to set max_execution_time"


    echo "Configuring Redis settings in wp-config.php..."
    wp config set WP_REDIS_HOST 'redis' --allow-root || echo "Failed to set WP_REDIS_HOST"
    wp config set WP_REDIS_PORT 6379 --raw --allow-root || echo "Failed to set WP_REDIS_PORT"
    wp config set WP_REDIS_PASSWORD "$(cat /run/secrets/redis_secret)" --allow-root || echo "Failed to set WP_REDIS_PASSWORD"
    wp config set WP_CACHE_KEY_SALT 'your-unique-site-salt' --allow-root || echo "Failed to set WP_CACHE_KEY_SALT"
    wp config set WP_CACHE true --raw --allow-root || echo "Failed to set WP_CACHE"

    echo "Configuring FTP settings in wp-config.php..."
    wp config set FTP_HOST 'ftp' --allow-root || echo "Failed to set FTP_HOST"
    wp config set FTP_USER 'ftpuser' --allow-root || echo "Failed to set FTP_USER"
    wp config set FTP_PASS "$(cat /run/secrets/ftp_secret)" --allow-root || echo "Failed to set FTP_PASS"
    wp config set FS_METHOD 'direct' --allow-root || echo "Failed to set FS_METHOD"

    wp plugin is-installed redis-cache --allow-root || wp plugin install redis-cache --allow-root
    wp plugin activate redis-cache --allow-root || echo "Failed to activate Redis object cache plugin"
    wp redis enable --allow-root || echo "Failed to enable Redis object cache"

    echo "Setting file permissions..."
    chown -R 1000:1000 /var/www/html
    chmod -R 755 /var/www/html
    chmod -R 775 /var/www/html/wp-content
    wp theme install silverstorm --activate --allow-root
    wp plugin install colibri-page-builder --activate --allow-root

    echo "WordPress installation complete!"
else
    echo "WordPress already installed, skipping setup..."
fi

echo "Starting PHP-FPM..."
exec php-fpm83 -F