#!/bin/sh

set -e

exec redis-server --protected-mode no --requirepass "${REDIS_PASSWORD}"