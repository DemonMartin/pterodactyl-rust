ARG SCCACHE_VERSION=0.21.0

# Build sccache in its own stage so its build artifacts never reach the final image.
FROM ghcr.io/ptero-eggs/yolks:rust_latest AS sccache
ARG SCCACHE_VERSION
USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends libssl-dev pkg-config \
    && rm -rf /var/lib/apt/lists/*
RUN CARGO_HOME=/tmp/cargo cargo install sccache --version "${SCCACHE_VERSION}" --locked --root /opt/sccache \
    && /opt/sccache/bin/sccache --version

FROM ghcr.io/ptero-eggs/yolks:rust_latest

LABEL org.opencontainers.image.source="https://github.com/DemonMartin/pterodactyl-rust"
LABEL org.opencontainers.image.description="Pterodactyl Rust image with a complete native build toolchain"
LABEL org.opencontainers.image.licenses="MIT"

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        autoconf \
        automake \
        build-essential \
        clang \
        cmake \
        git \
        git-lfs \
        libclang-dev \
        libssl-dev \
        libtool \
        lld \
        musl-tools \
        nasm \
        ninja-build \
        perl \
        pkg-config \
        protobuf-compiler \
        python3 \
        zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

# System scope, since /home/container is replaced by the server volume at runtime.
RUN git lfs install --system --skip-repo \
    && git lfs version

# The base image's Rust lags behind stable. CARGO_HOME points at the runtime volume, so override it here.
RUN export CARGO_HOME=/usr/local/cargo \
    && old_toolchains="$(rustup toolchain list | awk '{print $1}' | grep -v '^stable-' || true)" \
    && rustup set profile minimal \
    && rustup toolchain install stable --component rustfmt,clippy \
    && rustup default stable \
    && for t in $old_toolchains; do rustup toolchain uninstall "$t"; done \
    && chmod -R a+w "$RUSTUP_HOME" "$CARGO_HOME" \
    && rustc --version \
    && cargo --version

COPY --from=sccache /opt/sccache/bin/sccache /usr/local/bin/sccache

# Cache compiler output with sccache by default. The cache lives on the server volume, so it survives
# restarts and reinstalls that wipe target/. Override any of these in the egg, or set RUSTC_WRAPPER to
# an empty value to turn caching off.
ENV RUSTC_WRAPPER=/usr/local/bin/sccache \
    SCCACHE_DIR=/home/container/.cache/sccache \
    SCCACHE_CACHE_SIZE=5G \
    SCCACHE_IGNORE_SERVER_IO_ERROR=1

USER container
