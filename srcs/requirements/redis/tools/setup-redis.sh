#!/bin/sh
# =============================================================================
# REDIS SETUP SCRIPT FOR INCEPTION PROJECT
# =============================================================================
# This script configures Redis with optional password authentication
# and starts the Redis server with the proper configuration.

set -e

echo "Starting Redis configuration..."

# =============================================================================
# CONFIGURATION FILE SETUP
# =============================================================================
# Copy base configuration
cp /etc/redis/redis.conf /etc/redis/redis-configured.conf

# =============================================================================
# PASSWORD CONFIGURATION
# =============================================================================
# Set password if provided via environment variable
if [ -n "$REDIS_PASSWORD" ]; then
    echo "Setting Redis password authentication..."
    echo "requirepass $REDIS_PASSWORD" >> /etc/redis/redis-configured.conf
else
    echo "Warning: REDIS_PASSWORD not set, Redis will run without authentication"
fi

# =============================================================================
# DIRECTORY SETUP
# =============================================================================
# Ensure Redis has proper permissions for data directory
mkdir -p /data
chown redis:redis /data

# =============================================================================
# START REDIS SERVER
# =============================================================================
echo "Redis configuration completed."
echo "Starting Redis server..."

# Start Redis with configured settings
exec redis-server /etc/redis/redis-configured.conf