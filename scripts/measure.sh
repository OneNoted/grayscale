#!/bin/bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
app=$(realpath "${APP:-$root/dist/grayscale}")
faked=$(realpath "${FAKED:-$root/dist/faked}")
seconds=${SECONDS_TO_WATCH:-10}
settle=${SECONDS_TO_SETTLE:-5}
size=${SIZE:-1100x720}
hertz=${HERTZ:-60}
scene=${SCENE:-home}
[ $# -gt 0 ] || set -- overview settings
command -v sway >/dev/null || { echo "measure: needs sway, which gives the app an invisible screen" >&2; exit 1; }

weigh() {
  local screen=${1%% *} play=${1#"${1%% *}"} port=$((20000 + RANDOM % 20000)) room compositor pretend window display="" arguments
  arguments=(--screen "$screen" --play "$play")
  room=$(mktemp -d)
  chmod 700 "$room"
  mkdir -p "$room/home/.config/grayscale"
  if [ "$screen" = closed ] || [ "$screen" = hidden ]; then
    echo '{"stay":true,"presence":true}' > "$room/home/.config/grayscale/notifications.json"
    arguments=()
    [ "$screen" = closed ] || arguments=(--hidden)
  fi
  printf 'output HEADLESS-1 mode --custom %s@%sHz\nxwayland disable\ndefault_border none\n' "$size" "$hertz" > "$room/sway.conf"
  mkdir "$room/bin"
  printf '#!/bin/sh\nexit 0\n' > "$room/bin/busctl"
  chmod +x "$room/bin/busctl"
  export XDG_RUNTIME_DIR=$room HOME=$room/home XDG_CONFIG_HOME=$room/home/.config PATH=$room/bin:$PATH
  unset DBUS_SESSION_BUS_ADDRESS DISPLAY WAYLAND_DISPLAY SWAYSOCK HYPRLAND_INSTANCE_SIGNATURE

  WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 sway --unsupported-gpu -c "$room/sway.conf" > "$room/sway.log" 2>&1 &
  compositor=$!
  "$faked" proc "$room/proc" --scene "$scene"
  "$faked" --socket "$room/pretend.sock" --scene "$scene" --folders "$port" > "$room/faked.log" 2>&1 &
  pretend=$!
  for _ in $(seq 50); do
    display=$(find "$room" -maxdepth 1 -name 'wayland-*' ! -name '*.lock' -printf '%f')
    if [ -n "$display" ] && [ -S "$room/pretend.sock" ]; then break; fi
    sleep 0.1
  done
  WAYLAND_DISPLAY=$display "$app" --socket "$room/pretend.sock" --netcheck "$faked" --proc "$room/proc" --folders "127.0.0.1:$port" --pages "127.0.0.1:$port" "${arguments[@]}" > "$room/app.log" 2>&1 &
  window=$!
  sleep "$settle"
  if [ "$screen" = closed ]; then
    swaymsg -s "$(find "$room" -maxdepth 1 -name 'sway-ipc*' -print -quit)" kill > /dev/null
    sleep "$settle"
  fi

  if kill -0 "$window" 2>/dev/null; then
    snapshot "$window" > "$room/before"
    sleep "$seconds"
    snapshot "$window" > "$room/after"
    {
      join "$room/before" "$room/after" | awk -v s="$seconds" '{ cpu += $4 - $2; wakes += $5 - $3 } END { print cpu / s / 10000000, wakes / s }'
      awk '/^Pss:/ { p = $2 } /^Rss:/ { r = $2 } /^Anonymous:/ { a = $2 } END { print p / 1024, a / 1024, r / 1024 }' "/proc/$window/smaps_rollup"
      awk '/^VmHWM:/ { print $2 / 1024 }' "/proc/$window/status"
    } | paste -sd' ' | awk -v screen="$screen${play:+ after $(wc -w <<< "$play") steps}" '{ printf "%-29s %5.2f %% of one core, %3.0f wakeups a second, %3.0f MB of memory (%.0f MB its own, %.0f MB with shared libraries, %.0f MB at most)\n", screen, $1, $2, $3, $4, $5, $6 }'
    kill "$window"
  else
    echo "$screen: the app did not start" >&2
    cat "$room/app.log" >&2
  fi
  sleep 0.3
  kill "$pretend" "$compositor" 2>/dev/null || true
  wait 2>/dev/null || true
  rm -rf "$room"
}

snapshot() {
  local task
  for task in "/proc/$1/task"/*; do
    echo "${task##*/} $(cut -d' ' -f1 "$task/schedstat") $(awk '/^voluntary/ { print $2 }' "$task/status")"
  done | sort
}

for screen in "$@"; do (weigh "$screen") & done
wait
