#!/bin/sh

set -e

case "${DOMAIN_NAME:-}" in
    ''|*[!A-Za-z0-9.-]*)
        echo "DOMAIN_NAME must be a valid hostname" >&2
        exit 1
        ;;
esac

sed -i "s/__DOMAIN_NAME__/${DOMAIN_NAME}/g" /etc/nginx/http.d/default.conf

exec nginx -g "daemon off;"
