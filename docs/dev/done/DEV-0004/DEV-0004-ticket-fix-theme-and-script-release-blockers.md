---
title: Fix theme and script release blockers
type: bug
priority: High
reporter: john-dionisio1
created: 2026-12-09T15:30:34+08:00
updated: 2026-12-09T17:27:55+08:00
resolved: 2026-12-09T17:27:55+08:00
---

### Description

The public-readiness review found defects that block the first release: one theme file that does not parse, a reference to a missing image, the blank ROM Hacks carousel logo, and two helper scripts in `.bin/` that fail on Rocknix.

1. `darkstalkers/theme.xml:11` has `<view>` where `</view>` belongs, so ES drops the file.
2. `auto-allgames/theme.xml:45` points the hidden logo at `./nonexistent.png`.
3. ROM Hacks and MUGEN show `assets/systems/<name>.svg` in place of their own `marquee.png`, because ES uses the last existing `<path>` and `collection.xml` lists the system SVG last; the ROM Hacks SVG draws nothing in the carousel.
4. `beatemup/theme.xml:12` lists `./${system.theme}/artwork.alt.png`, which resolves one folder too deep and never loads. The owner keeps the current look (the full artwork scaled down), so the dead path goes.
5. `.bin/install-pause-overlay.sh:7,27` hardcodes the ArkOS RetroArch config `/home/ark/.config/retroarch/retroarch.cfg`; Rocknix keeps it at `/storage/.config/retroarch/retroarch.cfg`.
6. `.bin/install-pause-overlay.sh:58` builds the overlay path from `$SELECTED_SYSTEM`, so choosing `all` writes a path that does not exist.
7. `.bin/generate-custom-collections.sh:32` `VALID_EXTENSIONS` lacks common ROM extensions (`.nes`, `.gb`, `.gba`, `.md` and others), so matching games are skipped.

### Steps to reproduce

1. From the repo root run `python3 dev/check-paths.py`: it reports `skip darkstalkers/theme.xml: mismatched tag` and `missing: auto-allgames/theme.xml: ./nonexistent.png`.
2. In the preview (`dev/preview`), move to ROM Hacks in the carousel: no logo shows.
3. Run `.bin/install-pause-overlay.sh` on a Rocknix device: it edits a file that does not exist there.
4. Run `.bin/generate-custom-collections.sh` over a library with `.nes` or `.gba` games: they are not added.

### Current result

The path check exits 1; ROM Hacks has no carousel logo; the overlay script targets the wrong config and, for `all`, a missing overlay; the collection script skips many ROMs.

### Expected result

The XML check and `python3 dev/check-paths.py` pass; ROM Hacks and MUGEN show their marquees; the overlay script edits Rocknix's RetroArch config and works for one system and for `all`; the collection script picks up every common ROM extension. The README's Pause Overlays and Custom Collections sections match the scripts.

### Additional information

- Feature: DEV-0001 (first release).
- Environment: Rocknix 20260405 nightly, build 3f19a95, on the Anbernic RG ARC-S; the preview image `arc-stones-preview:9b65ae0`.
- Severity: every user of those collections and scripts; no workaround short of editing the files.
- Logs / screenshots: `dev/shots/romhacks-b.png` from the preview (gitignored, local).
