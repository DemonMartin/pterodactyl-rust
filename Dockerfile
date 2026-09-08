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

USER container
