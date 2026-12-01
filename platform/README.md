# Prometheus, Grafana & GitOps Platform

Follow root README. `make monitoring` installs kube-prometheus-stack with a generated admin secret and applies ServiceMonitor, PrometheusRule and Grafana dashboard. `make gitops` installs Argo CD and an AppProject limited to the demo repository and namespace. Chart versions can be overridden through `MONITORING_CHART_VERSION` and `ARGO_CHART_VERSION`. Alertmanager is local only: no external alert receiver configured. Dashboard and monitoring history are ephemeral. For persistent environments add PVCs, backup, TLS, SSO and alert routing.

## Exercises

1. Change replicas to 3 in Git, commit and push; observe Argo sync.
2. Change live replica count to 1 with kubectl; observe self-heal.
3. Start port-forward and generate controlled 503 traffic. Inspect Prometheus query `sum(rate(lab_http_requests_total{status="503"}[2m]))` and alert state.
4. Inspect workload restrictions, readiness/liveness probes and quota.

Default kind networking does not enforce NetworkPolicy; this lab does not claim network isolation. A production design needs an enforcing CNI and tested policies.
