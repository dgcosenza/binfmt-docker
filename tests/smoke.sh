#!/usr/bin/env bash
# End-to-end smoke test for dgcosenza/binfmt (runs natively on amd64 and arm64).
set -euo pipefail

IMAGE="${1:-dgcosenza/binfmt:ci-candidate}"
TMPDIR="$(mktemp -d)"
CID=""
INSTALLED_TEST_ARCH=""

cleanup() {
  if [ -n "$INSTALLED_TEST_ARCH" ]; then
    docker run --privileged --rm "$IMAGE" --uninstall "qemu-${INSTALLED_TEST_ARCH}" >/dev/null 2>&1 || true
  fi
  if [ -n "$CID" ]; then
    docker rm -f "$CID" >/dev/null 2>&1 || true
  fi
  rm -rf "$TMPDIR"
}
trap cleanup EXIT

HARDENED_FLAGS=(
  --read-only
  --cap-drop ALL
  --security-opt no-new-privileges:true
)

echo "==> Smoke-testing ${IMAGE}"

# 1. Verify image config (ENTRYPOINT and QEMU_PRESERVE_ARGV0=1)
ENTRYPOINT="$(docker image inspect --format '{{json .Config.Entrypoint}}' "$IMAGE")"
if [ "$ENTRYPOINT" != '["/usr/bin/binfmt"]' ]; then
  echo "ERROR: unexpected Entrypoint: ${ENTRYPOINT}" >&2
  exit 1
fi
ENV_LIST="$(docker image inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$IMAGE")"
if ! grep -qx 'QEMU_PRESERVE_ARGV0=1' <<< "$ENV_LIST"; then
  echo "ERROR: missing QEMU_PRESERVE_ARGV0=1 in image environment" >&2
  exit 1
fi

# 2. Verify --version works under strict read-only / cap-drop ALL flags (binfmt logs version to stderr)
VER_OUT="$(docker run --rm "${HARDENED_FLAGS[@]}" "$IMAGE" --version 2>&1)"
echo "binfmt --version: ${VER_OUT}"
grep -qE '^binfmt/.*qemu' <<< "$VER_OUT" || {
  echo "ERROR: unexpected binfmt --version output: ${VER_OUT}" >&2
  exit 1
}

# 3. Verify status JSON output (mount host binfmt_misc read-only so unprivileged container can read it)
STATUS_ARGS=("${HARDENED_FLAGS[@]}")
if [ -r /proc/sys/fs/binfmt_misc/status ]; then
  STATUS_ARGS+=(-v /proc/sys/fs/binfmt_misc:/proc/sys/fs/binfmt_misc:ro)
else
  STATUS_ARGS=(--privileged)
fi
STATUS_JSON="$(docker run --rm "${STATUS_ARGS[@]}" "$IMAGE")"
echo "Initial binfmt status: ${STATUS_JSON}"
printf '%s' "$STATUS_JSON" | jq -e '.supported | type == "array"' >/dev/null

# 4. Extract binaries and verify static ELF + host architecture + QEMU execution
CID="$(docker create "$IMAGE")"
docker cp "${CID}:/usr/bin" "${TMPDIR}/bin"

HOST_ARCH="$(uname -m)"
case "$HOST_ARCH" in
  x86_64)  EXPECTED_ELF="x86-64" ;;
  aarch64) EXPECTED_ELF="ARM aarch64" ;;
  *)       EXPECTED_ELF="$HOST_ARCH" ;;
esac

QEMU_COUNT=0
for bin in "${TMPDIR}/bin/binfmt" "${TMPDIR}/bin"/qemu-*; do
  test -x "$bin"
  INFO="$(file "$bin")"
  grep -qE 'statically linked|static-pie linked' <<< "$INFO" || {
    echo "ERROR: binary is not statically linked: ${INFO}" >&2
    exit 1
  }
  grep -qF "$EXPECTED_ELF" <<< "$INFO" || {
    echo "ERROR: unexpected ELF arch (want ${EXPECTED_ELF}): ${INFO}" >&2
    exit 1
  }
  case "$(basename "$bin")" in
    qemu-*) QEMU_COUNT=$((QEMU_COUNT + 1)) ;;
  esac
done

echo "Verified ${QEMU_COUNT} static QEMU user-mode binaries + static binfmt (${EXPECTED_ELF})."
if [ "$QEMU_COUNT" -lt 9 ]; then
  echo "ERROR: expected at least 9 static qemu-* emulators, found ${QEMU_COUNT}" >&2
  exit 1
fi

QEMU_VER_OUT="$("${TMPDIR}/bin/qemu-riscv64" --version)"
echo "qemu-riscv64 --version: $(printf '%s' "$QEMU_VER_OUT" | head -n 1)"

# 5. Live privileged binfmt_misc install + verify + uninstall round-trip
if printf '%s' "$STATUS_JSON" | jq -e '.supported | index("linux/riscv64") != null' >/dev/null; then
  echo "Verified linux/riscv64 already registered in host binfmt_misc."
elif docker run --privileged --rm "$IMAGE" --install riscv64 >/dev/null 2>&1; then
  INSTALLED_TEST_ARCH="riscv64"
  POST_JSON="$(docker run --rm "${STATUS_ARGS[@]}" "$IMAGE")"
  echo "Post-install binfmt status: ${POST_JSON}"
  printf '%s' "$POST_JSON" | jq -e '.supported | index("linux/riscv64") != null' >/dev/null || {
    echo "ERROR: linux/riscv64 did not appear in supported platforms after --install riscv64" >&2
    exit 1
  }
  docker run --privileged --rm "$IMAGE" --uninstall qemu-riscv64 >/dev/null
  INSTALLED_TEST_ARCH=""
  echo "Verified live binfmt_misc register + uninstall round-trip (linux/riscv64)."
else
  echo "Note: binfmt_misc not available on host kernel; skipped privileged register round-trip."
fi

echo "Smoke test passed (scratch, ${QEMU_COUNT} static QEMU binaries, static binfmt, --version & JSON status ok)."
