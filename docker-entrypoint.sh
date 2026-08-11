#!/bin/sh
set -e

chown -R coder:coder /config /workspace 2>/dev/null || true

exec "$@"
