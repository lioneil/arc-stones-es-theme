<p align="center">
  <img src="./arcstones.png" alt="Arcstones">
</p>

# ARC-STONES

Arcstones (or ARC-STONES) is acronym for ARC-S Theme on EmulationStation, suggesting it is optimized for the handheld, Anbernic RG ARC-S. Silly names aside, the theme is developed with 4:3 small screens in mind and will _probably_ work with most EmulationStation handhelds.

```
based on obsidian-es-theme-retropie by lioneil
For use with EmulationStation (http://www.emulationstation.org/)
```

## Table of Contents

- [ARC-STONES](#arc-stones)
  - [Table of Contents](#table-of-contents)
  - [Features](#features)
    - [System View](#system-view)
    - [Basic View](#basic-view)
    - [Detailed / Video View](#detailed--video-view)
    - [Grid View](#grid-view)
    - [Theme Configuration](#theme-configuration)
  - [Installation](#installation)
  - [Scraping Game Assets](#scraping-game-assets)
  - [Custom Collections](#custom-collections)
  - [Pause Overlays](#pause-overlays)
  - [Conclusion](#conclusion)
    - [Attributions](#attributions)


## Features

The theme supports EmulationStation's gamelist view styles, tuned for 4:3 handheld screens.

- Basic
- Detailed
- Video
- Grid


### System View

**Custom Collection Carousel**

Each supported custom collection ships with its own artwork, shown in the system carousel.

<table style="width: 100%">
  <tbody>
    <tr>
      <td> <img src="./assets/screenshots/system1.png"> </td>
      <td> <img src="./assets/screenshots/system2.png"> </td>
    </tr>
    <tr>
      <td> <img src="./assets/screenshots/system3.png"> </td>
      <td> <img src="./assets/screenshots/system4.png"> </td>
    </tr>
  </tbody>
</table>

**Default Platform**

> TODO: add screenshot of the default platform system carousel.

<!-- ![Systems View - Platform](./assets/screenshots/system.platform.png) -->


### Basic View

> TODO: add Basic View screenshots.

<!--
<table style="width: 100%">
  <tbody>
    <tr>
      <td colspan="2"> <img src="./assets/screenshots/basic.png"> </td>
    </tr>
    <tr>
      <td> <img src="./assets/screenshots/basic.snes.png"> </td>
      <td> <img src="./assets/screenshots/basic.collection.png"> </td>
    </tr>
  </tbody>
</table>
-->


### Detailed / Video View

> [!NOTE]
> **Video View** is the same layout as Detailed View, but a video will play in the background after a delay (requires scraping video enabled).

The Detailed view shows scraped media (cover/screenshot/marquee) alongside the gamelist.

<table style="width: 100%">
  <tbody>
    <tr>
      <td> <img src="./assets/screenshots/collection1.png"> </td>
      <td> <img src="./assets/screenshots/collection2.png"> </td>
    </tr>
  </tbody>
</table>

> TODO: add full Detailed and Video View screenshots for non-collection systems.

<!--
<table style="width: 100%">
  <tbody>
    <tr>
      <td colspan="2"> <img src="./assets/screenshots/detailed.png"> </td>
    </tr>
    <tr>
      <td> <img src="./assets/screenshots/detailed.metalslug.png"> </td>
      <td> <img src="./assets/screenshots/detailed.sonic.png"> </td>
    </tr>
  </tbody>
</table>
-->


### Grid View

> TODO: add Grid View screenshots.

<!--
<table style="width: 100%">
  <tbody>
    <tr>
      <td colspan="2"> <img src="./assets/screenshots/grid.scraped.png"> </td>
    </tr>
    <tr>
      <td> <img src="./assets/screenshots/grid.allgames.png"> </td>
      <td> <img src="./assets/screenshots/grid.romhacks.png"> </td>
    </tr>
  </tbody>
</table>
-->


### Theme Configuration

The theme exposes a number of options under EmulationStation's _UI Settings > Theme Configuration_:

- **Gamelist View Style** &mdash; Automatic / Basic / Detailed / Video / Grid
- **Default Grid Size**
- **System Theme** &mdash; Dark / (more to come)
- **Background** &mdash; Solid / (more to come)
- **Accent Color** &mdash; pick the highlight color used across the theme
- **System Carousel Style** &mdash; Logos and Artwork / Logos / Artwork
- **Media Poster** &mdash; Rectangle / Square
- **Game Metadata** &mdash; On / Off
- **Reset Customizations**

![Theme Configuration](./assets/screenshots/settings1.png)


## Installation

**Using Git** (Rocknix / ArkOS / similar handhelds):

```bash
cd /storage/.config/emulationstation/themes
git clone --depth=1 git@github.com:lioneil/arc-stones-es-theme.git arc-stones
```

**Using Git** (RetroPie):

```bash
cd ~/.emulationstation/themes
git clone --depth=1 git@github.com:lioneil/arc-stones-es-theme.git arc-stones
```

**Manual installation**:

- Download the [latest](https://github.com/lioneil/arc-stones-es-theme/releases) zip file (the highest tag will always be the latest stable release).
- Extract the contents to your EmulationStation themes directory (e.g. `/storage/.config/emulationstation/themes/arc-stones/` on Rocknix, or `~/.emulationstation/themes/arc-stones/` on RetroPie).

See other [releases](https://github.com/lioneil/arc-stones-es-theme/releases).


## Scraping Game Assets

The theme is designed around scraped media (covers, screenshots, marquees). Any scraper that EmulationStation supports will work, but for best results use [Skyscraper](https://github.com/Gemba/skyscraper) or your platform's built-in scraper with cover/screenshot/marquee outputs enabled.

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

The theme supports various game collections (e.g. streetfighter, megamanx, darkstalkers, etc).

<table style="width: 100%">
  <tbody>
    <tr>
      <td> <img src="./assets/screenshots/system1.png"> </td>
      <td> <img src="./assets/screenshots/system2.png"> </td>
    </tr>
  </tbody>
</table>

In EmulationStation, go to _Menu > Game Collection Settings > Create New Custom Collection from Theme_, pick the collection you want and start adding games. There is a way to automate this process, detailed below.

**Automatic Custom Collection from Theme**

The theme comes with a (low-tech) script to automate the collections of games. The script auto-detects your ROMs and collections paths for the platform you're on (Rocknix, RetroPie, etc.), and prompts you to confirm or override them before running.

```bash
cd /storage/.config/emulationstation/themes/arc-stones # or wherever you installed the theme.
chmod a+x .bin/generate-custom-collections.sh
.bin/generate-custom-collections.sh

# add -f to DELETE ALL custom-[supported].cfg files first then force regenerate.
# Only supported custom collections are deleted; your own custom-*.cfg will not be touched.
.bin/generate-custom-collections.sh -f

# add -n to only scan for a specific supported collection
.bin/generate-custom-collections.sh -n streetfighter

# combine flags to force regeneration of a single collection
.bin/generate-custom-collections.sh -fn streetfighter

# add -l to just print the list of supported custom collections
.bin/generate-custom-collections.sh -l
```

This will generate `custom-<collection-name>.cfg` files in your EmulationStation collections directory.

Then in EmulationStation, go to Main Menu (press start) > Game Collection Settings > Custom Game Collections, and check all desired collections.

Please see the [list](./SUPPORTED_CUSTOM_COLLECTIONS.txt) of currently supported game collections. The list might expand.

**How it works**

The script will attempt to read your `roms` directory, and try to regex-match the file names found against a preset of known file names for a given custom-collection. It's pretty low-tech in a sense that the association between a custom-collection and what games go in that collection is hardcoded in the script. Check out the [script](./.bin/generate-custom-collections.sh) to see the list of files and its associated custom-collection.


## Pause Overlays

RetroArch supports [Overlays](https://docs.libretro.com/guides/libretro-overlays/), most commonly used for bezels (border artwork, marquees, etc). Pause Overlays are custom overlays that combine RetroArch's pause state with toggling an overlay.

Here's another repository that does the same thing: [svera/arcade-pause-overlays](https://github.com/svera/arcade-pause-overlays)

The theme offers a simple pause overlay:

<table style="width: 100%">
  <tbody>
    <tr>
      <td colspan="2">
        <img src="./assets/pause/generic/pause-yellow-transparent-overlay.png">
      </td>
    </tr>
    <tr>
      <td colspan="2"><strong>Other Pause Overlays</strong></td>
    </tr>
    <tr>
      <td>
        <img src="./assets/pause/generic/pause-white-transparent-overlay.png">
      </td>
      <td>
        <img src="./assets/pause/neogeo/pause-neogeo-overlay.png">
      </td>
    </tr>
  </tbody>
</table>

**Installation**

Install via script:

```bash
cd /storage/.config/emulationstation/themes/arc-stones # or wherever you installed the theme.
chmod a+x .bin/install-pause-overlay.sh

.bin/install-pause-overlay.sh <overlay>

# where <overlay> is one of the supported overlays.
# E.g.
.bin/install-pause-overlay.sh generic # will install the generic overlay
```

For the list of all supported Pause Overlays, look into the [assets/pause](./assets/pause/) directory. Supported overlays will expand in future releases.

Once installed - for example the `generic` overlay - it will write the following to your RetroArch config:

```env
input_overlay_enable = true
input_overlay = "~/.config/retroarch/overlays/pause/generic/arc-stones-generic-pause-overlay.cfg"
```

Then there is a bit of manual setup for you to do. In your `retroarch.cfg`, override the input overlay trigger to be the same as the pause toggle key:

```env
input_pause_toggle = "p"  # keyboard "P"
input_overlay_next = "p"  # same as the pause toggle key

input_pause_toggle_btn = "10" # specify your controller pause, 10 might not be the correct value for your controller
input_overlay_next_btn = "10" # specify your controller pause
```

> TODO: add a screenshot of the pause overlay in action on the ARC-S.

<!-- ![Screenshot - Pause Overlay](./assets/screenshots/pause.png) -->

The input settings can also be done in RetroArch GUI > Configuration > Input.

Once installation is done, feel free to go into `~/.config/retroarch/overlays/pause/` directory and modify the `.cfg` file to your liking.


## Known Issues

- Popup dialogs (e.g. upgrade prompt) have no top padding. The popup reuses `menuBackground` nine-patch styling, which does not support a `padding` property. A fix likely requires adjusting the `frame.png` nine-patch image or a patch to EmulationStation's source.


## Conclusion

Thank you for checking out the theme! :heart:

I will be looking to expand the supported custom collections, theme options, and pause overlays in future releases.

---

### Attributions

- System logos directly copied from [carbon theme](https://github.com/RetroPie/es-theme-carbon-2021)
- Additional system, platform, and console logos from [Dan Patrick](https://archive.org/details/console-logos-professionally-redrawn-plus-official-versions)
- [Bootleg Games](./bootlegs/marquee.png) logo created by me.
- "ROM" text in [ROMHacks](./romhacks/marquee.png) logo generated from <a href="https://www.textstudio.com/">Text Studio</a>
- "Hacks" text in [ROMHacks](./romhacks/marquee.png) logo used Lazer '84 Font - a free font inspired in 80's. Designed by [Juan Hodgson](https://www.behance.net/gallery/31261857/LAZER-84-Free-Font).
