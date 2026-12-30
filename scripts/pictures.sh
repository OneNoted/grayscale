#!/bin/sh
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
app="${APP:-$root/dist/grayscale-dev}"
faked="$root/dist/faked"
out="${1:-$root/.shots}"
work=$(mktemp -d)
unset DISPLAY WAYLAND_DISPLAY
mkdir -p "$out"
trap 'kill $(cat "$work"/*/daemon 2>/dev/null) 2>/dev/null; rm -rf "$work"' EXIT

shoot() {
  name=$1 screen=$2 theme=$3 size=$4 play=$5 port=$6
  room="$work/$name"
  export HOME="$room/home" XDG_CONFIG_HOME="$room/config"
  mkdir -p "$HOME/Downloads" "$HOME/Documents"
  "$faked" proc "$room/proc" --scene homelab
  "$faked" --socket "$room/t.sock" --scene homelab --folders "$port" >/dev/null 2>&1 &
  echo $! > "$room/daemon"
  while [ ! -S "$room/t.sock" ]; do sleep 0.05; done
  timeout 200 "$app" --socket "$room/t.sock" --netcheck "$faked" --proc "$room/proc" --folders "127.0.0.1:$port" --pages "127.0.0.1:$port" \
    --screen "$screen" --theme "$theme" --size "$size" \
    --headless-render "$out/$name.png" --frames 100000 --play "$play" >/dev/null 2>&1 || true
}

port=$((20000 + $$ % 20000))
while read -r name screen theme size play; do
  port=$((port + 1))
  shoot "$name" "$screen" "$theme" "$size" "$play" "$port" &
done <<LIST
overview overview dark 1400x1230 move:4,4 wait:112000
overview-light overview light 1400x1230 move:4,4 wait:112000
devices devices/attic-nas dark 1400x960 move:4,4 wait:112000
network network dark 1400x1230 move:4,4 wait:112000
exit-nodes exit-nodes dark 1400x960 move:4,4 wait:3000
services services dark 1400x960 move:4,4 wait:3000
files files dark 1400x960 move:4,4 wait:3000
folders files dark 1400x960 wait:1500 press:1100,265 wait:1500 press:375,165 wait:5000 move:4,4 wait:300
settings settings light 1400x960 move:4,4 wait:900
accounts accounts light 1400x960 move:4,4 wait:900
palette palette dark 1400x960 move:4,4 wait:900
small network light 720x480 move:4,4 wait:900
LIST
wait
ls "$out"
