#!/usr/bin/env bash
set -euo pipefail
# Only targets the local demo port-forward; intentionally bounded.
for i in {1..90}; do
    curl -fsS --max-time 2 http://127.0.0.1:8080/ >/dev/null
    status=$(curl -sS --max-time 2 -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/error)
    [[ "$status" == 503 ]]
    sleep 1
done
