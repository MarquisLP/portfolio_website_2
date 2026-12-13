#!/usr/bin/env bash
set -euo pipefail

# Launch bash in one of the editor containers.
# Prefers Podman if available, falls back to Docker.
# RUN FROM REPO ROOT
#
# Usage:  ./dev_commands/edit_nvim.sh

if command -v podman >/dev/null 2>&1; then
    COMPOSE=(podman-compose)
elif command -v docker >/dev/null 2>&1; then
    COMPOSE=(docker compose)
else
    echo "Error: neither podman nor docker found in system PATH" >&2
    exit 1
fi

COMPOSE+=(-f compose.yml)

# --- 3. Exec ---------------------------------------------------------
exec "${COMPOSE[@]}" exec "portfolio-editor" /bin/bash

