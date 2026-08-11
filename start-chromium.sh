#!/bin/bash

set -e

export DISPLAY=:99
export HOME=/home/coder
export XDG_CONFIG_HOME=/config
export XDG_CACHE_HOME=/tmp/coder-cache

mkdir -p /config/chromium "$XDG_CACHE_HOME"
rm -f /config/chromium/SingletonCookie /config/chromium/SingletonLock /config/chromium/SingletonSocket

exec chromium \
    --no-sandbox \
    --disable-dev-shm-usage \
    --disable-gpu \
    --disable-crash-reporter \
    --disable-crashpad \
    --disable-breakpad \
    --crash-dumps-dir=/tmp \
    --start-maximized \
    --user-data-dir=/config/chromium \
    --remote-debugging-address=0.0.0.0 \
    --remote-debugging-port=9222 \
    --remote-allow-origins=* \
    --no-first-run \
    --no-default-browser-check \
    "about:blank"
