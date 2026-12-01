# Terraform & Kubernetes Infrastructure Lab

From root: `make infra`, `make deploy`, `make smoke`. Run `terraform -chdir=cloud-infrastructure plan` to inspect changes. This provisions kind on Docker, not AWS/Azure. The two nodes demonstrate scheduling, not high availability (one control plane, one physical host). The provider is pinned to 0.8.0; the node image tag can be overridden with `-var=node_image=...`. Use a verified digest and supported Kubernetes release for long-term use. State and kubeconfig contain sensitive information. Destroy with `make destroy`.
