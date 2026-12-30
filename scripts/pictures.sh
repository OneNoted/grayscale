#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
app="${APP:-$root/dist/grayscale-dev}"
faked="$root/dist/faked"
out="$root/.shots"

shoot() (
  screen=$1 size=$2 theme=$3 scene=$4 play=$5 file=$6
  daemon=
  room=$(mktemp -d)
  trap '
    if [[ -n ${daemon:-} ]]; then
      kill "$daemon" 2>/dev/null || true
      wait "$daemon" 2>/dev/null || true
    fi
    rm -rf "$room"
  ' EXIT
  unset DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS TERMINAL
  export USER="" HOME="$room/home" XDG_CONFIG_HOME="$room/config" XDG_DATA_HOME="$room/data"
  mkdir -p "$HOME/Downloads" "$HOME/Documents" "$room/bin" "$out"
  for program in xdg-terminal-exec gio xdg-open busctl systemctl; do
    ln -s /usr/bin/true "$room/bin/$program"
  done
  export PATH="$room/bin:$PATH"
  "$faked" proc "$room/proc" --scene "$scene"
  coproc { exec "$faked" --socket "$room/t.sock" --scene "$scene" --folders auto; }
  daemon=$COPROC_PID
  if ! read -r -t 10 port <&"${COPROC[0]}"; then
    echo "$screen: faked did not start" >&2
    exit 1
  fi
  if ! timeout 200 "$app" --socket "$room/t.sock" --netcheck "$faked" --proc "$room/proc" \
    --folders "127.0.0.1:$port" --pages "127.0.0.1:$port" \
    --screen "$screen" --theme "$theme" --size "$size" \
    --headless-render "$room/out.png" --frames 100000 --play "$play" >"$room/log" 2>&1 || [[ ! -s $room/out.png ]]; then
    echo "$screen: could not draw $size" >&2
    cat "$room/log" >&2
    exit 1
  fi
  mv "$room/out.png" "$out/$file.png"
  echo "$out/$file.png"
)

if [[ ${1:-} == --one ]]; then
  screen=${2:-overview} size=${3:-1100x720} theme=${4:-dark} scene=${5:-homelab}
  play="${*:6}"
  shoot "$screen" "$size" "$theme" "$scene" "${play:-move:4,4}" "${screen//\//-}"
  exit
fi

out=${1:-$out}
running=0 failed=0
while read -r name screen theme size play; do
  shoot "$screen" "$size" "$theme" homelab "$play" "$name" &
  running=$((running + 1))
  if ((running == 8)); then
    wait -n || failed=1
    running=$((running - 1))
  fi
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
while ((running)); do
  wait -n || failed=1
  running=$((running - 1))
done
exit "$failed"
