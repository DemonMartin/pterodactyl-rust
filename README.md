# Pterodactyl Rust

A public, general-purpose Rust image for Pterodactyl with the native toolchain commonly required by crates that compile C, C++, BoringSSL, OpenSSL, Protobuf, or bindgen dependencies.

```text
ghcr.io/demonmartin/pterodactyl-rust:latest
```

It extends `ghcr.io/ptero-eggs/yolks:rust_latest`, preserving its Pterodactyl entrypoint, `container` user, and `/home/container` working directory.

Included additions:

- The latest stable Rust toolchain (with rustfmt and clippy), installed at image build time so it does not lag behind the upstream base image
- GCC, G++, Make, Autoconf, Automake, and Libtool
- CMake and Ninja
- Git and Git LFS, with the LFS filters registered system-wide so `git clone` and `git pull` fetch LFS objects automatically
- Clang, libclang, and LLD
- OpenSSL and zlib development headers
- NASM, Perl, Python, musl tools, pkg-config, and Protobuf compiler

Use it as the Docker image in a Rust egg. Existing startup commands such as this remain compatible:

```bash
if [[ -d .git ]] && [[ ${AUTO_UPDATE} == "1" ]]; then git pull; fi; cargo run --release --locked
```

The image supports `linux/amd64`. GitHub Actions rebuilds it weekly and whenever the Dockerfile changes.
