# Artwork carousel replaces the lineart style

**Goal:** make "Logos and Artwork" a working, default carousel style, remove "Logos and Lineart", and show every shipped artwork.

**Architecture:** a new `settings/carousel/artwork.xml` include, selected by the `carousel.style` subset in `settings.xml`, sets the `lineart` image of the system view. Path order and tint in `system.xml`, `collection.xml` and the new file decide which image each carousel entry shows.

**Tech stack:** Batocera-family EmulationStation theme XML (format 7), Rocknix's EmulationStation at commit `9b65ae08d35c3b1f68db85e7d22851efefef9cb0`, the `dev/preview` Docker and Xephyr preview, `xmllint`.

## Global constraints

- Exactly two styles: `simple` ("Logos only") and `artwork` ("Logos and Artwork"), `default="artwork"`.
- Ordinary systems show `assets/lineart/<system>.svg` tinted `${themeMainColor}20`; collections, Arcade and the auto collections show their art untinted.
- No em or en dashes. Commit subjects in Conventional Commits form, with no ticket codes, process words or attribution trailers.
- Markdown is never hard-wrapped.

## Code grounding

- Create: `settings/carousel/artwork.xml`: the artwork style, mirroring `settings/carousel/lineart.xml:1-19` (includes `./logo.xml`, lineart visible, carousel `pos 0 0.5`, `systemInfo pos 0 0.85`).
- Delete: `settings/carousel/lineart.xml`: the removed style.
- Modify: `settings.xml:24-28`: the `carousel.style` subset.
- Modify: `system.xml:5-18`: the `lineart` image; drop `./assets/lineart/default.svg` (line 10) and order paths for AC-4 and AC-5.
- Modify: `collection.xml:21-28`: the `system` view `lineart` paths, `artwork.png` before `lineart.png`, color `FFFFFFFF`.
- Possibly create: `arcade/theme.xml`, `auto-favorites/theme.xml`, `auto-lastplayed/theme.xml`, `auto-random/theme.xml`, and modify `auto-allgames/theme.xml`, if per-system files are the chosen way to show `assets/artworks/` untinted.
- Modify: `README.md:83,90`: the menu name ("User Interface Settings", the label Rocknix shows) and the System Carousel Style row.
- Reference: `beatemup/theme.xml:5-14` keeps its `artwork.alt.png` override; `darkstalkers/theme.xml` is out of scope (its broken `<view>` tag is a separate blocker).

## Traceability

| Story | Criteria | VP | Task or test |
|---|---|---|---|
| US-1 | AC-1, AC-7 | VP-1, VP-3 | Task 1, preview screenshots, `git grep`, `xmllint` |
| US-2 | AC-2, AC-3, AC-4, AC-5 | VP-1 | Task 1, preview screenshots |
| US-3 | AC-6, AC-8 | VP-2, VP-3 | Task 1, preview screenshots, README row |

## Phase 1: Artwork carousel

One slice: the theme files and the README row, checked in the preview.

### Task 1: Artwork carousel style

**Kind:** peripheral (theme XML and docs, no logic to unit-test)
**Breaking cases:** a collection with only `lineart.png` (Ikemen Go) must still show an image, targeting a path order that drops the fallback; Arcade must show `assets/artworks/arcade.png` and not the SVG, targeting the current order where the SVG wins.

**Files:**

- Create: `settings/carousel/artwork.xml`
- Delete: `settings/carousel/lineart.xml`
- Modify: `settings.xml`, `system.xml`, `collection.xml`, `README.md`
- Possibly create or modify: per-system `theme.xml` for Arcade and the auto collections

**Interfaces:**

- Consumes: the `lineart` image element (`<image name="lineart" extra="true">`) in the `system` view; the variable `${themeMainColor}`; `${system.theme}`.
- Produces: subset choice `artwork` loading `./settings/carousel/artwork.xml`.

