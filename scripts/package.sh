#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
version=$(sed -n 's/^pub const VERSION: str = "\(.*\)"$/\1/p' "$root"/app/*.blood)
[ -n "$version" ] || { echo "package: no version found in app/" >&2; exit 1; }

name="grayscale-$version-linux-$(uname -m)"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

mkdir -p "$stage/$name/dist" "$stage/$name/assets" "$stage/$name/scripts"
cp -R "$root/dist/grayscale" "$root/dist/lib" "$root/dist/fonts" "$stage/$name/dist/"
cp "$root/assets/icon.svg" "$root/assets/grayscale.desktop" "$stage/$name/assets/"
cp "$root/scripts/install.sh" "$stage/$name/scripts/"
cp -R "$root/LICENSE" "$root/licenses" "$stage/$name/"

cd "$root/dist"
tar -czf "$name.tar.gz" -C "$stage" "$name"
sha256sum "$name.tar.gz" > "$name.tar.gz.sha256"
echo "dist/$name.tar.gz"
