#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"
mkdir -p artifacts
# Requires locally installed Trivy and a working Docker daemon.
trivy fs --scanners vuln,secret,misconfig --severity HIGH,CRITICAL --exit-code 1 --skip-dirs artifacts .
docker build --pull -t lab-api:ci app
trivy image --format cyclonedx --output artifacts/sbom.cdx.json lab-api:ci
trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 lab-api:ci
