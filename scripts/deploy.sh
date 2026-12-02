#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
cluster_check
require docker
require kind
docker build -t lab-api:local "$ROOT/app"
kind load docker-image lab-api:local --name engineering-lab
kubectl apply -k "$ROOT/platform/gitops/base"
kubectl -n lab-app rollout restart deployment/lab-api
kubectl -n lab-app rollout status deployment/lab-api --timeout=180s
