FROM python:3.12-slim-bookworm

ENV GODOT_RELEASE=4.8-stable \
    GODOT_TEMPLATES_DIR=/root/.local/share/godot/export_templates/4.8.stable \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl unzip \
      libasound2 libfontconfig1 libgl1 libpulse0 libudev1 \
      libwayland-client0 libx11-6 libxcursor1 libxi6 libxinerama1 \
      libxkbcommon0 libxrandr2 \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/godot /tmp/godot-templates "$GODOT_TEMPLATES_DIR" \
    && curl -fsSL "https://github.com/godotengine/godot/releases/download/${GODOT_RELEASE}/Godot_v${GODOT_RELEASE}_linux.x86_64.zip" -o /tmp/godot.zip \
    && unzip -q /tmp/godot.zip -d /opt/godot \
    && mv /opt/godot/Godot_v${GODOT_RELEASE}_linux.x86_64 /usr/local/bin/godot \
    && chmod +x /usr/local/bin/godot \
    && curl -fsSL "https://github.com/godotengine/godot/releases/download/${GODOT_RELEASE}/Godot_v${GODOT_RELEASE}_export_templates.tpz" -o /tmp/godot-templates.tpz \
    && unzip -q /tmp/godot-templates.tpz -d /tmp/godot-templates \
    && cp -a /tmp/godot-templates/templates/. "$GODOT_TEMPLATES_DIR/" \
    && rm -rf /tmp/godot.zip /tmp/godot-templates.tpz /tmp/godot-templates /opt/godot

WORKDIR /app
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY . ./

RUN mkdir -p web-build \
    && godot --headless --editor --path /app --import --quit \
    && godot --headless --path /app --export-release "Web" /app/web-build/index.html \
    && test -s /app/web-build/index.html

EXPOSE 10000
CMD ["sh", "-c", "gunicorn --bind 0.0.0.0:${PORT:-10000} --workers 2 --threads 4 --timeout 120 app:app"]
