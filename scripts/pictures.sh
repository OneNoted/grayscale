#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
app="${APP:-$root/dist/grayscale-dev}"
out="${1:-$root/.shots}"
work=$(mktemp -d)
unset DISPLAY WAYLAND_DISPLAY
export XDG_CONFIG_HOME="$work/config" HOME="$work/home"
mkdir -p "$out" "$HOME/Downloads" "$HOME/Documents"
"$root/dist/faked" --socket "$work/tailscale.sock" --scene home >/dev/null 2>&1 &
daemon=$!
trap 'kill "$daemon" 2>/dev/null; rm -rf "$work"' EXIT
while [ ! -S "$work/tailscale.sock" ]; do sleep 0.05; done

while read -r name screen theme size; do
  timeout 40 "$app" --socket "$work/tailscale.sock" --netcheck "$root/dist/faked" --every 250 \
    --screen "$screen" --theme "$theme" --size "$size" \
    --headless-render "$out/$name.png" --frames "${FRAMES:-240}" >/dev/null 2>&1 &
  shots="${shots:-} $!"
  count=$((${count:-0} + 1))
  if [ $((count % 4)) -eq 0 ]; then for shot in $shots; do wait "$shot"; done; shots=; fi
done <<LIST
overview overview dark 1280x800
devices devices/attic-nas dark 1280x800
exit-nodes exits light 1280x800
files files dark 1280x800
send files/send light 1280x800
serve serve dark 1280x800
share serve/add light 1280x800
network network dark 1280x800
accounts accounts light 1280x800
settings settings dark 1280x800
palette palette dark 1280x800
small network light 720x480
LIST
for shot in ${shots:-}; do wait "$shot"; done
ls "$out"
