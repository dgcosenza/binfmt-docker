# Binfmt (QEMU User-Mode) Docker Image (`dgcosenza/binfmt`)

[![Daily Binfmt image](https://github.com/dgcosenza/binfmt-docker/actions/workflows/daily.yml/badge.svg)](https://github.com/dgcosenza/binfmt-docker/actions/workflows/daily.yml)
[![Public content check](https://github.com/dgcosenza/binfmt-docker/actions/workflows/public-check.yml/badge.svg)](https://github.com/dgcosenza/binfmt-docker/actions/workflows/public-check.yml)
[![Gitleaks secret scan](https://github.com/dgcosenza/binfmt-docker/actions/workflows/gitleaks.yml/badge.svg)](https://github.com/dgcosenza/binfmt-docker/actions/workflows/gitleaks.yml)
[![Static Security](https://github.com/dgcosenza/binfmt-docker/actions/workflows/static-security.yml/badge.svg)](https://github.com/dgcosenza/binfmt-docker/actions/workflows/static-security.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/dgcosenza/binfmt-docker/badge)](https://scorecard.dev/viewer/?uri=github.com/dgcosenza/binfmt-docker)
[![OpenSSF Best Practices](https://www.bestpractices.dev/projects/18340/badge)](https://www.bestpractices.dev/projects/18340)

[![Trivy + Grype CVEs](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fbinfmt%2Fcves.json&logo=trivy&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/security/code-scanning)
[![Supply Chain: Cosign + SLSA L3 + SBOM](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fbinfmt%2Fsupply-chain.json)](https://github.com/dgcosenza/binfmt-docker/attestations)
[![Rootless Runtime](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fbinfmt%2Frootless.json&logo=linux&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/blob/main/Dockerfile)
[![SBOM: SPDX + CycloneDX](https://img.shields.io/badge/SBOM-SPDX%20%2B%20CycloneDX-2ea44f?logo=dependabot&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/releases/latest)
[![Dive Efficiency >= 95%](https://img.shields.io/badge/dive%20efficiency-%E2%89%A595%25-brightgreen?logo=docker&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/blob/main/.dive-ci)
[![Base: scratch](https://img.shields.io/badge/base-scratch%20(static)-007ec6?logo=linux&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/blob/main/Dockerfile)
[![Architectures](https://img.shields.io/badge/arch-amd64%20%7C%20arm64-007ec6?logo=linux&logoColor=white)](https://github.com/dgcosenza/binfmt-docker#supported-architectures)
[![Smoke Test: CI Verified](https://img.shields.io/badge/smoke%20test-CI%20verified-brightgreen?logo=docker&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/blob/main/tests/smoke.sh)
[![Renovate Enabled](https://img.shields.io/badge/renovate-enabled-1A1F6C?logo=renovate&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/blob/main/renovate.json)
[![Dependabot Enabled](https://img.shields.io/badge/dependabot-enabled-025E8C?logo=dependabot&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/blob/main/.github/dependabot.yml)
[![Daily Rebuilds](https://img.shields.io/badge/rebuilds-daily-2088FF?logo=githubactions&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/actions/workflows/daily.yml)

[![Latest Release](https://img.shields.io/github/v/release/dgcosenza/binfmt-docker?label=version&logo=github)](https://github.com/dgcosenza/binfmt-docker/releases/latest)
[![Release Date](https://img.shields.io/github/release-date/dgcosenza/binfmt-docker?label=released&logo=github)](https://github.com/dgcosenza/binfmt-docker/releases/latest)
[![Last Commit](https://img.shields.io/github/last-commit/dgcosenza/binfmt-docker?logo=github)](https://github.com/dgcosenza/binfmt-docker/commits/main)
[![Docker Pulls](https://img.shields.io/docker/pulls/dgcosenza/binfmt?label=docker%20pulls&logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/binfmt)
[![Docker Image Size](https://img.shields.io/docker/image-size/dgcosenza/binfmt/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/dgcosenza/binfmt)
[![Registries: Docker Hub + GHCR + GitLab](https://img.shields.io/badge/registries-Docker%20Hub%20%2B%20GHCR%20%2B%20GitLab-2496ED?logo=docker&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/pkgs/container/binfmt)
[![Packaging License: MIT](https://img.shields.io/badge/packaging-MIT-blue?logo=opensourceinitiative&logoColor=white)](https://github.com/dgcosenza/binfmt-docker/blob/main/LICENSE)
[![Upstream License](https://img.shields.io/badge/upstream-MIT%20%2B%20GPL--2.0-green?logo=opensourceinitiative&logoColor=white)](https://github.com/tonistiigi/binfmt/blob/master/LICENSE)
[![GitHub Issues](https://img.shields.io/github/issues/dgcosenza/binfmt-docker?logo=github)](https://github.com/dgcosenza/binfmt-docker/issues)
[![FNX Labs Catalog](https://img.shields.io/badge/catalog-FNX%20Labs-0b1020?logo=githubpages&logoColor=white)](https://dgcosenza.github.io/)
[![Retention Policy](https://img.shields.io/endpoint?url=https%3A%2F%2Fdgcosenza.github.io%2Fbadges%2Fcatalog%2Fretention.json)](https://dgcosenza.github.io/#retention-policy)

> **What it is for (DevOps, Git & Tooling):** Registers static QEMU user-mode emulators in Linux binfmt_misc so Docker Buildx and CI runners can build and execute cross-architecture containers such as arm64 on amd64 hosts.

A source-built, multi-arch, `scratch`-based container image for **cross-platform `binfmt_misc` installation and static QEMU user-mode emulation** (drop-in replacement for `tonistiigi/binfmt`), maintained by **Daniel G. Cosenza from FNX Labs**.

- **Docker Hub:** [`dgcosenza/binfmt`](https://hub.docker.com/r/dgcosenza/binfmt)
- **GitHub Container Registry (GHCR):** [`ghcr.io/dgcosenza/binfmt`](https://github.com/dgcosenza/binfmt-docker/pkgs/container/binfmt) (identical signed multi-arch digest)
- **GitLab Container Registry:** [`registry.gitlab.com/dgcosenza/containers/binfmt`](https://gitlab.com/dgcosenza/containers/container_registry) (identical signed digest)
- **Source Repository:** [`dgcosenza/binfmt-docker`](https://github.com/dgcosenza/binfmt-docker)
- **Upstream Projects:** [`tonistiigi/binfmt`](https://github.com/tonistiigi/binfmt) (`MIT`) + [`qemu/qemu`](https://github.com/qemu/qemu) (`GPL-2.0-only`)

---

## Overview

`dgcosenza/binfmt` compiles both the [`tonistiigi/binfmt`](https://github.com/tonistiigi/binfmt) installer binary (with the latest patched Go toolchain, `CGO_ENABLED=0`) and all static QEMU linux-user emulators from official [`qemu/qemu`](https://github.com/qemu/qemu) source (including upstream `cpu-max-arm`, `preserve-argv0`, and Alpine `aports` patches) and packages only the verified static binaries into a zero-OS **`FROM scratch`** image for both `linux/amd64` and `linux/arm64`:

- **Drop-in replacement for `tonistiigi/binfmt`:** Preserves `/usr/bin/binfmt` entrypoint, `/usr/bin/qemu-*` paths, `QEMU_PRESERVE_ARGV0=1`, and all CLI flags (`--install`, `--uninstall`, `--version`, `--mount`).
- **Zero-OS `scratch` surface:** Ships only statically linked ELF binaries verified via `xx-verify --static` - zero shells, zero package managers, zero OS CVEs.
- **Hardened supply chain:** Hadolint + Gitleaks + ShellCheck + Zizmor preflight, native multi-arch smoke tests (including live `binfmt_misc` register/uninstall round-trip), Dive layer-efficiency gate (`>= 95%`), Syft SPDX + CycloneDX SBOMs, Trivy + Grype (SBOM) zero-fixable all-severity gates, Cosign keyless OIDC signatures & SBOM attestations, SLSA Build L3 provenance, 3-registry mirror parity, and signed GitHub Releases.

---

## Current Versions

<!-- versions:start -->
| Component | Resolved Version |
| --- | --- |
| QEMU | `v11.1.4` |
| binfmt | `1f34809` |
| Go toolchain | `1.27.5` |
| Base OS | `scratch (static binaries)` |
| Architectures | `linux/amd64, linux/arm64` |
| Uncompressed size (per arch) | `amd64: 31.6 MB, arm64: 80.3 MB` |
| Last verified build (UTC) | `2027-01-01` |
| Published multi-arch digest | `dgcosenza/binfmt@sha256:9cb42a51c219441bf4f1d831b40abe194eb85772996557761ff11dd7cc572484` |
| GHCR mirror | `ghcr.io/dgcosenza/binfmt@sha256:9cb42a51c219441bf4f1d831b40abe194eb85772996557761ff11dd7cc572484` |
| GitLab mirror | `registry.gitlab.com/dgcosenza/containers/binfmt@sha256:9cb42a51c219441bf4f1d831b40abe194eb85772996557761ff11dd7cc572484` |
| Supply chain | Cosign OIDC signed + SPDX & CycloneDX SBOM attestations + SLSA Build L3 provenance |
| Security gate (Trivy + Grype on SBOM) | **0 fixable findings of any severity** (0 upstream-unfixed) |
<!-- versions:end -->

---

## Supported Tags & Tag Policy

Identical multi-arch OCI digests are published to **Docker Hub** (`dgcosenza/binfmt`), **GHCR** (`ghcr.io/dgcosenza/binfmt`), and **GitLab Container Registry** (`registry.gitlab.com/dgcosenza/containers/binfmt`), accompanied by an automated signed [GitHub Release](https://github.com/dgcosenza/binfmt-docker/releases):

| Tag | Policy | Description |
| --- | --- | --- |
| `qemu-v<version>-<YYYYMMDD>` | **Immutable** | Date-stamped daily rebuild pinning the QEMU release and UTC build date. |
| `sha-<short>` | **Immutable** | Packaging repository Git commit tag. |
| `qemu-v<version>` | Moving | Latest verified rebuild of that QEMU release. |
| `latest` | Moving | Latest verified multi-arch build tracking upstream `tonistiigi/binfmt` and QEMU. |

**Retention policy:** Floating/series tags (`latest`, version series) and GitHub Releases are kept indefinitely; current + 2 prior upstream versions are protected; daily `*-YYYYMMDD` snapshots are retained for **30 days** (min 14) and `sha-*` tags for **14 days** (min 7), pruned weekly on Sundays - see the [FNX Labs Retention & Cleanup Policy](https://dgcosenza.github.io/#retention-policy).
---

## Supported Architectures

| Architecture | Status | Verification |
| --- | --- | --- |
| `linux/amd64` | **Published & natively tested** | Built, smoke-tested (static ELF + live `binfmt_misc` install/uninstall), Dive-gated, Syft/Trivy/Grype-scanned, and Cosign-signed on native x86_64 CI runners. |
| `linux/arm64` | **Published & natively tested** | Built, smoke-tested (static ELF + live `binfmt_misc` install/uninstall), Dive-gated, Syft/Trivy/Grype-scanned, and Cosign-signed on native ARM64 CI runners. |

---

## Quick Start

### Install all QEMU emulators on the host kernel

```bash
docker run --privileged --rm dgcosenza/binfmt:latest --install all
```

### Check currently registered architectures

```bash
docker run --privileged --rm dgcosenza/binfmt:latest
```

### Check version (read-only, unprivileged)

```bash
docker run --rm --read-only --cap-drop ALL --security-opt no-new-privileges:true \
  dgcosenza/binfmt:latest --version
```

### Use in GitHub Actions with `docker/setup-qemu-action`

```yaml
- name: Set up QEMU
  uses: docker/setup-qemu-action@v3
  with:
    image: ghcr.io/dgcosenza/binfmt:latest
```

### Uninstall a specific emulator

```bash
docker run --privileged --rm dgcosenza/binfmt:latest --uninstall qemu-arm64
```

---

## Verification & Supply Chain

Every multi-arch manifest index and per-architecture manifest is signed keyless with Cosign (Sigstore OIDC) and attested with SPDX + CycloneDX SBOMs and SLSA Build L3 provenance:

```bash
cosign verify \
  --certificate-identity-regexp="^https://github\.com/dgcosenza/binfmt-docker/\.github/workflows/daily\.yml@refs/heads/main$" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/dgcosenza/binfmt:latest
```

---

## License

- **Container packaging, Dockerfile, tests, and CI workflows:** Licensed under the [MIT License](https://github.com/dgcosenza/binfmt-docker/blob/main/LICENSE) by **Daniel G. Cosenza from FNX Labs**.
- **Upstream `tonistiigi/binfmt`:** Licensed under the [MIT License](https://github.com/tonistiigi/binfmt/blob/master/LICENSE).
- **Upstream QEMU (`qemu-*-static`):** Licensed under the [GNU General Public License v2.0](https://github.com/qemu/qemu/blob/master/LICENSE). See [`THIRD-PARTY-NOTICES.md`](https://github.com/dgcosenza/binfmt-docker/blob/main/THIRD-PARTY-NOTICES.md) for full details.
