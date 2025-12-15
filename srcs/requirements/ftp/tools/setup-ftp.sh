#!/bin/ash

set -e

echo "Starting FTP server configuration..."
echo "Setting password for ftpuser..."
echo "ftpuser:$(cat /run/secrets/ftp_secret)" | chpasswd

chown -R ftpuser:ftpuser /var/www/wordpress

echo "Creating user list..."
echo "ftpuser" > /etc/vsftpd/user_list

echo "Setting up logging..."
touch /var/log/vsftpd.log
chmod 644 /var/log/vsftpd.log

echo "FTP server configuration completed."
echo "Starting vsftpd..."

exec vsftpd /etc/vsftpd/vsftpd.conf