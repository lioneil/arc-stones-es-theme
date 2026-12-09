# Fix theme and script release blockers

**Goal:** fix the seven defects in the DEV-0004 ticket so the theme checks pass and the `.bin/` scripts work on Rocknix.

**Architecture:** surgical edits to theme XML and two Bash scripts; no new structure. Rocknix's EmulationStation resolves repeated `<path>` elements by taking the last one whose file exists (confirmed in `es-core/src/ThemeData.cpp` at commit `9b65ae08d35c3b1f68db85e7d22851efefef9cb0`).

**Tech stack:** EmulationStation theme XML (format 7), Bash, `xmllint`, `python3 dev/check-paths.py`, the `dev/preview` Docker and Xephyr preview.

## Global constraints

- Scripts keep working when run from the repo root as the README shows; add `#!/usr/bin/env bash` where missing.
- No em or en dashes. Commit subjects in Conventional Commits form, describing the code, with no ticket codes, process words or attribution trailers.
- Markdown is never hard-wrapped.

## Code grounding

- Modify: `darkstalkers/theme.xml:11`: `<view>` becomes `</view>`.
- Modify: `auto-allgames/theme.xml:44-47`: drop the `./nonexistent.png` path; the logo stays `visible false`.
- Modify: `collection.xml:30-36`: logo paths ordered `./assets/systems/${system.theme}.svg`, then `./${system.theme}/marquee.svg`, then `./${system.theme}/marquee.png`, so a collection's own marquee wins. Only `romhacks/` and `mugen/` have both a marquee and a system SVG; for folders with both `marquee.svg` and `marquee.png`, the PNG stays the winner as today.
- Modify: `beatemup/theme.xml:12`: delete the dead `artwork.alt.png` path; the size override stays, so the look is unchanged.
- Modify: `.bin/install-pause-overlay.sh`: RetroArch config defaults to `/storage/.config/retroarch/retroarch.cfg` on Rocknix, keeping a fallback for other systems (detect the first existing of `/storage/.config/retroarch/retroarch.cfg` and `$HOME/.config/retroarch/retroarch.cfg`, as `generate-custom-collections.sh:39-47` `detect_path` does); the install path follows the same root; the active overlay path uses the overlay being installed (`$overlay`), so `all` works, and with `all` the last installed overlay is the active one unless the script states otherwise; it exits non-zero when the config file is missing; `set_retroarch_config` and other dead code it orphans go.
- Modify: `.bin/generate-custom-collections.sh:32`: `VALID_EXTENSIONS` covers the ROM extensions of the systems Rocknix ships, at least `nes fds sfc smc gb gbc gba nds md gen bin smd sms gg 32x pce sgx ngp ngc ws wsc a26 a78 lnx n64 z64 v64 pbp cso iso chd cue gdi cdi zip 7z rar` (matching stays case-insensitive).
- Modify: `README.md`: the Pause Overlays and Custom Collections sections match the scripts' paths and behaviour.

## Root cause

1. A typo closes the view with `<view>`.
2. A placeholder path left in to blank the logo.
3. `collection.xml` was written assuming the first existing path wins.
4. The alt path is relative to the collection folder and repeats `${system.theme}`.
5. The script was written for ArkOS.
6. Line 58 uses the script argument where it means the loop's overlay.
7. The extension list was written for arcade and disc systems only.

## Fix and verification

