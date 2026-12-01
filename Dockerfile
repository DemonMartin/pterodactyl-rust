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

USER container
