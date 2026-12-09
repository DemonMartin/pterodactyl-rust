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
- [sccache](https://github.com/mozilla/sccache), enabled by default as the `rustc` wrapper (see below)

Use it as the Docker image in a Rust egg. Existing startup commands such as this remain compatible:

```bash
if [[ -d .git ]] && [[ ${AUTO_UPDATE} == "1" ]]; then git pull; fi; cargo run --release --locked
```

## Compilation cache (sccache)

Every `cargo` build goes through sccache, which caches compiled crates and reuses them whenever the same crate is compiled again with the same flags. This makes rebuilds much faster after `cargo clean`, after a reinstall that wipes `target/`, and across several projects on the same server that share dependencies.

The defaults, all of which can be overridden by egg variables of the same name:

| Variable | Default | Purpose |
| --- | --- | --- |
| `RUSTC_WRAPPER` | `/usr/local/bin/sccache` | Set it to an empty value to disable sccache |
| `SCCACHE_DIR` | `/home/container/.cache/sccache` | Lives on the server volume, so the cache survives restarts |
| `SCCACHE_CACHE_SIZE` | `5G` | Oldest entries are evicted beyond this size. Lower it on servers with a small disk quota |
| `SCCACHE_IGNORE_SERVER_IO_ERROR` | `1` | Falls back to plain `rustc` instead of failing the build if sccache has a problem |

Notes:

- Run `sccache --show-stats` in the server console to see hit rates.
- Crates built with incremental compilation (workspace members in debug builds) are not cached by sccache. Release builds and all dependencies are.
- To share one cache between several servers, point sccache at shared storage, for example `SCCACHE_REDIS_ENDPOINT` or the `SCCACHE_BUCKET` S3 settings described in the sccache docs.

The image supports `linux/amd64`. GitHub Actions rebuilds it weekly and whenever the Dockerfile changes.
