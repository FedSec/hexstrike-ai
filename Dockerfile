FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    HEXSTRIKE_HOST=0.0.0.0 \
    HEXSTRIKE_PORT=8888

WORKDIR /app

# Install basic runtime dependencies plus Chromium for the optional browser agent.
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    chromium \
    chromium-driver \
    curl \
    dnsutils \
    git \
    libffi-dev \
    libssl-dev \
    nmap \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 10001 --shell /usr/sbin/nologin hexstrike \
    && mkdir -p /tmp/hexstrike_files /tmp/hexstrike_envs \
    && chown -R hexstrike:hexstrike /tmp/hexstrike_files /tmp/hexstrike_envs /home/hexstrike

COPY requirements.txt ./requirements.txt
RUN python -m pip install --upgrade pip && \
    python -m pip install -r requirements.txt

COPY --chown=hexstrike:hexstrike . .

USER 10001:10001

EXPOSE 8888

CMD ["python", "hexstrike_server.py", "--port", "8888"]
