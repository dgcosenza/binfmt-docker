# Repository Guidelines

Maintained by **Daniel G. Cosenza from FNX Labs**.

## Scope & Architecture
- Hardened `scratch`-based OCI container image (`dgcosenza/binfmt`) shipping statically linked `binfmt` and QEMU linux-user emulators, published with identical signed digests (`linux/amd64`, `linux/arm64`) to Docker Hub, GHCR, and GitLab Container Registry.
- Drop-in compatible with `tonistiigi/binfmt` (`--install`, `--uninstall`, `--version`, `QEMU_PRESERVE_ARGV0=1`, `/usr/bin/qemu-*`).

## Non-Negotiable Security & Supply-Chain Rules
- **Zero fixable CVEs:** Both Trivy and Grype (on SPDX SBOM) must report `0` fixable findings of any severity before release. Never weaken or bypass security gates.
- **Image efficiency:** Dive efficiency must remain `>= 95%`.
- **Cryptographic provenance:** Verify pushed GHCR rootfs layers match the scanned local image; stage by commit tag, Cosign OIDC sign, attach SPDX/CycloneDX SBOMs + SLSA Build L3 provenance, and run `cosign verify` before promoting `:latest` or version tags.
- **Pinned tooling:** Pin all GitHub Actions to full 40-char commit SHAs and verify downloaded release binaries/archives with SHA-256 checksums.

## Local Validation
Run before opening a PR or pushing changes:
```bash
.github/scripts/public-check.sh
hadolint --config .hadolint.yaml Dockerfile
shellcheck -S warning $(git ls-files '*.sh')
zizmor --offline .github/workflows
```

## Public Content & Attribution
- Preserve maintainer attribution (`Daniel G. Cosenza from FNX Labs`), dual MIT packaging / upstream SPDX license badges, and the `<!-- versions:start -->` / `<!-- versions:end -->` README markers.
- Never commit secrets, personal emails, private hostnames, or deployment-specific details; `.github/scripts/public-check.sh` is mandatory and blocking.
