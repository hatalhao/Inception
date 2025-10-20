#!/bin/sh

set -e

# Function to log messages
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

# Function to check if MariaDB is running
is_mariadb_running() {
    mysqladmin ping -h localhost --silent 2>/dev/null
}

# Function to wait for MariaDB to be ready
wait_for_mariadb() {
    log "Waiting for MariaDB to start..."
    local timeout=60
    local count=0
    
    while ! is_mariadb_running; do
        sleep 1
        count=$((count + 1))
        if [ $count -ge $timeout ]; then
            log "ERROR: MariaDB failed to start within $timeout seconds"
            exit 1
        fi
    done
    log "MariaDB is ready"
}

# Function to initialize MariaDB data directory
init_mariadb() {
    if [ ! -d "/var/lib/mysql/mysql" ]; then
        log "Initializing MariaDB data directory..."
        # Ensure proper ownership before initialization
        chown -R mysql:mysql /var/lib/mysql
        mysql_install_db --user=mysql --datadir=/var/lib/mysql --rpm
        # Fix permissions again after initialization
        chown -R mysql:mysql /var/lib/mysql
        chmod -R 755 /var/lib/mysql
        log "MariaDB data directory initialized"
    else
        log "MariaDB data directory already exists"
        # Always fix permissions on existing directory
        chown -R mysql:mysql /var/lib/mysql
        chmod -R 755 /var/lib/mysql
        # Remove any stale lock files
        rm -f /var/lib/mysql/aria_log_control
        rm -f /var/lib/mysql/*.pid
    fi
}

# Function to start MariaDB in background
start_mariadb_background() {
    log "Starting MariaDB in background..."
    mysqld_safe --user=mysql --datadir=/var/lib/mysql --socket=/var/run/mysqld/mysqld.sock --port=3306 &
    MARIADB_PID=$!
    wait_for_mariadb
}

# Function to secure MariaDB installation
secure_mariadb() {
    log "Securing MariaDB installation..."
    
    # Set root password and remove anonymous users
#     mysql -u root << EOF
# ALTER USER mysql.user SET Password=PASSWORD('${MYSQL_ROOT_PASSWORD}') WHERE User='root';
# DELETE FROM mysql.user WHERE User='';
# DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');
# DROP DATABASE IF EXISTS test;
# DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
# FLUSH PRIVILEGES;
# EOF

    mysql -u root << EOF
ALTER USER 'root'@'localhost' IDENTIFIED VIA mysql_native_password;
SET PASSWORD FOR 'root'@'localhost' = PASSWORD('${MYSQL_ROOT_PASSWORD}');
FLUSH PRIVILEGES;
EOF
    
    log "MariaDB installation secured"
}

# Function to create application database and user
create_database_and_user() {
    log "Creating database and user..."
    
    mysql -u root -p"${MYSQL_ROOT_PASSWORD}" << EOF
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOF
    
    log "Database '${MYSQL_DATABASE}' and user '${MYSQL_USER}' created successfully"
}

# Function to stop background MariaDB
stop_mariadb_background() {
    log "Stopping background MariaDB..."
    mysqladmin -u root -p"${MYSQL_ROOT_PASSWORD}" shutdown
    wait $MARIADB_PID 2>/dev/null || true
    log "Background MariaDB stopped"
}

# Main initialization function
initialize_mariadb() {
    # Create necessary directories
    mkdir -p /var/run/mysqld
    mkdir -p /var/log/mysql
    chown -R mysql:mysql /var/run/mysqld
    chown -R mysql:mysql /var/log/mysql
    chown -R mysql:mysql /var/lib/mysql
    
    # Initialize MariaDB if needed
    init_mariadb
    
    # Check if this is the first run (no root password set)
    if [ ! -f "/var/lib/mysql/.initialized" ]; then
        log "First run detected, initializing MariaDB..."
        
        # Start MariaDB in background for initial setup
        start_mariadb_background
        
        # Secure the installation
        secure_mariadb
        
        # Create application database and user
        create_database_and_user
        
        # Stop background MariaDB
        stop_mariadb_background
        
        # Mark as initialized
        touch /var/lib/mysql/.initialized
        log "MariaDB initialization completed"
    else
        log "MariaDB already initialized, skipping setup"
    fi
}

# Function to start MariaDB in foreground
start_mariadb_foreground() {
    log "Starting MariaDB in foreground..."
    exec mysqld --user=mysql --console --port=3306 --bind-address=0.0.0.0
}

# Validate required environment variables
if [ -z "$MYSQL_ROOT_PASSWORD" ]; then
    log "ERROR: MYSQL_ROOT_PASSWORD is not set"
    exit 1
fi

if [ -z "$MYSQL_DATABASE" ]; then
    log "ERROR: MYSQL_DATABASE is not set"
    exit 1
fi

if [ -z "$MYSQL_USER" ]; then
    log "ERROR: MYSQL_USER is not set"
    exit 1
fi

if [ -z "$MYSQL_PASSWORD" ]; then
    log "ERROR: MYSQL_PASSWORD is not set"
    exit 1
fi

# Main execution
log "Starting MariaDB entrypoint script..."

# Initialize MariaDB
initialize_mariadb

# Start MariaDB in foreground
start_mariadb_foreground
