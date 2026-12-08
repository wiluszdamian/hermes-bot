#!/bin/sh
# Uruchamiane jako entrypoint kontenera, przed oryginalnym entrypointem obrazu.
# 1. Czyści niedokończoną publikację zależności (jeśli została po przerwanym starcie).
# 2. Wgrywa naszą konfigurację do /opt/data/config.yaml.
# 3. Oddaje sterowanie oryginalnemu entrypointowi (s6).
set -e

find /opt/data/installs -name publication.json -delete 2>/dev/null || true

mkdir -p /opt/data
cp -f /seed/config.yaml /opt/data/config.yaml
chown hermes:hermes /opt/data/config.yaml 2>/dev/null || true

exec /opt/hermes/docker/entrypoint-dispatch.sh "$@"
