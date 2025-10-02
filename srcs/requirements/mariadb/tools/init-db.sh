#!/bin/bash

# Wait for MariaDB to be ready
echo "Waiting for MariaDB to start..."
until mariadb-admin ping -h localhost --silent; do
    sleep 1
done

echo "MariaDB is ready. Initializing database..."

# Create database and user if they don't exist
mariadb -u root -p"${MYSQL_ROOT_PASSWORD}" << EOF
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOF

echo "Database initialization completed."