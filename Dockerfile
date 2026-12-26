# syntax=docker/dockerfile:1.7

ARG XX_BASE=tonistiigi/xx:1.10.0@sha256:40fe21f44bb8cddf1eb1226db190d0a984118f62ee02a91b77d99448d28264a6
ARG ALPINE_BASE=alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
ARG GO_BASE=golang:1.27.5-trixie@sha256:0927a69e8e51ee2a7c8a9eebd81faf0dc9b363f3192a7e84f8c9b41635565f3c
ARG BINFMT_COMMIT=e41434fefad6aee7b01fbe5efc1c4b6f6c735fff
ARG QEMU_VERSION=v11.1.4
ARG QEMU_PATCHES=cpu-max-arm
ARG GO_VERSION=1.27.5

# ---- Stage 1: cross-compilation helper (tonistiigi/xx) ----
# hadolint ignore=DL3029
FROM --platform=$BUILDPLATFORM ${XX_BASE} AS xx

# ---- Stage 2: fetch upstream binfmt & QEMU sources and apply upstream patches ----
# hadolint ignore=DL3029
FROM --platform=$BUILDPLATFORM ${ALPINE_BASE} AS src

ARG BINFMT_COMMIT
ARG QEMU_VERSION
ARG QEMU_PATCHES

SHELL ["/bin/ash", "-eo", "pipefail", "-c"]

RUN apk add --no-cache git meson patch

WORKDIR /src

# Fetch exact tonistiigi/binfmt commit and QEMU tag
RUN mkdir -p /src/binfmt \
    && git -C /src/binfmt init \
    && git -C /src/binfmt fetch --depth 1 https://github.com/tonistiigi/binfmt.git "${BINFMT_COMMIT}" \
    && git -C /src/binfmt checkout FETCH_HEAD \
    && git clone --depth 1 --branch "${QEMU_VERSION}" https://github.com/qemu/qemu.git /src/qemu

WORKDIR /src/qemu

