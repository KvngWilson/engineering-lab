#!/usr/bin/env bash
source "$(dirname "$0")/common.sh"
cluster_check
require helm
: "${GITOPS_REPO_URL:?Set GITOPS_REPO_URL to your public HTTPS Git repository}"
: "${GITOPS_REVISION:=main}"
: "${ARGO_CHART_VERSION:=7.7.16}"
[[ "$GITOPS_REPO_URL" =~ ^https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(\.git)?$ ]] || { echo 'Expected a public GitHub HTTPS URL' >&2; exit 1; }
[[ "$GITOPS_REVISION" =~ ^[A-Za-z0-9._/-]+$ ]] || exit 1
helm repo add argo https://argoproj.github.io/argo-helm --force-update
helm repo update argo
helm upgrade --install argocd argo/argo-cd --version "$ARGO_CHART_VERSION" -n argocd --create-namespace --wait --timeout 10m
kubectl apply -f - <<EOF
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: engineering-lab
  namespace: argocd
spec:
  sourceRepos: ["$GITOPS_REPO_URL"]
  destinations:
    - server: https://kubernetes.default.svc
      namespace: lab-app
  clusterResourceWhitelist:
    - group: ""
      kind: Namespace
---
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: lab-api
  namespace: argocd
spec:
  project: engineering-lab
  source:
    repoURL: "$GITOPS_REPO_URL"
    targetRevision: "$GITOPS_REVISION"
    path: platform/gitops/base
  destination:
    server: https://kubernetes.default.svc
    namespace: lab-app
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
EOF
