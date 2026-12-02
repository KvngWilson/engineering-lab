#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
export KUBECONFIG="$ROOT/cloud-infrastructure/kubeconfig"
require() { command -v "$1" >/dev/null || { echo "Missing tool: $1" >&2; exit 1; }; }
cluster_check() {
    require kubectl
    [[ -f "$KUBECONFIG" ]] || { echo 'Run make infra first' >&2; exit 1; }
    [[ "$(kubectl config current-context)" == kind-engineering-lab ]] || { echo 'Unexpected context' >&2; exit 1; }
    kubectl cluster-info >/dev/null
}
