#!/bin/sh
set -eu

blood_rev=d41fc1980a2e01a83e39ac9279c12173cf622c86
blood_packages="abi fuzzy ui verify xml"
wgpu_tag=v29.0.1.1
case "$(uname -m)" in
  x86_64) wgpu_arch=x86_64 wgpu_sum=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a ;;
  aarch64) wgpu_arch=aarch64 wgpu_sum=015fcdf1dbae82e614a783cc38017e5399ae0927a889fe9b69c9b664bc61b47a ;;
  *) echo "setup: no wgpu-native build for $(uname -m)" >&2; exit 1 ;;
esac

root=$(cd "$(dirname "$0")/.." && pwd)
stamp="$blood_rev $blood_packages $wgpu_tag $wgpu_arch without tests"
if [ "$(cat "$root/pkg/.stamp" 2>/dev/null || true)" = "$stamp" ]; then
  exit 0
fi

cache="${XDG_CACHE_HOME:-$HOME/.cache}/grayscale"
source="$cache/blood-$blood_rev"
wgpu="$cache/wgpu-$wgpu_tag-$wgpu_arch"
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
  curl -fsSL "https://github.com/gfx-rs/wgpu-native/releases/download/$wgpu_tag/wgpu-linux-$wgpu_arch-release.zip" -o "$wgpu/release.zip"
  echo "$wgpu_sum  $wgpu/release.zip" | sha256sum --check --quiet
  unzip -qo "$wgpu/release.zip" -d "$wgpu"
  touch "$wgpu/.complete"
fi

rm -rf "$root/pkg" "$root/app/vendor"
mkdir -p "$root/pkg" "$root/app/vendor/lib"
tar -C "$source/pkg" --exclude='*_tests.blood' -cf - $blood_packages | tar -C "$root/pkg" -xf -
find "$root/pkg" -name package.blood -exec sed -i '/Batch { name: "tests"/d' {} +
cp "$source/LICENSE" "$root/pkg/LICENSE"
cp -R "$wgpu/include/webgpu" "$root/pkg/ui/linux/third_party/"
cp "$wgpu/lib/libwgpu_native.so" "$root/app/vendor/lib"
echo "$stamp" > "$root/pkg/.stamp"
