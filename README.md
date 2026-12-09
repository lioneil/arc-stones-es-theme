<p align="center">
  <img src="./arcstones.png" alt="Arc Stones">
</p>

<h1 align="center">ARC-STONES</h1>

<p align="center">
  <a href="https://creativecommons.org/licenses/by-nc-sa/4.0/"><img src="https://img.shields.io/badge/license-CC%20BY--NC--SA%204.0-lightgrey" alt="License: CC BY-NC-SA 4.0"></a>
  <img src="https://img.shields.io/badge/tested%20on-Rocknix-orange" alt="Tested on Rocknix">
  <img src="https://img.shields.io/badge/device-Anbernic%20RG%20ARC--S-blueviolet" alt="Device: Anbernic RG ARC-S">
  <img src="https://img.shields.io/badge/screen-4%3A3-informational" alt="Screen: 4:3">
  <img src="https://img.shields.io/badge/EmulationStation-Batocera%20family-success" alt="EmulationStation, Batocera family">
  <a href="https://www.steamgriddb.com/profile/76561198375043098"><img src="https://img.shields.io/badge/SteamGridDB-posters-blue" alt="SteamGridDB posters"></a>
  <a href="https://github.com/lioneil/arc-stones-es-theme/releases"><img src="https://img.shields.io/github/v/release/lioneil/arc-stones-es-theme" alt="Latest release"></a>
</p>

Arc Stones (ARC-STONES) is an EmulationStation theme made for the Anbernic RG ARC-S. Every layout is built for small 4:3 screens.

> [!IMPORTANT]
> Arc Stones is tested only on the Anbernic RG ARC-S running Rocknix. It uses `<subset>` theme options, which only Batocera-family EmulationStation reads (Rocknix, Batocera and similar forks). It is likely to work on other Batocera-family firmware with 4:3 screens, but that is untested.

