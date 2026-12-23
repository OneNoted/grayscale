#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
app="${APP:-$root/dist/grayscale-dev}"
out="${1:-$root/.shots}"
work=$(mktemp -d)
unset DISPLAY WAYLAND_DISPLAY
export XDG_CONFIG_HOME="$work/config" HOME="$work/home"
mkdir -p "$out" "$HOME/Downloads" "$HOME/Documents"
"$root/dist/faked" proc "$work/proc"
"$root/dist/faked" --socket "$work/tailscale.sock" --scene home --tick 60 >/dev/null 2>&1 &
daemon=$!
trap 'kill "$daemon" 2>/dev/null; rm -rf "$work"' EXIT
while [ ! -S "$work/tailscale.sock" ]; do sleep 0.05; done

while read -r name screen theme size frames play; do
  timeout 40 "$app" --socket "$work/tailscale.sock" --netcheck "$root/dist/faked" --proc "$work/proc" --every 60 \
    --screen "$screen" --theme "$theme" --size "$size" \
    --headless-render "$out/$name.png" --frames "$frames" --play "${play:-}" >/dev/null 2>&1 &
  shots="${shots:-} $!"
  count=$((${count:-0} + 1))
  if [ $((count % 4)) -eq 0 ]; then for shot in $shots; do wait "$shot"; done; shots=; fi
done <<LIST
overview overview dark 1280x800 3000
overview-light overview light 1280x800 3000
devices devices/attic-nas dark 1280x800 600
exit-nodes exit-nodes light 1280x800 100000 wait:900
files files dark 1280x800 100000 move:760,360 wait:300
send files/pebble light 1280x800 100000 wait:400
services services dark 1280x800 600
exposure exposure dark 1280x800 600
share services light 1280x800 100000 wait:600 press:640,118 type:~/Documents wait:500
network network dark 1280x800 600
accounts accounts light 1280x800 600
settings settings dark 1280x800 600
palette palette dark 1280x800 600
small network light 720x480 600
LIST
for shot in ${shots:-}; do wait "$shot"; done
ls "$out"
