# Redis Service for Inception Project

This directory contains the Redis caching server configuration for the Inception project, providing high-performance caching for WordPress.

## Features

- **High-Performance Caching**: Redis in-memory data structure store
- **WordPress Integration**: Optimized for WordPress object caching
- **Security**: Password authentication and disabled dangerous commands
- **Memory Management**: LRU eviction policy with 256MB limit
- **Docker Optimized**: Configured for container networking

## Environment Variables

- `REDIS_PASSWORD`: Password for Redis authentication (recommended)

## File Structure

```
redis/
├── Dockerfile              # Container build instructions
├── conf/
│   └── redis.conf          # Redis server configuration
├── tools/
│   └── setup-redis.sh      # Redis setup and startup script
└── README.md               # This documentation
```

## Usage

Redis runs on port 6379 (internal to Docker network only).

### Connecting from WordPress

Redis is accessible from other containers via:
- **Host**: redis (Docker service name)
- **Port**: 6379
- **Password**: Set via `REDIS_PASSWORD` environment variable

### WordPress Integration

To use Redis with WordPress, install a Redis object cache plugin like:
- Redis Object Cache
- W3 Total Cache (with Redis backend)

## Configuration Features

- **Memory Limit**: 256MB with LRU eviction
- **Security**: Dangerous commands disabled
- **Performance**: Optimized for caching workloads
- **Logging**: Configurable logging levels
- **Health Checks**: Built-in container health monitoring

## Security Features

- Password authentication (when REDIS_PASSWORD is set)
- Disabled dangerous commands (FLUSHALL, CONFIG, etc.)
- Network binding restricted to Docker network
- No persistent storage (cache only)