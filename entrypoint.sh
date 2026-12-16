#!/bin/bash
set -e

if [ "${RENDER_DEPLOY:-}" = "true" ]; then
    exec /usr/local/bin/render-start.sh
fi

exec /usr/local/bin/startup.sh
