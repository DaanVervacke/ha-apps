FROM ghcr.io/home-assistant/base-ubuntu:24.04

ARG TARGETARCH
ARG RUNNER_VERSION=2.339.1

RUN apt-get update \
    && apt-get install -y --no-install-recommends git tar \
    && rm -rf /var/lib/apt/lists/*

RUN case "${TARGETARCH}" in \
      arm64) runner_arch=arm64 ;; \
      amd64) runner_arch=x64 ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
    esac \
    && mkdir -p /opt/runner \
    && curl -fsSL "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-${runner_arch}-${RUNNER_VERSION}.tar.gz" \
      | tar -xz --no-same-owner -C /opt/runner \
    && /opt/runner/bin/installdependencies.sh \
    && rm -rf /var/lib/apt/lists/*

ENV RUNNER_ALLOW_RUNASROOT=1

COPY rootfs /

RUN chmod a+x \
    /etc/s6-overlay/s6-rc.d/init-runner/run \
    /etc/s6-overlay/s6-rc.d/runner/run \
    /etc/s6-overlay/s6-rc.d/runner/finish

LABEL \
    org.opencontainers.image.title="Home Assistant App: GitHub Actions runner" \
    org.opencontainers.image.description="Self-hosted GitHub Actions runner that can manage apps and their config folders" \
    org.opencontainers.image.source="https://github.com/DaanVervacke/ha-apps" \
    org.opencontainers.image.licenses="MIT"
