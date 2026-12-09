#!/usr/bin/env bash
set -euo pipefail

STORAGE="${STORAGE:-/storage}"
FIXTURES="${FIXTURES:-/opt/preview/fixtures}"
LIBRARY_SYSTEMS="${LIBRARY_SYSTEMS:-/opt/preview/library/es_systems.cfg}"

CONFIG="$STORAGE/.config/emulationstation"

xml_escape() {
  # Replacements are quoted variables: bash 5.2 treats a bare & in a
  # replacement as the matched text.
  local s="$1" amp='&amp;' lt='&lt;' gt='&gt;' apos='&apos;' quot='&quot;'
  s="${s//&/"$amp"}"
  s="${s//</"$lt"}"
  s="${s//>/"$gt"}"
  s="${s//\'/"$apos"}"
  s="${s//\"/"$quot"}"
  printf '%s' "$s"
}

# Make a labelled placeholder image: file, size, point size, label.
make_image() {
  local width="${2%x*}"
  convert -size "$2" xc:'#1A1A1A' \
    \( -background none -fill '#C9A227' -gravity center \
       -font /usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf -pointsize "$3" \
       -size "$((width - 20))x" caption:"$4" \) \
    -gravity center -composite "$1"
}

mkdir -p "$CONFIG" "$STORAGE/.config/system/configs"

if [ ! -f "$CONFIG/es_settings.cfg" ]; then
  cp "$FIXTURES/es_systems.cfg" "$FIXTURES/es_input.cfg" "$FIXTURES/es_settings.cfg" "$CONFIG/"
  # A system list copied from the device replaces the fixture list.
  if [ -f "$LIBRARY_SYSTEMS" ]; then
    cp "$LIBRARY_SYSTEMS" "$CONFIG/es_systems.cfg"
  fi
fi

if [ ! -L "$STORAGE/.emulationstation" ]; then
  ln -s .config/emulationstation "$STORAGE/.emulationstation"
fi

mkdir -p "$STORAGE/roms"
# A mounted library is never filled with placeholders.
if [ "${PREVIEW_LIBRARY:-}" = 1 ]; then
  exit 0
fi
# The marker is written last, so an interrupted run is repaired by the next one.
MARKER="$CONFIG/.placeholders-done"
if [ -f "$MARKER" ]; then
  exit 0
fi

declare -A GAMELIST=()
declare -A STARTED=()
mkdir -p "$CONFIG/collections"

while IFS='|' read -r system file title collection; do
  case "$system" in
    '' | '#'*) continue ;;
  esac
  base="${file%.*}"
  dir="$STORAGE/roms/$system"
  mkdir -p "$dir/media/covers" "$dir/media/images" "$dir/media/marquees"
  : > "$dir/$file"
  make_image "$dir/media/covers/$base.png" 300x400 36 "$title"
  make_image "$dir/media/images/$base.png" 640x480 48 "$title"
  make_image "$dir/media/marquees/$base.png" 600x200 40 "$title"

  GAMELIST[$system]+="  <game>
    <path>./$(xml_escape "$file")</path>
    <name>$(xml_escape "$title")</name>
    <image>./media/images/$(xml_escape "$base").png</image>
    <thumbnail>./media/covers/$(xml_escape "$base").png</thumbnail>
    <marquee>./media/marquees/$(xml_escape "$base").png</marquee>
  </game>
"

  if [ -n "$collection" ]; then
    # The first line of each collection starts the file fresh, so a rerun never appends.
    if [ -z "${STARTED[$collection]:-}" ]; then
      : > "$CONFIG/collections/custom-$collection.cfg"
      STARTED[$collection]=1
    fi
    printf '%s\n' "/storage/roms/$system/$file" >> "$CONFIG/collections/custom-$collection.cfg"
  fi
done < "$FIXTURES/games.txt"

for system in "${!GAMELIST[@]}"; do
  {
    printf '<?xml version="1.0"?>\n<gameList>\n'
    printf '%s' "${GAMELIST[$system]}"
    printf '</gameList>\n'
  } > "$STORAGE/roms/$system/gamelist.xml"
done

: > "$MARKER"
