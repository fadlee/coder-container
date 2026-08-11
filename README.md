# Coder Container

A lightweight, self-contained developer workspace running inside Docker. It provides a full web desktop with **Chromium**, an embedded **Web Terminal (ttyd)**, and **Chromium Developer Tools / CDP (Chrome DevTools Protocol)** enabled by default for browser automation and testing.

Powered by [LinuxServer.io](https://www.linuxserver.io/) base images with Wayland/Selkies desktop stack for responsive web access.

---

## Features

- **Web Desktop (Wayland / Selkies)**: Access your browser-based desktop UI.
- **Embedded Web Terminal (`ttyd`)**: Integrated web terminal running as the non-root `coder` user.
- **Chromium CDP Support**: Remote debugging enabled on `127.0.0.1:9222` for Puppeteer, Playwright, or custom automation scripts.
- **Pre-configured Bookmarks Bar**: Direct links to Web Terminal and CDP status inside Chromium.
- **Single Non-Root User**: Runs fully under the default user `coder` (UID `1000`).

---

## Architecture & Service Ports

| Service | Container Internal Port | Exposed Host Port | Access Description |
| :--- | :--- | :--- | :--- |
| **Web Desktop (Selkies)** | `3000` (HTTP) / `3001` (HTTPS) | `6080` | `http://localhost:6080` |
| **Web Terminal (`ttyd`)** | `7681` | *Internal only* | `http://localhost:7681/` (inside desktop) |
| **Chromium CDP** | `9222` | *Internal only* | `http://127.0.0.1:9222/json/version` (inside desktop) |

---

## Getting Started

### Prerequisites

- Docker Engine (20.10+)
- Docker Compose v2+

### Installation & Launch

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd coder-container
   ```

2. **Build and start the container**:
   ```bash
   docker compose up -d --build
   ```

3. **Access the Web Desktop**:
   Open your browser and navigate to:
   ```text
   http://localhost:6080
   ```

---

## Configuration

Environment variables can be customized in `docker-compose.yml`:

```yaml
services:
  coding-desktop:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: coding-desktop
    restart: unless-stopped
    ports:
      - "6080:3000"
    environment:
      TZ: Asia/Jakarta
      PUID: 1000
      PGID: 1000
      PIXELFLUX_WAYLAND: "true"
      CUSTOM_USER: coder
      PASSWORD: change-me
    volumes:
      - ./workspace:/workspace
      - ./config:/config
    shm_size: "2gb"
```

### Volume Mounts

- `./workspace`: Workspace directory for user code/projects.
- `./config`: Persistent user configuration (Chromium profile, terminal config, desktop settings).

---

## Development & Automation

### Using Chromium CDP from Terminal

From inside the terminal (`ttyd` or container shell), you can interact directly with the CDP endpoint:

```bash
# Check CDP version & status
curl -s http://127.0.0.1:9222/json/version

# Target endpoints for Playwright / Puppeteer automation
curl -s http://127.0.0.1:9222/json/list
```

### Connecting with Puppeteer/Playwright

```js
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.connectOverCDP('http://127.0.0.1:9222');
  const context = browser.contexts()[0];
  const page = await context.newPage();
  await page.goto('https://example.com');
})();
```

---

## File Structure

```text
.
├── Dockerfile                  # Container definition based on Selkies Wayland stack
├── docker-compose.yml          # Container configuration and port bindings
├── custom-cont-init.d/
│   └── 01-setup-autostart.sh  # Desktop autostart, lock cleanup & bookmark initialization
├── root/                       # Custom s6 service definitions (e.g. ttyd)
├── config/                     # Mount point for persistent configs (ignored in git)
└── workspace/                  # Mount point for user projects (ignored in git)
```

---

## License

Distributed under the MIT License. See `LICENSE` for more details.
