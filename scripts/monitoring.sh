#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
cluster_check
require helm
require openssl
: "${MONITORING_CHART_VERSION:=65.8.1}"
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
if ! kubectl -n monitoring get secret grafana-admin >/dev/null 2>&1; then
    password=$(openssl rand -hex 24)
    printf 'admin-user=admin\nadmin-password=%s\n' "$password" | kubectl -n monitoring create secret generic grafana-admin --from-env-file=/dev/stdin
fi
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts --force-update
helm repo update prometheus-community
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack --version "$MONITORING_CHART_VERSION" -n monitoring -f "$ROOT/platform/observability/values.yaml" --wait --timeout 15m
kubectl apply -f "$ROOT/platform/observability/lab-monitoring.yaml"
kubectl apply -f "$ROOT/platform/observability/dashboard.yaml"
