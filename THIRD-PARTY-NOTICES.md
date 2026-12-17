# Third-Party Notices

This container image packages open-source software maintained by third parties alongside container packaging by **Daniel G. Cosenza from FNX Labs**.

## `tonistiigi/binfmt`
- **Project:** [`tonistiigi/binfmt`](https://github.com/tonistiigi/binfmt)
- **Copyright:** Tõnis Tiigi and contributors
- **License:** MIT License ([`LICENSE`](https://github.com/tonistiigi/binfmt/blob/master/LICENSE))

## QEMU (`qemu-*-static` user-mode emulators)
- **Project:** [`qemu/qemu`](https://github.com/qemu/qemu)
- **Copyright:** QEMU contributors
- **License:** GNU General Public License v2.0 ([`LICENSE`](https://github.com/qemu/qemu/blob/master/LICENSE))

## Build & Library Dependencies
- **Static C libraries linked into QEMU binaries (`musl`, `glib`, `pcre2`, `zlib`):** Built from Alpine Linux 3.23 packages under their respective open-source licenses.
- **Go standard library and module dependencies:** Distributed under their respective open-source licenses recorded in upstream `go.mod` / `go.sum`.