- [x] **Step 1: Read how ES resolves paths.** In `es-core/src/ThemeData.cpp` at the pinned commit, find how repeated `<path>` elements in one element and redefinitions in later included files combine (first existing wins, last existing wins, or replace), and whether a `<view>` or element can carry a condition that tells Arcade from SNES. Write the finding in the task report.
- [x] **Step 2: Implement.** Build `settings/carousel/artwork.xml`, update `settings.xml`, `system.xml`, `collection.xml`, delete `settings/carousel/lineart.xml`, and add the per-system files only if Step 1 shows no smaller way. Update the README lines 83 and 90.
- [x] **Step 3: Check in the preview.** From the repo root run `dev/preview reset`, then `dev/preview`; take `dev/preview shot` screenshots of Street Fighter, Sonic, Arcade and SNES in the carousel, then of Street Fighter and SNES after choosing Logos only. View each and compare with the Global constraints. `Covered by: User Testing Guide steps 3 to 8`.
- [x] **Step 4: Commit.** `feat: make logos and artwork the default carousel style` (theme files only). README.md holds other uncommitted edits, so its two changed lines stay in the working tree unstaged.

### Testing

- [x] **Unit** · N/A: theme XML has no unit-test harness; `xmllint --noout` on every changed XML file stands in.
- [x] **Feature** · N/A: no automated renderer check; the Manual below drives the real EmulationStation.
- [x] **Verification** · Spec VP-1, VP-2, VP-3: tick only after each Verified when holds. Verified 2026-12-09: fresh state opens on Logos and Artwork with two choices; Arcade colour, Street Fighter and Sonic colour, SNES and ROM Hacks faint tint; Logos only hides art and switching back restores it; `git grep` for removed files empty, `xmllint` clean. Mortal Kombat and Ikemen Go checked by path resolution (no samples).

##### Manual *(covers VP-1, VP-2, VP-3)*

1. From `/storage/development/lioneil/arc-stones-es-theme-retropie`, run `dev/preview reset`, then `dev/preview`.
2. Expect the carousel with the first entry's art. Press Right to reach Arcade, Sonic, Street Fighter and SNES; at each run `dev/preview shot <name>` in a second terminal.
3. Expect Street Fighter and Sonic in colour, Arcade with its colour image, SNES with a faint line drawing in the accent colour. Ikemen Go is not in the sample library: confirm its result by reading which path resolves for `ikemengo/` (only `lineart.png` exists there).
4. Press Space, open User Interface Settings > Theme Configuration, expect System Carousel Style set to Logos and Artwork with two choices; choose Logos only, back out, take `dev/preview shot logos-only`, expect no artwork.
5. Set Logos and Artwork again and expect Street Fighter's colour art back.
6. Run `git grep -n "carousel/lineart.xml\|lineart/default.svg" -- . ":!docs"` and expect no output; run `xmllint --noout` on each changed XML file and expect no output.
7. Cleanup: Ctrl+C the preview, run `dev/preview reset`, delete `dev/shots`.

## User Testing Guide

*Rehearsed 2026-12-09: driven once, 2 steps corrected (steps 3 and 4 reworded with a wait and landmarks; step 5 names the row). The corrections are wording only; the behaviour each step expects matched.*
*Needs you: nothing beyond the preview prerequisites (an X11 desktop, Docker usable as your user, Xephyr).*

### Setup

1. The preview image `arc-stones-preview:9b65ae0` is already built.

### Walkthrough *(covers VP-1, VP-2)*

1. From `/storage/development/lioneil/arc-stones-es-theme-retropie`, start clean:

```bash
dev/preview reset
```

2. Start the preview:

```bash
dev/preview
```

3. Wait about 15 seconds for EmulationStation to draw, then click the window's title bar so it has the keyboard. Expect the carousel with artwork behind the logo.
4. Press Right one entry at a time. Expect Arcade with its colour Pac-Man image. Keep pressing Right: Sonic the Hedgehog and Street Fighter show colour artwork, and Super Nintendo, a few entries after them, shows a very faint line drawing of its controller.
5. Press Space, then open User Interface Settings > Theme Configuration. Expect System Carousel Style (the sixth row) set to Logos and Artwork, with Logos only as the only other choice.
6. Choose Logos only and press Backspace until you reach the carousel. Expect logos with no artwork.
7. Switch back to Logos and Artwork and expect the artwork to return.
8. Press Ctrl+C in the terminal to stop the preview.

### Cleanup

1. From `/storage/development/lioneil/arc-stones-es-theme-retropie`, clear the preview state:

```bash
dev/preview reset
```