# Apply upstream tonistiigi/binfmt patches (cpu-max-arm, alpine-patches, meson, preserve-argv0)
RUN ver="$(cat /src/qemu/VERSION)" \
    && commit="" \
    && rmlist="" \
    && while IFS= read -r l; do \
         pver="$(printf '%s' "$l" | cut -d, -f1)"; \
         if [ "${ver%.*}" = "${pver%.*}" ]; then \
           commit="$(printf '%s' "$l" | cut -d, -f2)"; \
           rmlist="$(printf '%s' "$l" | cut -d, -f3)"; \
           break; \
         fi; \
       done < /src/binfmt/patches/aports.config \
    && if [ -n "$commit" ]; then \
         mkdir -p /src/aports \
         && git -C /src/aports init \
         && git -C /src/aports fetch --depth 1 https://github.com/alpinelinux/aports.git "$commit" \
         && git -C /src/aports checkout FETCH_HEAD \
         && mkdir -p /src/binfmt/patches/alpine-patches \
         && if [ -n "$rmlist" ]; then \
              printf '%s\n' "$rmlist" | tr ';' '\n' | while IFS= read -r f; do \
                [ -n "$f" ] && rm -f /src/aports/community/qemu/*"${f}"*.patch; \
              done; \
            fi \
         && cp -a /src/aports/community/qemu/*.patch /src/binfmt/patches/alpine-patches/ \
         && rm -rf /src/aports; \
       fi \
    && printf '%s\n' "${QEMU_PATCHES},alpine-patches,meson,preserve-argv0" | tr ',' '\n' | while IFS= read -r p; do \
         [ -d "/src/binfmt/patches/${p}" ] || continue; \
         for f in "/src/binfmt/patches/${p}"/*.patch; do \
           [ -f "$f" ] || continue; \
           echo "Applying patch ${f}"; \
           patch -p1 < "$f"; \
         done; \
       done

RUN git submodule update --init --single-branch \
    && meson subprojects download keycodemapdb berkeley-testfloat-3 berkeley-softfloat-3 dtc slirp

# ---- Stage 3: compile static QEMU linux-user emulators ----
# hadolint ignore=DL3029
FROM --platform=$BUILDPLATFORM ${ALPINE_BASE} AS qemu-builder

ARG TARGETPLATFORM
ARG QEMU_VERSION
ARG QEMU_TARGETS=""

SHELL ["/bin/ash", "-eo", "pipefail", "-c"]

RUN apk add --no-cache \
      bash clang gcc git glib-dev lld llvm make meson musl-dev ninja \
      pcre2-dev perl pkgconfig python3

# hadolint ignore=DL3067
COPY --from=xx / /

RUN xx-apk add --no-cache \
      gcc glib-dev glib-static linux-headers musl-dev pcre2-dev pcre2-static zlib-static

WORKDIR /qemu
COPY --from=src /src/qemu /qemu
COPY --from=src /src/binfmt/scripts /qemu/install-scripts

ENV AR=llvm-ar \
    STRIP=llvm-strip \
    PATH=/qemu/install-scripts:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

RUN TARGETPLATFORM="${TARGETPLATFORM}" QEMU_VERSION="${QEMU_VERSION}" QEMU_TARGETS="${QEMU_TARGETS}" \
      configure_qemu.sh \
    && make -j "$(getconf _NPROCESSORS_ONLN)" \
    && make install \
    && mkdir -p /out/usr/bin \
    && for f in /usr/bin/qemu-*; do \
         xx-verify --static "$f"; \
         cp -a "$f" /out/usr/bin/; \
       done

# ---- Stage 4: compile static binfmt installer binary from official source ----
# hadolint ignore=DL3029
FROM --platform=$BUILDPLATFORM ${GO_BASE} AS binfmt-builder

ARG TARGETARCH
ARG BINFMT_COMMIT
ARG QEMU_VERSION

SHELL ["/bin/bash", "-eo", "pipefail", "-c"]

WORKDIR /src/binfmt
COPY --from=src /src/binfmt /src/binfmt

ENV CGO_ENABLED=0 \
    GOOS=linux \
    GOTOOLCHAIN=local \
    GOFIPS140=off

# hadolint ignore=DL3062
RUN SHORT_REV="$(printf '%s' "${BINFMT_COMMIT}" | cut -c1-7)" \
    && rm -rf vendor \
    && go get \
      github.com/moby/buildkit@v0.35.2 \
      go.opentelemetry.io/otel@v1.48.0 \
      go.opentelemetry.io/otel/trace@v1.48.0 \
      golang.org/x/sys@v0.51.0 \
    && go mod tidy \
    && mkdir -p /out \
    && GOARCH="${TARGETARCH:-amd64}" go build -trimpath \
      -ldflags="-s -w -X 'main.revision=${SHORT_REV}' -X 'main.qemuVersion=${QEMU_VERSION}'" \
      -o /out/binfmt \
      ./cmd/binfmt

# ---- Final Stage: scratch image with static binfmt + static QEMU emulators ----
FROM scratch AS runtime

ARG BINFMT_COMMIT=e41434fefad6aee7b01fbe5efc1c4b6f6c735fff
ARG QEMU_VERSION=v11.1.4
ARG GO_VERSION=1.27.5
ARG BUILD_DATE=unknown
ARG IMAGE_REVISION=""
ARG IMAGE_SOURCE="https://github.com/dgcosenza/binfmt-docker"

COPY --from=qemu-builder --chown=0:0 --chmod=0755 /out/usr/bin/ /usr/bin/
COPY --from=binfmt-builder --chown=0:0 --chmod=0755 /out/binfmt /usr/bin/binfmt

ENV QEMU_PRESERVE_ARGV0=1

VOLUME /tmp

ENTRYPOINT ["/usr/bin/binfmt"]

LABEL org.opencontainers.image.title="FNX Labs Binfmt (QEMU User-Mode)" \
      org.opencontainers.image.description="Source-built multi-arch binfmt_misc installer and static QEMU user-mode emulators on scratch" \
      org.opencontainers.image.version="${QEMU_VERSION}" \
      org.opencontainers.image.created="${BUILD_DATE}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.source="${IMAGE_SOURCE}" \
      org.opencontainers.image.url="https://hub.docker.com/r/dgcosenza/binfmt" \
      org.opencontainers.image.documentation="${IMAGE_SOURCE}#readme" \
      org.opencontainers.image.licenses="MIT AND GPL-2.0-only" \
      org.opencontainers.image.authors="Daniel G. Cosenza from FNX Labs" \
      org.opencontainers.image.vendor="Daniel G. Cosenza from FNX Labs" \
      com.fnxlabs.binfmt.commit="${BINFMT_COMMIT}" \
      com.fnxlabs.qemu.version="${QEMU_VERSION}" \
      com.fnxlabs.go.version="${GO_VERSION}"
