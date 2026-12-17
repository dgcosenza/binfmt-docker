# Security Policy

Maintained by **Daniel G. Cosenza from FNX Labs**.

## Supported Versions

Only the latest daily build of `dgcosenza/binfmt` compiled from official `tonistiigi/binfmt` and `qemu/qemu` sources into a minimal `scratch` runtime is actively maintained and receives automated security rebuilds.

## Automated Vulnerability Scanning

Every build in GitHub Actions is compiled from official upstream source with a current Go toolchain and scanned with both **Trivy** and **Grype**, plus an **SPDX SBOM** artifact:

- **Hard gate:** Builds fail and refuse publication if either Trivy (`--ignore-unfixed`) or Grype (`--only-fixed --fail-on negligible`, all severities) detects any **fixable vulnerability of any severity** in Go modules or packaged binaries.
- **Daily rebuilds:** Scheduled daily builds run with `--no-cache`, resolve the latest `tonistiigi/binfmt` commit, QEMU version, Alpine builder digest, and Go toolchain.
- **Unfixed advisories:** Advisories without an upstream vendor fix are recorded in CI artifacts (`trivy-report`) and cleared automatically once upstream releases a fix.

## Reporting a Vulnerability

- **Container packaging or CI issues:** Open a private security advisory via GitHub Security Advisories on [`dgcosenza/binfmt-docker`](https://github.com/dgcosenza/binfmt-docker/security/advisories/new).
- **Upstream `binfmt` / `QEMU` issues:** Report via [`tonistiigi/binfmt`](https://github.com/tonistiigi/binfmt) or [QEMU Security](https://www.qemu.org/contribute/security-process/).
