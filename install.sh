#!/bin/sh
set -eu

repo=https://github.com/OneNoted/grayscale

say() { printf '%s\n' "$*"; }
stop() { printf 'Grayscale was not installed: %s\n' "$*" >&2; exit 1; }

suggest_packages() {
  if command -v pacman >/dev/null; then
    say "  sudo pacman -S --needed vulkan-icd-loader fontconfig freetype2 harfbuzz libxcb libxkbcommon wayland"
  elif command -v apt-get >/dev/null; then
    say "  sudo apt-get install libvulkan1 libfontconfig1 libfreetype6 libharfbuzz0b libxcb1 libxcb-randr0 libxkbcommon0 libwayland-client0"
  elif command -v dnf >/dev/null; then
    say "  sudo dnf install vulkan-loader fontconfig freetype harfbuzz libxcb libxkbcommon libwayland-client"
  else
    say "  Vulkan loader, Fontconfig, FreeType, HarfBuzz, XCB, xkbcommon and Wayland client"
  fi
}

main() {
  [ "$(uname -s)" = Linux ] || stop "it only runs on Linux."
  [ "$(uname -m)" = x86_64 ] || stop "the download is for x86-64 only. You can build it yourself: $repo#build-it-yourself"
  for tool in curl tar sha256sum ldd; do
    command -v "$tool" >/dev/null || stop "this needs $tool."
  done

  tag=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "$repo/releases/latest") || stop "GitHub did not answer. Check your connection and try again."
  tag=${tag##*/}
  case "$tag" in v[0-9]*) ;; *) stop "there is no release to download yet." ;; esac
  name="grayscale-${tag#v}-linux-x86_64"

  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  cd "$work"
  say "Downloading Grayscale ${tag#v}"
  for file in "$name.tar.gz" "$name.tar.gz.sha256"; do
    curl -fsSL -o "$file" "$repo/releases/download/$tag/$file" || stop "the download failed. Try again."
  done
  sha256sum --check --status "$name.tar.gz.sha256" || stop "the download is damaged. Try again."
  tar -xzf "$name.tar.gz"

  links=$(ldd "$name/dist/grayscale" 2>&1 || true)
  case "$links" in
    *GLIBC_*"' not found"*) stop "this system is too old. It needs glibc 2.38 or newer, such as Ubuntu 24.04, Fedora 39 or Arch." ;;
  esac
  "$name/scripts/install.sh"

  case "$links" in *"=> not found"*) missing=yes ;; *) missing= ;; esac
  ldconfig=$(command -v ldconfig || echo /sbin/ldconfig)
  "$ldconfig" -p 2>/dev/null | grep -q 'libvulkan\.so\.1' || missing=yes
  if [ -n "$missing" ]; then
    say ""
    say "Some libraries it needs are missing. Install them with:"
    suggest_packages
  fi
  command -v tailscale >/dev/null || { say ""; say "You also need Tailscale: https://tailscale.com/download/linux"; }
  say ""
  say "Open Grayscale from your app launcher. Run this command again to update it."
}

main "$@"
