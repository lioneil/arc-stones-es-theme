#!/usr/bin/env bash
set -euo pipefail

/opt/preview/seed.sh

touch /var/log/es_log.txt
tail -n 0 -F /var/log/es_log.txt &
tail_pid=$!

while true; do
  theme_dir=/storage/.config/emulationstation/themes/arc-stones
  bad=0
  while IFS= read -r -d '' f; do
    if ! out=$(xmllint --noout "$f" 2>&1); then
      bad=$((bad + 1))
      sed 's/^/theme XML: /' <<<"$out"
    fi
  done < <(find "$theme_dir" \( -name .git -o -name dev -o -name docs -o -name .github -o -name .diskette \) -prune -o -name '*.xml' -print0)
  if [ "$bad" -gt 0 ]; then
    echo "theme XML: $bad file(s) failed to parse"
  fi

  /opt/es/emulationstation --windowed --resolution 640 480 --no-splash --debug || true
  if ! import -display "$DISPLAY" -window root -resize 1x1 null: 2>/dev/null; then
    break
  fi
  echo "ES exited, restarting with the current theme files"
  sleep 1
done

kill "$tail_pid" 2>/dev/null || true
