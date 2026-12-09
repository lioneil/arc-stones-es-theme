---
title: Polish captions, sounds, assets and credits
type: feature
priority: High
reporter: john-dionisio1
created: 2026-12-09T21:58:22+08:00
updated: 2026-12-09T23:16:36+08:00
resolved: 2026-12-09T23:16:36+08:00
---

Clear the should-fix items from the public-readiness review before the first release (DEV-0001): the year and genre caption, the unplayed sounds, unused and oversized files, and credits for bundled media.

### Need / Pain / Gain

When a game has no year or genre, ES writes "Unknown", which is wider than the space the theme leaves for a year: in the Grid view it runs into the genre ("UnknownUnknown"), and in the Detailed and Video views it is cut to fit 0.055 of the screen. Six of the seven bundled sounds are never played. The release zip carries files no theme XML loads, and images up to 3065 px wide for a 640x480 screen. Media taken from other themes has no credit.

### Business Value

A first release that reads cleanly for games with partial metadata, sounds complete, downloads smaller and credits the work it builds on.

### User Story

As an ARC-S owner running Rocknix, I want the game captions, sounds and credits to be finished, so that the theme feels complete and I know where its parts came from.

### Acceptance Criteria

1. [x] **Given** the Grid, Detailed or Video view, **when** the selected game has both a year and a genre, **then** one line reads `<year> | <genre>`; with only one of them, it reads that value alone with no separator; with neither, the line is empty. "Unknown" never appears in it.
2. [x] **Given** a game list, **when** the user backs out of a folder, opens the game options menu or launches a game, **then** ES plays `back.wav`, `select.wav` or `launch.wav`; scrolling still plays `scroll.wav`. ES has no theme sound for leaving a game list for the system view.
3. [x] Files no theme XML loads are deleted: every `*.alt.png`; `assets/systems/auto-allgames.original.svg` and `auto-lastplayed.original.svg`; the `marquee.svg` in beatemup, darkstalkers, marvelvscapcom, streetfighter and tmnt (each hidden behind its `marquee.png`); `lineart.svg` in darkstalkers, homebrews and openbor; `bootlegs/bootlegs.svg`; `video.crt.xml` and `assets/video/crt-bezel.svg`; `grid.list.xml`; `settings/metadata/shown.poster.square.xml`; `settings/carousel/text.xml`; `assets/fonts/ChangaOne-Italic.ttf`; `assets/icons/SaveState.png`; `assets/icons/wifi-vertical.svg`; `assets/menu/frame.glowing.png`; `assets/white.png`; `assets/backgrounds/white.png` and the `themeWhiteBackground` variable, which only the deleted `video.crt.xml` used; and `favorite.wav`, `quicksysselect.wav` and `systembrowse.wav`, which ES has no event for.
4. [x] No theme PNG is larger than 960x720; larger ones are scaled down to fit, keeping their aspect ratio, with metadata stripped, and none ends up larger in bytes than before unless no encoding gets it smaller.
5. [x] The README credits Batocera's Carbon theme (fabricecaruso) for the menu icons, the gamepad, gun and wheel icons and `scroll.wav`, art-book for `static.mp4` and the bold Cabin file, Carbon for the regular Cabin file, and lists the battery icons, `wifi.svg`, `planemode.svg`, `Games.png`, `brightness.png` and the remaining sounds as origin unknown.
6. [x] The XML check and `python3 dev/check-paths.py` pass.

### Out of Scope

- ROM Hacks artwork: the owner will supply it.
- Redrawing the icons of unknown origin.
- The remaining collection script items from the review (unknown `-n` name, the `-l` file, the unused `COLLECTIONS` variable, the relative overlay path).

### Additional Information

- Parent: DEV-0001.
- ES (Rocknix emulationstation-next 9b65ae0) plays theme sounds only for the game list events `back`, `launch` and `menuOpen` (`es-app/src/views/gamelist/ISimpleGameListView.cpp`), and the system carousel's `scrollSound`.
- The caption uses text bindings: `{game:releaseyear}` gives `%Y` or an empty string (`es-app/src/FileData.cpp:2045`), `{game:genre}` gives the genre, and text holding more than one binding is evaluated with `Utils::MathExpr`, which has `empty()` and the `? :` operator.
- Media origins were found by matching git blob hashes against fabricecaruso/es-theme-carbon, anthonycaccese/es-theme-art-book and RetroPie/es-theme-carbon-2021.
- In the video view the caption carries a no-op activate storyboard, because that view refreshes bindings only on extras with one; a matching deactivate storyboard hides the outgoing caption at once. ES rebuilds the video view's media container on each cursor move as a result: watch scroll smoothness on the device.
- The release zip (`git archive`) goes from 37.1 MB on main to 23.3 MB.

### User Testing Guide

*Rehearsed 2026-12-09: driven once (Walkthrough 1 to 5 and 13 in the preview; 6 to 12 checked against the ES source), 6 steps corrected; the corrected preview steps state what the rehearsal observed.*
*Needs you: Setup 2 and Walkthrough 6 to 12 (the ARC-S).*

#### Setup

1. The branch `feature/DEV-0007-release-polish` is checked out in the repo.
2. Copy the theme to the ARC-S. In the repo folder, run this (`--delete` removes the files this change deleted from the device copy):

```bash
rsync -av --delete --exclude .git --exclude dev --exclude docs --exclude .diskette ./ rocknix:/storage/.config/emulationstation/themes/arc-stones/
```

#### Walkthrough *(covers AC 1 to 6)*

In the preview (repo folder):

1. Run the checks. Expect no output from the first. The second prints `unresolved variable, skipped` lines, then `0 missing, 41 skipped`, and exits 0.

```bash
python3 -c "import glob,xml.dom.minidom as m;[m.parse(f) for f in glob.glob('**/*.xml',recursive=True) if not f.startswith(('dev/','docs/'))]"
```

```bash
python3 dev/check-paths.py
```

2. Start the preview in a second terminal (it runs in the foreground until you close its window), then open the NES game list. Grid is the default view; to change it later, press Start and go to User Interface Settings, Theme Configuration, Gamelist View Style.

```bash
dev/preview
```

3. Select Contra. Expect `1988 | Shooter / Run and Gun` on one line under the title, with no "Unknown" anywhere.
4. Switch the view style to Detailed, then Video. Expect the same one-line caption under the box art or video; in Video, press down a few times and expect the caption to change with each game and never show two captions on top of each other.
5. Close the preview window.

On the ARC-S:

6. Open a game list in Detailed view, select a game, press X (Game Options) and choose Edit this game's metadata. Clear the release date and save. Expect the caption to show the genre alone, with no `|`.
7. Edit the same game again: restore the date and clear the genre. Expect the year alone.
8. Clear both. Expect an empty line. Then restore the game's metadata (or rescrape it).
9. Press X to open Game Options. Expect the select sound. Close it, press Select to open the list Options menu, and expect the same sound.
10. Launch a game. Expect the launch sound before it starts. Quit back to the list.
11. In a system with folders (or a collection grouped in folders), open a folder and press back. Expect the back sound. Backing out of a game list to the system carousel plays no theme sound: ES has no event for it.
12. Scroll the Video view list quickly for a few seconds. Expect it to feel as smooth as the Detailed view.
13. Open the README on GitHub (or locally). Expect the Credits section to list Batocera Carbon, art-book and the "origin unknown" items, and the fonts line to name Cabin only.

#### Cleanup

1. Nothing to undo in the repo. On the device, keep the copy or rsync main back after review.
