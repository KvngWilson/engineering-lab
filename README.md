# Engineering Infrastructure & Security Lab

**Cloud Infrastructure | Platform Engineering | Linux Systems | DevSecOps**

A local-first portfolio lab demonstrating infrastructure provisioning, Kubernetes deployment, observability, GitOps, Linux administration and secure container delivery. This is a learning environment, not a production-ready platform.

## Architecture

```mermaid
flowchart LR
  TF[Terraform] --> K[kind Kubernetes cluster]
  Git[Git repository] --> Argo[Argo CD]
  Argo --> K
  K --> API[Hardened Python API]
  API --> Prom[Prometheus]
  Prom --> Graf[Grafana]
  Prom --> AM[Alertmanager]
  Git --> CI[GitHub Actions]
  CI --> Scan[Trivy + SBOM]
  Scan --> Registry[GHCR signed image]
  Linux[Linux toolkit] --> Host[Linux host / VM]
```

The local workload uses a kind-loaded image. The release pipeline publishes a separate signed image; promotion to a registry-backed deployment is manual by design. GitOps owns the application manifests, not the Helm-installed platform components.

## Modules

| Module | Evidence |
|---|---|
| `cloud-infrastructure/` | Terraform-managed two-node local Kubernetes cluster |
| `platform/` | Kustomize workload, restricted Pod Security, quotas, disruption budget, Argo CD application, Prometheus rules and Grafana dashboard |
| `linux-toolkit/` | Host reporting, disk thresholds, backup integrity, systemd timer, Ansible setup |
| `devsecops/` and `.github/` | Automated tests, static/config/secret scanning, image scanning, CycloneDX SBOM, signed releases and provenance |
| `app/` | Tested dependency-free Python HTTP API with metrics and simulated failures |

## Prerequisites

Linux or WSL2 with working Docker, Terraform >=1.6, kind, kubectl, Helm 3, Python 3, curl, OpenSSL, GNU Make. Recommend 8 CPU threads and 16 GB RAM for the full stack; smaller machines may need to run modules separately. Internet access is required for images, providers, charts and GitHub workflows. Install tools from official sources. Use an isolated VM for root-level Linux automation. No paid cloud account required for local use.

## Quick start

```bash
make test
make infra
make deploy
make smoke
make monitoring
```

Each Kubernetes script uses the lab-specific kubeconfig and checks its context. Terraform apply/destroy are interactive. Inspect the generated provider lockfile and commit it after verification. Never commit kubeconfig or state. To access services in separate terminals:

```bash
export KUBECONFIG="$PWD/cloud-infrastructure/kubeconfig"
kubectl -n lab-app port-forward svc/lab-api 8080:8080
kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80
kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090
```

Open http://localhost:3000 for Grafana and http://localhost:9090 for Prometheus. Retrieve the locally generated Grafana password with `kubectl -n monitoring get secret grafana-admin -o jsonpath='{.data.admin-password}' | base64 -d; echo`. User is `admin`. Do not expose these ports publicly. Run `bash scripts/load.sh` while the API port-forward runs to generate errors; check the Engineering Lab API dashboard and alert rules (allow several minutes).

## GitOps

Push this project to your own public GitHub repository, then:

```bash
GITOPS_REPO_URL=https://github.com/YOUR-USER/YOUR-REPO.git GITOPS_REVISION=main make gitops
kubectl --kubeconfig cloud-infrastructure/kubeconfig -n argocd get applications
```

The initial `make deploy` loads the local image. Argo CD reconciles the committed manifests; change replicas in Git and observe synchronization. Avoid running `make deploy` repeatedly once Argo owns the workload. For app code changes in local mode rebuild/load the image and manually restart pods; for real GitOps promotion use an immutable registry digest instead (see devsecops README). Use a public demo repo without secrets; private repositories require separate Argo CD credential configuration.

## Cleanup

`make destroy` removes the Terraform-managed lab cluster and its workloads, dashboards and secrets. It does not delete images, your GitHub repository or installed Linux host tools. See Linux module README for removal instructions. Do not use the lab kubeconfig against production clusters.

## Verification status

See `docs/VALIDATION.md`. Toolchain versions are example baselines, not a claim of current latest versions or zero vulnerabilities. Update and scan dependencies before real deployment. Helm chart upgrades and GitHub action versions require review. The CI scanner deliberately fails on HIGH/CRITICAL findings; investigate them rather than bypassing the gate.

## Portfolio evidence

Capture your own screenshots of Terraform plan/apply, healthy pods, Grafana dashboard and firing alert, Argo CD drift correction, Linux backup integrity checks, and a successful signed release. Document failures and remediation in `docs/CASE-STUDY.md`. Do not publish secrets, credentials or private infrastructure details. Do not claim production experience from this lab alone.