> [!TIP]
> Using RetroPie? Try the sister theme [Obsidian](https://github.com/lioneil/obsidian-es-theme-retropie) instead.

## Table of Contents

- [Features](#features)
- [Theme Configuration](#theme-configuration)
- [Installation](#installation)
- [Scraping Game Assets](#scraping-game-assets)
- [Custom Collections](#custom-collections)
- [Pause Overlays](#pause-overlays)
- [Development](#development)
- [Known Issues](#known-issues)
- [Credits](#credits)
- [License](#license)

## Features

The theme supports EmulationStation's gamelist view styles, tuned for 4:3 handheld screens:

- Basic
- Detailed
- Video
- Grid

### System View

Each supported custom collection ships with its own artwork, shown in the system carousel.

<table style="width: 100%">
  <tbody>
    <tr>
      <td> <img src="./assets/screenshots/system1.png" alt="System carousel 1"> </td>
      <td> <img src="./assets/screenshots/system2.png" alt="System carousel 2"> </td>
    </tr>
    <tr>
      <td> <img src="./assets/screenshots/system3.png" alt="System carousel 3"> </td>
      <td> <img src="./assets/screenshots/system4.png" alt="System carousel 4"> </td>
    </tr>
  </tbody>
</table>

### Grid View

The Grid view shows box art by default, and the Grid Image Source option switches it to screenshots or marquees.

<table style="width: 100%">
  <tbody>
    <tr>
      <td> <img src="./assets/screenshots/collection1.png" alt="Grid view 1"> </td>
      <td> <img src="./assets/screenshots/collection2.png" alt="Grid view 2"> </td>
    </tr>
    <tr>
      <td> <img src="./assets/screenshots/gamelist-grid-genesis.png" alt="Grid view of the Genesis"> </td>
      <td> <img src="./assets/screenshots/gamelist-grid-collection.png" alt="Grid view of the Darkstalkers collection"> </td>
    </tr>
  </tbody>
</table>

### Basic, Detailed and Video Views

The Basic view is a full-width game list with the system or collection art peeking in from the bottom right. The Detailed and Video views share one layout: the game list on the left, and on the right the box art (Detailed) or the game's video (Video), followed by the release year, genre and description. The Video view shows the screenshot when a game has no video.

<table style="width: 100%">
  <tbody>
    <tr>
      <td> <img src="./assets/screenshots/gamelist-basic-snes.png" alt="Basic view of the SNES"> </td>
      <td> <img src="./assets/screenshots/gamelist-detailed-snes.png" alt="Detailed view of the SNES"> </td>
    </tr>
  </tbody>
</table>

## Theme Configuration

The theme exposes these options under EmulationStation's _User Interface Settings > Theme Configuration_:

| Option | Choices |
| --- | --- |
| Gamelist View Style | Automatic (default, shows the Grid view), Basic, Detailed, Video, Grid (provided by EmulationStation) |
| Default Grid Size | Automatic (default), other sizes provided by EmulationStation |
| System Theme | Dark (default), Light |
| Background | Solid (default), Grid |
| Accent Color | Old Gold (default), Red, Blue, Yellow, Green, Pink, Gray, White |
| System Carousel Style | Logos and Artwork (default), Logos only |
| Game Metadata | Off (default), On |
| Grid Image Source | Thumbnail (default), Image, Marquee |

![Theme Configuration](./assets/screenshots/settings1.png)

## Installation

The theme folder goes in `/storage/.config/emulationstation/themes/arc-stones` on Rocknix.

**Release zip (recommended)**

1. Download the latest zip from the [releases page](https://github.com/lioneil/arc-stones-es-theme/releases).
2. Extract it and copy the folder to `/storage/.config/emulationstation/themes/arc-stones` over SMB or SSH.

**Git (if your firmware has it)**

From `/storage/.config/emulationstation/themes`, run:

```bash
git clone --depth=1 https://github.com/lioneil/arc-stones-es-theme.git arc-stones
```

**Enable the theme**

Pick it under _UI Settings > Theme Set_, then restart EmulationStation.

The scripts in `.bin/` run over SSH on the device, from the theme folder.

## Scraping Game Assets

The theme is designed around scraped media (covers, screenshots, marquees). Any scraper that EmulationStation supports will work. Rocknix's built-in scraper is enough to start, and [Skyscraper](https://github.com/Gemba/skyscraper) gives you finer control over the output artwork.

> [!TIP]
> The author's game posters and grids are on [SteamGridDB](https://www.steamgriddb.com/profile/76561198375043098) and can be used as covers.

A minimal `~/.skyscraper/artwork.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<artwork>
  <output type="cover"/>
  <output type="screenshot"/>
  <output type="texture"/>
  <output type="wheel"/>
  <output type="marquee" resource="wheel"/>
</artwork>
```

## Custom Collections

The theme ships artwork for 30 game collections. In EmulationStation, go to _Menu > Game Collection Settings > Create New Custom Collection from Theme_, pick a collection and start adding games. A script can fill most of them for you.

**Filled by the script**

| Folder | Series |
| --- | --- |
| `artoffighting` | Art of Fighting |
| `asterix` | Asterix |
| `contra` | Contra |
| `darkstalkers` | Darkstalkers |
| `earthwormjim` | Earthworm Jim |
| `fatalfury` | Fatal Fury |
| `finalfight` | Final Fight |
| `jojo` | JoJo's Bizarre Adventure |
| `kof` | The King of Fighters |
| `marvelvscapcom` | Marvel vs. Capcom |
| `megamanx` | Mega Man X |
| `metalslug` | Metal Slug |
| `metroid` | Metroid |
| `pokemon` | Pokemon |
| `powerinstinct` | Power Instinct |
| `romhacks` | ROM Hacks |
| `samuraishodown` | Samurai Shodown |
| `sonic` | Sonic the Hedgehog |
| `streetfighter` | Street Fighter |
| `streetsofrage` | Streets of Rage |
| `supermario` | Super Mario |
| `tmnt` | Teenage Mutant Ninja Turtles |
| `zelda` | The Legend of Zelda |

**Filled by hand** (use _Create New Custom Collection from Theme_)

| Folder | Series |
| --- | --- |
| `beatemup` | Beat 'em Up |
| `bootlegs` | Bootleg Games |
| `breakers` | Breakers |
| `capcomvssnk` | Capcom vs. SNK |
| `fightershistory` | Fighter's History |
| `mortalkombat` | Mortal Kombat |
| `thelastblade` | The Last Blade |

### Automatic Custom Collections

The theme comes with a low-tech script that fills the collections for you. It prompts for your ROMs and collections paths, and auto-detects the Rocknix defaults (`/roms` or `/storage/roms`, and `/storage/.config/emulationstation/collections`).

From the theme folder (`/storage/.config/emulationstation/themes/arc-stones`), make the script executable:

```bash
chmod a+x .bin/generate-custom-collections.sh
```

Run it:

```bash
.bin/generate-custom-collections.sh
```

Flags:

- `-f` deletes all the supported `custom-<name>.cfg` files first, then regenerates them.
- `-n <name>` scans for one supported collection only.
- `-fn <name>` forces regeneration of a single collection.
- `-l` prints the list of supported collections.

> [!CAUTION]
> `-f` deletes the `.cfg` files of every supported collection before regenerating them. Your own `custom-*.cfg` files are left alone.

For example, to force regeneration of one collection:

```bash
.bin/generate-custom-collections.sh -fn streetfighter
```

The script writes `custom-<collection-name>.cfg` files to your EmulationStation collections directory. Then in EmulationStation, go to Main Menu (press start) > Game Collection Settings > Custom Game Collections, and check the collections you want.

**How it works**

The script reads your `roms` directory and matches the file names it finds against a preset of known file names for each collection: a file is a match when its name starts with one of the preset names, ignoring case. It is low-tech: the link between a collection and its games is hardcoded in the [script](./.bin/generate-custom-collections.sh), which also lists the file names for each collection. It only picks up files with a common ROM extension (`nes`, `sfc`, `gba`, `md`, `zip`, `chd` and so on, case-insensitive); the full list is `VALID_EXTENSIONS` in the script.

## Pause Overlays

RetroArch supports [overlays](https://docs.libretro.com/guides/libretro-overlays/), most commonly used for bezels (border artwork, marquees and the like). Pause overlays combine RetroArch's pause state with toggling an overlay. Here is another repository that does the same thing: [svera/arcade-pause-overlays](https://github.com/svera/arcade-pause-overlays).

The theme offers a simple pause overlay in two colors, plus a Neo Geo one:

<table style="width: 100%">
  <tbody>
    <tr>
      <td colspan="2">
        <img src="./assets/pause/generic/pause-yellow-transparent-overlay.png" alt="Generic pause overlay, yellow">
      </td>
    </tr>
    <tr>
      <td colspan="2"><strong>Other Pause Overlays</strong></td>
    </tr>
    <tr>
      <td>
        <img src="./assets/pause/generic/pause-white-transparent-overlay.png" alt="Generic pause overlay, white">
      </td>
      <td>
        <img src="./assets/pause/neogeo/pause-neogeo-overlay.png" alt="Neo Geo pause overlay">
      </td>
    </tr>
  </tbody>
</table>

**Installation**

The available overlays are `generic` and `neogeo`. The [assets/pause](./assets/pause/) directory holds them all.

> [!WARNING]
> The installer edits your RetroArch config (`/storage/.config/retroarch/retroarch.cfg` on Rocknix) and backs it up to `retroarch.cfg.bak` first. It stops with an error if that file does not exist. If your config is elsewhere, run the script with `RETROARCH_CONFIG_FILE=<path>` set; the overlays are installed next to that file.

From the theme folder (`/storage/.config/emulationstation/themes/arc-stones`), make the script executable:

```bash
chmod a+x .bin/install-pause-overlay.sh
```

Install an overlay by name, for example `generic`:

```bash
.bin/install-pause-overlay.sh generic
```

To install both overlays, use `all`; the last one installed (`neogeo`) becomes the active overlay:

```bash
.bin/install-pause-overlay.sh all
```

The script writes the following to your RetroArch config (the path shown is for the `generic` overlay):

```env
input_overlay_enable = true
input_overlay = "/storage/.config/retroarch/overlays/pause/generic/arc-stones-generic-pause-overlay.cfg"
```

Then a bit of manual setup is left. In `retroarch.cfg`, set the overlay trigger to the same key as the pause toggle:

```env
input_pause_toggle = "p"  # keyboard "P"
input_overlay_next = "p"  # same as the pause toggle key

input_pause_toggle_btn = "10" # specify your controller pause, 10 might not be the correct value for your controller
input_overlay_next_btn = "10" # specify your controller pause
```

The input settings can also be changed in RetroArch's GUI under Configuration > Input.

Once installed, feel free to go into the `/storage/.config/retroarch/overlays/pause/` directory and edit the `.cfg` file to your liking.

## Development

The repo ships a preview that runs Rocknix's EmulationStation (the same build as the ARC-S) in a 640x480 window on a Linux desktop, using Docker and Xephyr, with nothing installed on your system. It needs Docker usable as your user, Xephyr and an X11 session.

From the repo root, open the preview. The first run builds the image, which takes 10 to 20 minutes:

```bash
dev/preview
```

Press F4 in the window to restart EmulationStation with your latest edits. Theme XML errors print in the terminal.

While it runs, save a screenshot to `dev/shots/` from the repo root:

```bash
dev/preview shot <name>
```

Clear the preview's saved state from the repo root:

```bash
dev/preview reset
```

> [!TIP]
> [MAINTENANCE.md](./MAINTENANCE.md) has the keyboard map, how to use your own library and how to update the pinned build.

## Known Issues

- Popup dialogs (e.g. the upgrade prompt) have no top padding. The popup reuses `menuBackground` nine-patch styling, which does not support a `padding` property. A fix likely requires adjusting the `frame.png` nine-patch image or a patch to EmulationStation's source.

## Credits

Arc Stones is based on [Obsidian](https://github.com/lioneil/obsidian-es-theme-retropie) by lioneil, which is based on [art-book](https://github.com/anthonycaccese/es-theme-art-book) by anthonycaccese, Carbon v2.5 by Tomaz, Carbon v2.4 by Rookervik (Eric Hettervik), and Simple by Nils Bonenberger.

**Artwork**

- System logos are from the [Carbon theme](https://github.com/RetroPie/es-theme-carbon-2021).
- Additional system, platform and console logos are from [Dan Patrick](https://archive.org/details/console-logos-professionally-redrawn-plus-official-versions).
- The [Bootleg Games](./bootlegs/marquee.png) logo was created by the author.
- The "ROM" text in the [ROMHacks](./romhacks/marquee.png) logo was generated with [Text Studio](https://www.textstudio.com/).
- The "Hacks" text in the [ROMHacks](./romhacks/marquee.png) logo uses Lazer '84, a free font inspired by the 80s, designed by [Juan Hodgson](https://www.behance.net/gallery/31261857/LAZER-84-Free-Font).
- Game posters by the author, on [SteamGridDB](https://www.steamgriddb.com/profile/76561198375043098).

**Bundled media**

- Menu icons (`assets/icons/*.png` except `Games.png` and `brightness.png`), the gamepad, gun and wheel icons, and the scroll sound are from Batocera's [Carbon theme](https://github.com/fabricecaruso/es-theme-carbon) by fabricecaruso.
- The static video (`assets/video/static.mp4`) is from [art-book](https://github.com/anthonycaccese/es-theme-art-book) by anthonycaccese.
- The battery icons, `wifi.svg`, `planemode.svg`, `Games.png`, `brightness.png` and the back, launch and select sounds are of unknown origin. If you made one of them, open an issue and it will be credited.

**Fonts**

- Cabin by Pablo Impallari (SIL Open Font License 1.1). The bold file is the copy bundled in [art-book](https://github.com/anthonycaccese/es-theme-art-book), the regular file the one in Batocera's [Carbon theme](https://github.com/fabricecaruso/es-theme-carbon).

**Trademarks**

Game, console and company names, logos and artwork belong to their respective owners. They are used here for identification and are outside the theme's license.

## License

The theme's own XML, layouts and original art are licensed under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). See [LICENSE](./LICENSE). The bundled font keeps its SIL Open Font License 1.1.
