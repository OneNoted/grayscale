#!/bin/bash
set -euo pipefail

tag=v29.0.1.1
commit=6aed50955d934ac36049ba8d002034841633ae02
out=$(mkdir -p "${1:?usage: build.sh OUTPUT_FOLDER}" && cd "$1" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

git clone -q --depth 1 --branch "$tag" https://github.com/gfx-rs/wgpu-native "$work/source"
cd "$work/source"
[ "$(git rev-parse HEAD)" = "$commit" ] || { echo "graphics: $tag has moved" >&2; exit 1; }
git submodule -q update --init --depth 1 ffi/webgpu-headers
git apply "$here/memory.patch"

export WGPU_NATIVE_VERSION=$tag
export CARGO_PROFILE_RELEASE_LTO=fat
export CARGO_PROFILE_RELEASE_CODEGEN_UNITS=1
export CARGO_PROFILE_RELEASE_PANIC=abort
export CARGO_PROFILE_RELEASE_STRIP=symbols
export RUSTFLAGS="--remap-path-prefix=$work=/build --remap-path-prefix=${CARGO_HOME:-$HOME/.cargo}=/cargo"
cargo build --release --locked --no-default-features --features vulkan,wgsl

name="wgpu-slim-$tag-linux-$(uname -m)"
mkdir -p "$work/$name/lib" "$work/$name/include/webgpu"
cp target/release/libwgpu_native.a "$work/$name/lib/"
cp ffi/webgpu-headers/webgpu.h ffi/wgpu.h "$work/$name/include/webgpu/"
cp LICENSE.MIT LICENSE.APACHE "$work/$name/"
tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -C "$work" -cf - "$name" | gzip -n9 > "$out/$name.tar.gz"
(cd "$out" && sha256sum "$name.tar.gz" | tee "$name.tar.gz.sha256")
