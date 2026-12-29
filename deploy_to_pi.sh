#!/usr/bin/env bash
set -euo pipefail

# Überträgt die nginx-Konfiguration auf den Pi und startet den Reverse Proxy.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PI_HOST="${PI_HOST:-markgrafen-pi}"
PI_USER="${PI_USER:-${USER:-$(id -un)}}"
PI_SSH_TARGET="${PI_SSH_TARGET:-${PI_USER}@${PI_HOST}}"
PI_DOCKER="${PI_DOCKER:-docker}"

echo "Lege \$HOME/nginx auf ${PI_SSH_TARGET} an ..."
ssh "${PI_SSH_TARGET}" 'mkdir -p "$HOME/nginx"'

echo "Übertrage nginx-Konfiguration nach ${PI_SSH_TARGET}:nginx/ ..."
scp \
    "${SCRIPT_DIR}/nginx.config" \
    "${SCRIPT_DIR}/docker-compose.yaml" \
    "${PI_SSH_TARGET}:nginx/"

echo "Starte nginx auf ${PI_SSH_TARGET} ..."
# PI_DOCKER wird lokal expandiert; $HOME soll erst auf dem Pi expandiert werden.
ssh "${PI_SSH_TARGET}" "cd \"\$HOME/nginx\" && ${PI_DOCKER} compose up -d --force-recreate"

echo "Fertig. nginx leitet HTTP auf Port 80 an 127.0.0.1:8080 weiter."
