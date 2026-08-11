#!/bin/bash
set -e

mkdir -p /config/.config/labwc /config/.config/chromium/Default

cat > /config/.config/labwc/autostart <<'EOF'
#!/bin/bash
rm -f /config/.config/chromium/Singleton* /config/.config/chromium/Default/Singleton*
CHROME_CLI="${CHROME_CLI:---remote-debugging-address=127.0.0.1 --remote-debugging-port=9222 --remote-allow-origins=*}"
exec /usr/bin/chromium --no-sandbox --test-type --disable-dev-shm-usage --enable-features=UseOzonePlatform --ozone-platform=wayland ${CHROME_CLI}
EOF

# Ensure bookmarks and show_on_all_tabs in chromium config
python3 - <<'PY'
import json, os

bm_path = "/config/.config/chromium/Default/Bookmarks"
pref_path = "/config/.config/chromium/Default/Preferences"

# 1. Update/Create Bookmarks
bm_data = {"checksum": "", "roots": {"bookmark_bar": {"children": [], "id": "1", "name": "Bookmarks bar", "type": "folder"}, "other": {"children": [], "id": "2", "name": "Other bookmarks", "type": "folder"}, "synced": {"children": [], "id": "3", "name": "Mobile bookmarks", "type": "folder"}}, "version": 1}
if os.path.exists(bm_path):
    try:
        with open(bm_path, "r") as f:
            bm_data = json.load(f)
    except Exception:
        pass

children = bm_data.setdefault("roots", {}).setdefault("bookmark_bar", {}).setdefault("children", [])
urls = {c.get("url") for c in children if isinstance(c, dict)}

user = os.environ.get("CUSTOM_USER", "coder")
pwd = os.environ.get("PASSWORD", "")
ttyd_url = f"http://{user}:{pwd}@localhost:7681/" if pwd else "http://localhost:7681/"

if not any(c.get("guid") == "ttyd-terminal-bookmark" for c in children if isinstance(c, dict)):
    children.append({"date_added": "13300000000000000", "guid": "ttyd-terminal-bookmark", "id": "100", "name": "Web Terminal", "type": "url", "url": ttyd_url})
if "http://127.0.0.1:9222/json/version" not in urls:
    children.append({"date_added": "13300000000000000", "guid": "cdp-debugging-bookmark", "id": "101", "name": "Chromium CDP", "type": "url", "url": "http://127.0.0.1:9222/json/version"})

with open(bm_path, "w") as f:
    json.dump(bm_data, f, indent=3)

# 2. Enable bookmark bar in Preferences
pref_data = {}
if os.path.exists(pref_path):
    try:
        with open(pref_path, "r") as f:
            pref_data = json.load(f)
    except Exception:
        pass

pref_data.setdefault("bookmark_bar", {})["show_on_all_tabs"] = True

with open(pref_path, "w") as f:
    json.dump(pref_data, f, indent=3)
PY

chown -R coder:coder /config/.config 2>/dev/null || true
chmod +x /config/.config/labwc/autostart
