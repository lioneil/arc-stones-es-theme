#!/usr/bin/env bash
set -euo pipefail

/opt/preview/seed.sh

touch /var/log/es_log.txt
tail -n 0 -F /var/log/es_log.txt &
tail_pid=$!

socket="/tmp/.X11-unix/X${DISPLAY#:}"

while true; do
  /opt/es/emulationstation --windowed --resolution 640 480 --no-splash --debug || true
  if [ ! -e "$socket" ]; then
    break
  fi
  echo "ES exited, restarting with the current theme files"
done

kill "$tail_pid" 2>/dev/null || true
