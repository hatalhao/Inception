#!/bin/ash

set -e

echo "Starting FTP server configuration..."
echo "Setting password for ftpuser..."
echo "ftpuser:$FTP_USER_PASSWORD" | chpasswd

chown ftpuser:ftpuser /var/ftp/ftpuser/uploads

# If WordPress volume is mounted, create symlink for easy access
if [ -d "/var/www/html" ]; then
    echo "Creating symlink to WordPress files..."
    ln -sf /var/www/html /var/ftp/ftpuser/wordpress
fi

# Create user list file (whitelist of allowed users)
echo "Creating user list..."
echo "ftpuser" > /etc/vsftpd/user_list

# Create log directory and file
echo "Setting up logging..."
touch /var/log/vsftpd.log
chmod 644 /var/log/vsftpd.log

echo "FTP server configuration completed."
echo "Starting vsftpd..."

# Start vsftpd in foreground mode
exec vsftpd /etc/vsftpd/vsftpd.conf