#!/bin/bash

set -euo pipefail

REPLICAS="${1:-3}"

if ! [[ "$REPLICAS" =~ ^[1-9][0-9]*$ ]]; then
    echo "Error: replicas must be a positive integer."
    exit 1
fi

cd "$(dirname "$0")/.."

echo "Starting project with $REPLICAS Order replicas..."

docker compose up -d --build --scale order="$REPLICAS"