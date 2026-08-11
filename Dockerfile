FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:99
ENV TZ=Asia/Jakarta

RUN apt-get update && apt-get install -y \
    chromium \
    xvfb \
    openbox \
    xterm \
    dbus-x11 \
    x11vnc \
    x11-xserver-utils \
    novnc \
    websockify \
    supervisor \
    curl \
    wget \
    git \
    ca-certificates \
    unzip \
    zip \
    jq \
    vim \
    nano \
    less \
    procps \
    htop \
    iputils-ping \
    net-tools \
    dnsutils \
    python3 \
    python3-pip \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# --------------------------------------------------
# Node.js
# --------------------------------------------------

RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get update \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# --------------------------------------------------
# ttyd - Web terminal
# --------------------------------------------------

RUN wget -O /usr/local/bin/ttyd \
    https://github.com/tsl0922/ttyd/releases/download/1.7.7/ttyd.x86_64 \
    && chmod +x /usr/local/bin/ttyd

# --------------------------------------------------
# User
# --------------------------------------------------

RUN useradd \
    --create-home \
    --shell /bin/bash \
    --uid 1000 \
    coder

RUN mkdir -p \
    /workspace \
    /config \
    /var/log/supervisor

RUN chown -R coder:coder \
    /workspace \
    /config \
    /home/coder

# --------------------------------------------------
# Chromium startup
# --------------------------------------------------

COPY start-chromium.sh /usr/local/bin/start-chromium.sh
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf

RUN chmod +x \
    /usr/local/bin/start-chromium.sh \
    /usr/local/bin/docker-entrypoint.sh

WORKDIR /workspace

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]

