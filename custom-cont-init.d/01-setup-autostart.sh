#!/bin/bash
set -e

mkdir -p /config/.config/labwc
cat > /config/.config/labwc/autostart <<'EOF'
#!/bin/bash
CHROME_CLI="${CHROME_CLI:---remote-debugging-address=127.0.0.1 --remote-debugging-port=9222 --remote-allow-origins=*}"
exec /usr/bin/chromium --no-sandbox --disable-dev-shm-usage --enable-features=UseOzonePlatform --ozone-platform=wayland ${CHROME_CLI}
EOF

chown -R abc:abc /config/.config
chmod +x /config/.config/labwc/autostart
