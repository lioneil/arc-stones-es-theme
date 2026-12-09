#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SEED="$HERE/../seed.sh"
export FIXTURES="${FIXTURES:-/opt/preview/fixtures}"

fail() {
  echo "FAIL: $1"
  exit 1
}

STORAGE="$(mktemp -d)"
export STORAGE
bash "$SEED"

# 1. Collections: 26 files, every line names an existing file.
cfgdir="$STORAGE/.config/emulationstation/collections"
count=$( (find "$cfgdir" -maxdepth 1 -name 'custom-*.cfg' 2>/dev/null || true) | wc -l)
[ "$count" -eq 26 ] || fail "expected 26 collection files, found $count"
for f in "$cfgdir"/custom-*.cfg; do
  while IFS= read -r line; do
    [ -n "$line" ] || fail "empty line in $f"
    mapped="$STORAGE/roms/${line#/storage/roms/}"
    [ "$mapped" != "$STORAGE/roms/$line" ] || fail "path outside /storage/roms in $f: $line"
    [ -f "$mapped" ] || fail "collection entry missing on disk: $line"
  done < "$f"
done

# 2. Gamelists are valid XML and titles are escaped.
for g in "$STORAGE"/roms/*/gamelist.xml; do
  xmllint --noout "$g" || fail "invalid XML in $g"
done
name=$(xmllint --xpath 'string(//game[path="./Sonic and Knuckles.md"]/name)' "$STORAGE/roms/megadrive/gamelist.xml")
[ "$name" = "Sonic & Knuckles" ] || fail "Sonic title was '$name'"
name=$(xmllint --xpath 'string(//game[path="./jojo.zip"]/name)' "$STORAGE/roms/arcade/gamelist.xml")
[ "$name" = "JoJo's Bizarre Adventure" ] || fail "JoJo title was '$name'"

# 3. Image sizes for Super Metroid.
size() { identify -format '%w %h' "$1"; }
m="$STORAGE/roms/snes/media"
[ "$(size "$m/covers/Super Metroid.png")" = "300 400" ] || fail "cover size"
[ "$(size "$m/images/Super Metroid.png")" = "640 480" ] || fail "image size"
[ "$(size "$m/marquees/Super Metroid.png")" = "600 200" ] || fail "marquee size"

# 4. Symlink and theme setting.
[ -L "$STORAGE/.emulationstation" ] || fail ".emulationstation is not a symlink"
[ "$(readlink "$STORAGE/.emulationstation")" = ".config/emulationstation" ] || fail ".emulationstation target"
grep -q 'arc-stones' "$STORAGE/.config/emulationstation/es_settings.cfg" || fail "es_settings.cfg lacks arc-stones"
[ -d "$STORAGE/.config/system/configs" ] || fail "configs folder missing"

# 5. Idempotence.
stamp="$(mktemp)"
sleep 1
touch "$stamp"
sleep 1
bash "$SEED"
changed=$(find "$STORAGE" -newer "$stamp" -type f)
[ -z "$changed" ] || fail "second run changed files: $changed"

# 6. Library mode.
LIB="$(mktemp -d)"
mkdir -p "$LIB/roms/snes"
: > "$LIB/roms/snes/Real Game.sfc"
STORAGE="$LIB" bash "$SEED"
for c in es_systems.cfg es_input.cfg es_settings.cfg; do
  [ -f "$LIB/.config/emulationstation/$c" ] || fail "library mode lacks $c"
done
[ ! -e "$LIB/roms/snes/media" ] || fail "library mode created media/"
[ ! -e "$LIB/roms/snes/gamelist.xml" ] || fail "library mode created gamelist.xml"
[ ! -e "$LIB/.config/emulationstation/collections" ] || fail "library mode created collections/"

echo PASS
