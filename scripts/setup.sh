#!/bin/sh
set -eu

blood_rev=d41fc1980a2e01a83e39ac9279c12173cf622c86
blood_packages="abi fuzzy image syntax toml ui verify xml"
wgpu_tag=v29.0.1.1
wgpu_release=graphics-v29.0.1.1
case "$(uname -m)" in
  x86_64) wgpu_arch=x86_64 wgpu_sum=88b0c5237247cde62a596d1c6c1d1913f779f94238ebac6b93b85a36efdebfca ;;
  aarch64) wgpu_arch=aarch64 wgpu_sum=8673194ddc730d21060f38e13978c898c5e8c920cb01e221a68cf70d1abb8818 ;;
  *) echo "setup: no wgpu-native build for $(uname -m)" >&2; exit 1 ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
stamp="$blood_rev $blood_packages $wgpu_release $wgpu_arch without tests"
if [ "$(cat "$root/pkg/.stamp" 2>/dev/null || true)" = "$stamp" ]; then
  exit 0
fi

cache="${XDG_CACHE_HOME:-$HOME/.cache}/grayscale"
source="$cache/blood-$blood_rev"
wgpu="$cache/$wgpu_release-$wgpu_arch"
mkdir -p "$cache"

if [ ! -f "$source/.complete" ]; then
  rm -rf "$source"
  git init -q "$source"
  git -C "$source" fetch -q --depth 1 --filter=blob:none https://github.com/anomalyco/blood "$blood_rev"
fi

if [ "$(cat "$source/.complete" 2>/dev/null || true)" != "$blood_packages" ]; then
  git -C "$source" sparse-checkout set --cone $(printf 'pkg/%s ' $blood_packages)
  git -C "$source" checkout -q --detach "$blood_rev"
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
tar -C "$source/pkg" --exclude='*_tests.blood' --exclude=image/fixtures --exclude=image/cabi -cf - $blood_packages | tar -C "$root/pkg" -xf -
find "$root/pkg" -name package.blood -exec sed -i '/Batch { name: "tests"/d' {} +
cp "$source/LICENSE" "$root/pkg/LICENSE"
cp -R "$wgpu/include/webgpu" "$root/pkg/ui/linux/third_party/"
cp "$wgpu/lib/libwgpu_native.a" "$root/app/vendor/lib"
echo "$stamp" > "$root/pkg/.stamp"
