#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
prefix="${PREFIX:-$HOME/.local}"
app="$prefix/lib/grayscale"

install -Dm755 "$root/dist/grayscale" "$app/grayscale"
install -Dm755 "$root/dist/lib/libwgpu_native.so" "$app/lib/libwgpu_native.so"
install -Dm644 -t "$app/fonts" "$root"/dist/fonts/*
mkdir -p "$prefix/bin"
ln -sfn "$app/grayscale" "$prefix/bin/grayscale"
install -Dm644 "$root/assets/icon.svg" "$prefix/share/icons/hicolor/scalable/apps/grayscale.svg"
mkdir -p "$prefix/share/applications"
sed "s#^Exec=.*#Exec=$app/grayscale#" "$root/assets/grayscale.desktop" > "$prefix/share/applications/grayscale.desktop"
echo "Installed Grayscale in $prefix"
