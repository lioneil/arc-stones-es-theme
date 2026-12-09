# Artwork carousel replaces the lineart style

The System Carousel Style theme option offers two styles, "Logos only" and "Logos and Artwork", and Logos and Artwork is the default. Under Logos and Artwork every carousel entry shows the best art the theme ships for it: a collection's colour `artwork.png`, else its greyscale `lineart.png`; Arcade and the auto collections show their colour image from `assets/artworks/`; every other system keeps its SVG line drawing, faint and tinted in the accent colour as the lineart style drew it. The "Logos and Lineart" style is removed.

## Decisions

- **Two styles, artwork as default.** Keeping "Logos and Lineart" next to artwork was rejected: the user asked for two styles, and the lineart look survives as the fallback for entries without colour art.
- **Ordinary systems keep the faint tinted line drawing.** Chosen by the user over showing nothing or a full-strength drawing.
- **Fallback over new art.** The collections without colour art (Ikemen Go, MUGEN, Power Instinct) fall back to their greyscale `lineart.png`; drawing new colour art is out of scope.
- **New collections without line art.** Breakers, Fighter's History, Mortal Kombat and The Last Blade ship only `artwork.png`, which Logos and Artwork shows; they need no line art.
- **Remove the dead `default.svg` path** in `system.xml`, since the file does not exist and every lookup tries it first.

## User Stories

**US-1. As an ARC-S owner installing Arc Stones**, _I want the carousel to show colour artwork without changing any setting_, **so that** _the theme looks finished out of the box_. Where: this ticket.

**US-2. As an ARC-S owner browsing the carousel**, _I want every entry that has art to show it_, **so that** _no shipped artwork is hidden and no entry goes blank_. Where: this ticket.

**US-3. As an ARC-S owner who prefers a plain carousel**, _I want to switch to Logos only and back in Theme Configuration_, **so that** _I can pick the look I like_. Where: this ticket.

## Acceptance Criteria

- AC-1: The `carousel.style` subset in `settings.xml` shall list exactly two choices, `simple` ("Logos only") and `artwork` ("Logos and Artwork"), with `default="artwork"`. (US-1, US-3)
- AC-2: When the style is `artwork` and a collection folder holds `artwork.png`, the carousel shall show that image untinted. (US-2)
- AC-3: When the style is `artwork` and a collection folder holds `lineart.png` and no `artwork.png`, the carousel shall show `lineart.png` untinted. (US-2)
- AC-4: When the style is `artwork`, Arcade and the auto collections (all games, favorites, last played, random) shall show their colour image from `assets/artworks/`, untinted. (US-2)
- AC-5: When the style is `artwork` and a system has only `assets/lineart/<system>.svg`, the carousel shall show that drawing tinted `${themeMainColor}20`. (US-2)
- AC-6: When the style is `simple`, the carousel shall show logos and no artwork, as it does today. (US-3)
- AC-7: No theme file shall reference `settings/carousel/lineart.xml` or `assets/lineart/default.svg`, and every theme XML file shall parse. (US-1)
- AC-8: The README's Theme Configuration table shall list "Logos and Artwork (default), Logos only" for System Carousel Style, in menu order. (US-3)
- AC-9: On a fresh install, Theme Configuration shall show Gamelist View Style Grid, Default Grid Size Automatic, System Theme Dark, Background Solid, Accent Color Old Gold, System Carousel Style Logos and Artwork, Game Metadata Off and Grid Image Source Thumbnail, and the README table shall name those defaults. Added 2026-12-09 at the owner's request. (US-1)

## Design

### `settings/carousel/artwork.xml` (new)

Mirrors `settings/carousel/lineart.xml`: includes `./logo.xml`, makes the `lineart` image visible, and uses the same carousel and `systemInfo` positions. The path order and tint must give the per-entry results in AC-2 to AC-5. How Rocknix's EmulationStation resolves repeated `<path>` elements and overrides across included files decides where each path goes; read `es-core/src/ThemeData.cpp` in `ROCKNIX/emulationstation-next` at commit `9b65ae08d35c3b1f68db85e7d22851efefef9cb0` (the preview image built it, so the source is also at `/src` inside `arc-stones-preview:9b65ae0` if the build kept it) before choosing. Ordinary systems and Arcade both use the root `system.xml`, so a single tint cannot serve both; acceptable mechanisms are a per-system theme folder for Arcade and the auto collections that clears the tint (the way `collection.xml` sets `FFFFFFFF` for collections), or a theme condition ES supports. Pick the smaller one and record it in Amendments.

