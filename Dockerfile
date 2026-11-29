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

# The upstream yolks image is rebuilt rarely, so its Rust can lag far behind stable.
# Install the current stable toolchain here so every image build ships the latest Rust.
# CARGO_HOME is overridden for this step because the base sets it to /home/container/.cargo,
# which is replaced by the server volume at runtime. The rustup proxies live in /usr/local/cargo.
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
