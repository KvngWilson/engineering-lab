# Secure Software Supply Chain Pipeline

CI runs on pushes, PRs and manual dispatch with read-only repository permissions. Release runs on version tags (`v*`) with package publishing, OIDC and attestation permissions. Protect release tags and review workflows before enabling. Use a public repository for straightforward keyless signing and public artifact verification; private repository attestation support depends on GitHub plan.

Flow: unit tests -> filesystem / secret / configuration scan -> build -> SBOM -> image vulnerability gate -> publish -> keyless Cosign signature -> build provenance. The image is built once per release and the exact scanned local image is pushed. No long-lived signing key required.

Local scan: install Trivy from official sources, then `bash devsecops/scan.sh`. Reports are written to ignored `artifacts/`.

Release after reviewing CI: `git tag v0.1.0 && git push origin v0.1.0`. Check the workflow and copy the published digest from GHCR. Verify against your exact repository and tag:

```bash
cosign verify ghcr.io/OWNER/REPO@sha256:DIGEST \
  --certificate-identity 'https://github.com/OWNER/REPO/.github/workflows/release.yml@refs/tags/v0.1.0' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
gh attestation verify oci://ghcr.io/OWNER/REPO@sha256:DIGEST --repo OWNER/REPO
```

Replace placeholders. Ensure the package is public or authenticate before verification. Promote manually by changing `image` in `platform/gitops/base/workload.yaml` to the verified GHCR digest and `imagePullPolicy` to `IfNotPresent`; commit and let Argo reconcile. Private images require pull credentials. There is no admission signature enforcement in this lab: verification is an operator step. The release SBOM is uploaded as a workflow artifact, not signed or attested. For stronger production controls pin all actions and base images to verified immutable SHAs, add policy admission, branch/tag protection, signed SBOM attestations and dependency updates. Action tags and base image tags are intentionally readable starter references, not immutable pins.
