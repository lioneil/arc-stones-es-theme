#!/usr/bin/env bash
set -euo pipefail

/opt/preview/seed.sh

touch /var/log/es_log.txt
tail -n 0 -F /var/log/es_log.txt &
tail_pid=$!

while true; do
  /opt/es/emulationstation --windowed --resolution 640 480 --no-splash --debug || true
  if ! import -display "$DISPLAY" -window root -resize 1x1 null: 2>/dev/null; then
    break
  fi
  echo "ES exited, restarting with the current theme files"
done

kill "$tail_pid" 2>/dev/null || true
