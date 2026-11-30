#!/bin/bash

set -euo pipefail

REQUESTS="${1:-30}"

for ((i=1; i<=REQUESTS; i++)); do
    curl -fsS --max-time 15 \
        http://localhost:8080/instance |
        jq -r '.hostname'
done | sort | uniq -c | sort -nr