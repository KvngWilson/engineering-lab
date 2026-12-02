#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
cluster_check
require curl
kubectl -n lab-app rollout status deploy/lab-api --timeout=120s
kubectl -n lab-app port-forward svc/lab-api 18080:8080 --address 127.0.0.1 > /dev/null 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true' EXIT
for i in {1..20}; do
    kill -0 "$pid" || exit 1
    if curl -fsS http://127.0.0.1:18080/healthz; then break; fi
    sleep 1
done
curl -fsS http://127.0.0.1:18080/readyz
curl -fsS http://127.0.0.1:18080/metrics | grep '^lab_http_requests_total'
