# syntax=docker/dockerfile:1

FROM ghcr.io/linuxserver/baseimage-selkies:debiantrixie

ARG BUILD_DATE
ARG VERSION

LABEL build_version="Linuxserver.io Chromium desktop + ttyd ${VERSION} (${BUILD_DATE})"

ENV TITLE=Chromium \
    PIXELFLUX_WAYLAND=true \
    CHROME_CLI="--remote-debugging-address=127.0.0.1 --remote-debugging-port=9222 --remote-allow-origins=*"

RUN sed -i '/^dockremap:/d' /etc/passwd /etc/shadow /etc/group 2>/dev/null || true && \
    usermod -l coder -d /config abc && \
    groupmod -n coder abc && \
    find /etc/s6-overlay /defaults -type f -exec sed -i 's/\babc\b/coder/g' {} + 2>/dev/null || true

RUN apt-get update && \
    apt-get install -y --no-install-recommends chromium chromium-sandbox chromium-l10n && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /var/tmp/* /tmp/*

ARG TTYD_VERSION=1.7.7
RUN curl -fsSL -o /usr/local/bin/ttyd \
    "https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/ttyd.x86_64" && \
    chmod 0755 /usr/local/bin/ttyd

COPY custom-cont-init.d /custom-cont-init.d
COPY root /

EXPOSE 3000 3001 7681
VOLUME /config
