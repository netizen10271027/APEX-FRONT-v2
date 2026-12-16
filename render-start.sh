#!/bin/bash
set -e

PORT="${PORT:-10000}"
sed "s/__PORT__/${PORT}/g" /usr/local/share/apex-render-nginx.conf > /etc/nginx/conf.d/default.conf
rm -f /etc/nginx/sites-enabled/default

nginx -t
nginx

exec npm run start:server
