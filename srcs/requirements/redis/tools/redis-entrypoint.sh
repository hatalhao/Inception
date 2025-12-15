#!/bin/sh

set -e

exec redis-server --protected-mode no --requirepass "$(cat /run/secrets/redis_secret)"