- [x] **Step 1: Reproduce.** Run `python3 dev/check-paths.py` (expect exit 1 with the darkstalkers parse skip and the nonexistent.png line). For the overlay script, build a fake Rocknix tree under `/tmp/claude-1000/s/806869499843/scratchpad/rocknix-root` and run the script with `HOME` and the config path pointed there (add an env override such as `RETROARCH_CONFIG_FILE` only if the script needs one to be testable, and keep it documented in the script's usage text); record that today it targets `/home/ark/...` and that `all` writes `input_overlay = ".../all/arc-stones-all-pause-overlay.cfg"`. For the collection script, make a fake library with `snes/Super Mario World.sfc`, `nes/Super Mario Bros.nes` and `gba/Sonic the Hedgehog Genesis.gba` and run it non-interactively (pipe answers or env overrides as the script allows; if it only reads `/dev/tty`, use `script -qc`); record that the `.nes` and `.gba` games are skipped. Write `Reproduced:` lines.
- [x] **Step 2: Fix the theme XML** (items 1 to 4) and commit `fix: repair theme files that fail to load or pick the wrong logo`.
- [x] **Step 3: Fix the overlay script** (items 5 and 6) and commit `fix: install pause overlays into rocknix's retroarch config`.
- [x] **Step 4: Fix the collection script** (item 7) and commit `fix: match common cartridge rom extensions in collections`.
- [x] **Step 5: Update the README** sections and leave them for the controller's docs commit only if they hold no other edits; README.md is committed and clean now, so commit `docs: match the readme to the overlay and collection scripts`.
- [x] **Step 6: Re-test.** `find . -name '*.xml' -not -path './.git/*' -print0` piped to `xmllint` cannot run as one command here, so run `xmllint --noout` on each changed XML file; `python3 dev/check-paths.py` exits 0; rerun both script reproductions and write `Re-tested:` lines; in the preview, ROM Hacks shows its marquee in the carousel (`dev/preview shot romhacks`), and Beat 'em Up and Darkstalkers look as before apart from Darkstalkers now loading its own theme.

### Testing

- [x] **Unit** · N/A: no test harness for theme XML or the scripts; the reproductions in Steps 1 and 6 stand in.
- [x] **Feature** · N/A: the preview screenshots in Step 6 stand in.
- [x] **Verification** · Every Expected result in the ticket holds. Verified 2026-12-09: `python3 dev/check-paths.py` prints `0 missing`; the preview shows the ROM Hacks marquee; overlay and collection scripts re-tested against fake Rocknix trees (Rocknix config edited, `all` writes real overlay paths, `.bak` equals the original, `.nes`/`.gba`/`.md` matched, disc tracks skipped). On-device runs are User Testing Guide steps 4 to 6. OpenBOR now shows its colour marquee too (owner chose to keep it).

## User Testing Guide

*Rehearsed 2026-12-09: steps 1 to 3 driven once, all passed; steps 4 to 6 and Cleanup checked against the scripts, 3 steps corrected.*
*Needs you: steps 4 to 6 and Cleanup run on the ARC-S over SSH.*

### Setup

1. The preview image `arc-stones-preview:9b65ae0` is already built.

### Walkthrough

1. From `/storage/development/lioneil/arc-stones-es-theme-retropie`, run the path check and expect `0 missing`:

```bash
python3 dev/check-paths.py
```

2. Start the preview:

```bash
dev/preview
```

3. Move to ROM Hacks in the carousel and expect its "ROM HACKS" logo. Press Ctrl+C in the terminal to stop.
4. Copy the theme to the ARC-S with the `rsync` command in MAINTENANCE.md (Testing on the device). Then, over SSH on the ARC-S, in `/storage/.config/emulationstation/themes/arc-stones`, run:

```bash
.bin/install-pause-overlay.sh generic
```

Expect it to name `/storage/.config/retroarch/retroarch.cfg` as the file it edits. It saves the original as `retroarch.cfg.bak`, so run it only once before Cleanup.

5. Set the pause and overlay buttons the script prints at the end, start any RetroArch game, press the pause button, and expect the Arc Stones pause overlay over the paused game.
6. In the same folder, make the collection script executable:

```bash
chmod a+x .bin/generate-custom-collections.sh
```

Then regenerate the Super Mario collection, pressing Return at both path prompts to keep the defaults:

```bash
.bin/generate-custom-collections.sh -fn supermario
```

Expect `FOUND MATCH` lines for cartridge games such as a `.nes` Super Mario Bros. In EmulationStation, turn on Super Mario under Game Collection Settings, Custom Game Collections, and expect those games in it.

### Cleanup

1. If you do not want the overlay, on the ARC-S restore RetroArch's config from the backup made in step 4:

```bash
cp /storage/.config/retroarch/retroarch.cfg.bak /storage/.config/retroarch/retroarch.cfg
```
