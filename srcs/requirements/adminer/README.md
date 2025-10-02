# Adminer Service for Inception Project

This directory contains the Adminer database management tool configuration for the Inception project, providing a web-based interface for database administration.

## Features

- **Database Management**: Web-based interface for MariaDB administration
- **Easy Access**: Simple browser-based database operations
- **Secure**: Only accessible via configured ports
- **Lightweight**: Minimal resource footprint

## File Structure

```
adminer/
├── Dockerfile              # Container build instructions
└── README.md               # This documentation
```

## Usage

Adminer runs on port 8080 and is accessible via web browser.

### Accessing Adminer

1. Start the services: `make up`
2. Open browser to: `http://localhost:8080`
3. Login with database credentials:
   - **System**: MySQL
   - **Server**: mariadb
   - **Username**: Value from `MYSQL_USER` env var
   - **Password**: Value from `MYSQL_PASSWORD` env var
   - **Database**: Value from `MYSQL_DATABASE` env var

### Database Operations

Through Adminer you can:
- Browse database tables
- Execute SQL queries
- Import/export data
- Manage database structure
- View WordPress data

## Security Notes

- Adminer is exposed on port 8080 - use with caution in production
- Only database users configured in environment variables can access
- Consider using strong passwords for database access
- Access is restricted to the Docker network and exposed port