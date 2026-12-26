#!/bin/sh
set -eu

blood_version=$(blood --version)
blood_tag=v$(printf '%s\n' "$blood_version" | awk 'NR == 1 {print $2}')
blood_packages="abi color fuzzy gpu image motion syntax toml ui verify xml"
wgpu_tag=v29.0.1.1
wgpu_release=graphics-v29.0.1.1
case "$(uname -m)" in
  x86_64) wgpu_arch=x86_64 wgpu_sum=88b0c5237247cde62a596d1c6c1d1913f779f94238ebac6b93b85a36efdebfca ;;
  aarch64) wgpu_arch=aarch64 wgpu_sum=8673194ddc730d21060f38e13978c898c5e8c920cb01e221a68cf70d1abb8818 ;;
  *) echo "setup: no wgpu-native build for $(uname -m)" >&2; exit 1 ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
stamp="$blood_tag $blood_packages $wgpu_release $wgpu_arch without tests"
if [ "$(cat "$root/pkg/.stamp" 2>/dev/null || true)" = "$stamp" ]; then
  exit 0
fi

cache="${XDG_CACHE_HOME:-$HOME/.cache}/grayscale"
source="$cache/blood-$blood_tag"
wgpu="$cache/$wgpu_release-$wgpu_arch"
mkdir -p "$cache"

if [ ! -f "$source/.complete" ]; then
  rm -rf "$source"
  git init -q "$source"
  git -C "$source" remote add origin https://github.com/anomalyco/blood
  if ! git -C "$source" fetch -q --depth 1 --filter=blob:none origin tag "$blood_tag"; then
    echo "setup: could not fetch anomalyco/blood tag $blood_tag for the installed compiler" >&2
    exit 1
  fi
fi

if [ "$(cat "$source/.complete" 2>/dev/null || true)" != "$blood_packages" ]; then
  printf 'pkg/%s\n' $blood_packages | git -C "$source" sparse-checkout set --cone --stdin
  git -C "$source" checkout -q --detach "$blood_tag"
  echo "$blood_packages" > "$source/.complete"
fi

if [ ! -f "$wgpu/.complete" ]; then
  rm -rf "$wgpu"
  mkdir -p "$wgpu"
  curl -fsSL "https://github.com/OneNoted/grayscale/releases/download/$wgpu_release/wgpu-slim-$wgpu_tag-linux-$wgpu_arch.tar.gz" -o "$wgpu/release.tar.gz"
  echo "$wgpu_sum  $wgpu/release.tar.gz" | sha256sum --check --quiet
  tar -xzf "$wgpu/release.tar.gz" -C "$wgpu" --strip-components=1
  touch "$wgpu/.complete"
fi

rm -rf "$root/pkg" "$root/app/vendor"
mkdir -p "$root/pkg" "$root/app/vendor/lib"
tar -C "$source/pkg" --exclude='*_tests.blood' --exclude='*_tests' --exclude=tests --exclude=fixtures --exclude=image/cabi -cf - $blood_packages | tar -C "$root/pkg" -xf -
find "$root/pkg" -name package.blood -exec sed -i '/Batch { name: "tests"/d' {} +
cp "$source/LICENSE" "$root/pkg/LICENSE"
cp -R "$wgpu/include/webgpu" "$root/pkg/ui/linux/third_party/"
cp "$wgpu/lib/libwgpu_native.a" "$root/app/vendor/lib"
echo "$stamp" > "$root/pkg/.stamp"