### `settings.xml`, `system.xml`, `collection.xml`

`settings.xml`: the two-choice subset with the default. `system.xml`: drop the `default.svg` path. `collection.xml`: in the `system` view, `artwork.png` before `lineart.png`, untinted. `beatemup/theme.xml` keeps its `artwork.alt.png` override. `settings/carousel/lineart.xml` is deleted.

### README

The Theme Configuration row reads "Logos only, Logos and Artwork (default)".

## Verification Plan

### VP-1: Default carousel shows colour artwork (covers AC-1, AC-2, AC-3, AC-4, AC-5)

- **Preconditions:** the preview from `dev/preview` runs with a fresh state (`dev/preview reset`), so no style has been chosen.
- **Expectations:** the carousel opens in Logos and Artwork; each entry shows the art the rules give it.
- **Verified when:** screenshots show Street Fighter and Mortal Kombat with their colour artwork, Ikemen Go with its greyscale line art (only if the preview's sample library includes it; otherwise check by reading the resolved paths), Arcade with its colour image from `assets/artworks/arcade.png`, and SNES with the faint tinted line drawing; Theme Configuration shows System Carousel Style as Logos and Artwork with only two choices.

### VP-2: Logos only switches off artwork (covers AC-6)

- **Preconditions:** the preview runs.
- **Expectations:** choosing Logos only hides all artwork; choosing Logos and Artwork brings it back.
- **Verified when:** a screenshot after choosing Logos only shows logos and no artwork on Street Fighter and SNES; after switching back, Street Fighter's colour artwork shows again.

### VP-3: No dead references and the docs match (covers AC-7, AC-8)

- **Preconditions:** the change is committed.
- **Expectations:** no theme file points at removed files, every XML file parses, and the README states the two styles.
- **Verified when:** `git grep -n "carousel/lineart.xml\|lineart/default.svg"` prints nothing outside `docs/`; `xmllint --noout` passes on every changed XML file; the README row reads "Logos only, Logos and Artwork (default)".

## Amendments

- **Mechanism: per-system theme files.** In Rocknix's EmulationStation, repeated `<path>` elements in one image resolve at parse time and the last one whose file exists wins; a later file or include overrides an earlier value the same way. Per-system files were chosen to match how `collection.xml` already clears the tint for collections; an `if` condition on `system.theme` (ES copies it into the evaluator variables, ThemeData.cpp:761 and 795-803) was not tried. So the tint from `artwork.xml` applies to every system, and `arcade/theme.xml`, `auto-favorites/theme.xml`, `auto-lastplayed/theme.xml`, `auto-random/theme.xml` and `auto-allgames/theme.xml` clear it with `<color>FFFFFFFF</color>` in the `system` view, as `collection.xml` does for collections. Arcade and the auto collections already resolve `assets/artworks/<name>.png` because it is the last path in `system.xml`.
- **Path order in `collection.xml` is unchanged.** The design said `artwork.png` before `lineart.png`, which assumed first-wins. With last-wins the existing order (`lineart.png`, then `artwork.png`) already gives artwork over lineart and lineart alone when no artwork exists.
- **Gamelist View Style is an ES setting, and the theme already makes Grid the effective default.** The menu entry reads the `GamelistViewStyle` setting, whose default is `automatic` (Settings.cpp:238), so a fresh install shows "Automatic" and the theme cannot make the menu read "Grid". With `automatic`, ViewController.cpp:715-720 picks the theme's `defaultView`, and the root `theme.xml` already declares `defaultView="grid"`, so game lists open in the Grid view. Default Grid Size is the setting `DefaultGridSize`, default empty (Settings.cpp:336), shown as Automatic (GuiMenu.cpp:4136). Neither needed a change; the README names both defaults. `dev/fixtures/es_settings.cfg` sets neither. `metadata.shown` now lists `hide` first so Game Metadata is Off by default; every other subset (including `system.background` in `settings/theme/dark.xml` and `light.xml`) already listed its target first.
- **Default is the first include.** ES ignores the `default` attribute on `<subset>` and takes the first `<include>` as the default, so `artwork` is listed before `simple` in `settings.xml`; `default="artwork"` stays for readers. The menu lists Logos and Artwork first.
