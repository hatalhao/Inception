#!/bin/ash
# =============================================================================
# FTP USER SETUP SCRIPT FOR INCEPTION PROJECT
# =============================================================================
# This script sets up FTP users and configures the FTP server for WordPress
# file access in a Docker container environment.

set -e

echo "Starting FTP server configuration..."

# =============================================================================
# CREATE FTP USER WITH PASSWORD
# =============================================================================
# Set password for ftpuser from environment variable
if [ -n "$FTP_USER_PASSWORD" ]; then
    echo "Setting password for ftpuser..."
    echo "ftpuser:$FTP_USER_PASSWORD" | chpasswd
else
    echo "Warning: FTP_USER_PASSWORD not set, using default password"
    echo "ftpuser:ftpuser" | chpasswd
fi

# =============================================================================
# SETUP FTP DIRECTORIES
# =============================================================================
# Create user-specific FTP directory
echo "Setting up FTP directories..."
mkdir -p /var/ftp/ftpuser
chown ftpuser:ftpuser /var/ftp/ftpuser

# Create upload directory
mkdir -p /var/ftp/ftpuser/uploads
chown ftpuser:ftpuser /var/ftp/ftpuser/uploads

# If WordPress volume is mounted, create symlink for easy access
if [ -d "/var/www/html" ]; then
    echo "Creating symlink to WordPress files..."
    ln -sf /var/www/html /var/ftp/ftpuser/wordpress
fi

# =============================================================================
# SETUP USER LIST FOR VSFTPD
# =============================================================================
# Create user list file (whitelist of allowed users)
echo "Creating user list..."
mkdir -p /etc/vsftpd
echo "ftpuser" > /etc/vsftpd/user_list

# =============================================================================
# SETUP LOGGING
# =============================================================================
# Create log directory and file
echo "Setting up logging..."
mkdir -p /var/log
touch /var/log/vsftpd.log
chmod 644 /var/log/vsftpd.log

# =============================================================================
# START VSFTPD
# =============================================================================
echo "FTP server configuration completed."
echo "Starting vsftpd..."

# Start vsftpd in foreground mode
exec vsftpd /etc/vsftpd/vsftpd.conf