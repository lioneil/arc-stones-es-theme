# Rocknix theme preview in Docker

`dev/preview` opens Rocknix's EmulationStation, built from the same commit as the developer's ARC-S, in a 640x480 Xephyr window with Arc Stones loaded live from the working tree. A Docker image holds the compiler, the libraries and ES itself, so nothing is installed on the host beyond the Docker and Xephyr already present. Placeholder games fill every system and collection the theme styles, or a folder copied from the device replaces them. Saved settings, generated data and screenshots stay in gitignored folders under `dev/`.

## Decisions

- **ES runs in Docker and draws into Xephyr.** Building ES on the host was rejected: it needs SDL2, VLC, Boost and other `-dev` packages installed system-wide. Running Xvfb and a VNC viewer inside the container was rejected as an extra tool and extra lag for no gain on a desktop with X11.
- **The build matches the device.** `dev/rocknix.env` pins `ROCKNIX/emulationstation-next` at `9b65ae08d35c3b1f68db85e7d22851efefef9cb0`, the commit Rocknix build 3f19a95 (20260405 nightly) ships, with the device's flags `-DROCKNIX=1 -DGLES2=1 -DDISABLE_KODI=1 -DENABLE_FILEMANAGER=0 -DCEC=0 -DUSE_SYSTEM_PUGIXML=1`. `-DENABLE_PULSE=1` is dropped because the container has no sound server. Updating the device means editing that one file.
- **GLES2 through Mesa's software renderer.** The device renders with GLES2, so the preview does too. If the first build shows GLES2 cannot get a context through Xephyr, the preview switches to ES's desktop GL renderer and the switch is recorded under Amendments as a known difference from the device.
- **Only Xephyr's socket enters the container.** The container sees `/tmp/.X11-unix/X<N>` for its own Xephyr display, never the desktop's display, so ES cannot read or draw on other windows.
- **The container runs as the host user's UID and GID,** so files written under `dev/` stay owned by the developer.
- **The tooling is committed; its data is not.** `dev/.state/`, `dev/library/` and `dev/shots/` are gitignored, and `.gitattributes` keeps `dev/` and the other development files out of `git archive`.

## User Stories

**US-1. As the theme developer**, _I want one command that builds the preview image_, **so that** _I never install build packages on my machine_. First build under 20 minutes, rebuilds from cache under 1 minute. Where: this ticket.

**US-2. As the theme developer**, _I want one command that opens EmulationStation with Arc Stones in a 640x480 Xephyr window_, **so that** _I see what the ARC-S shows_. Window up under 15 seconds once the image exists. Where: this ticket.

**US-3. As the theme developer**, _I want the theme mounted live from my working tree_, **so that** _an edit shows after restarting ES without rebuilding anything_. Restart under 10 seconds. Where: this ticket.

**US-4. As the theme developer**, _I want placeholder games named to match every collection, with generated cover, screenshot and marquee images_, **so that** _every view and collection has content_. Where: this ticket.

**US-5. As the theme developer**, _I want to point the preview at a local folder of ROMs, gamelists and media copied from my ARC-S_, **so that** _it looks like my real library_, with the folder gitignored. Where: this ticket.

**US-6. As the theme developer**, _I want the keyboard pre-mapped and theme options kept between runs_, **so that** _I can test System Theme, Accent Color and Carousel Style through ES's own menu_. Where: this ticket.

**US-7. As the theme developer**, _I want ES's log in my terminal_, **so that** _missing files and bad XML show up before I copy anything to the device_. Where: this ticket.

**US-8. As the theme developer**, _I want one command that saves a PNG of the window_, **so that** _I can produce README screenshots_. Where: this ticket.

**US-9. As the theme developer**, _I want a reset command that clears saved settings and generated data_, **so that** _I can start clean_. Where: this ticket.

**US-10. As a contributor**, _I want `MAINTENANCE.md` to explain the preview, and `dev/` kept out of the release zip_, **so that** _others can use it and players never download it_. Where: this ticket.

## Acceptance Criteria

- AC-1: When the developer runs `dev/preview build`, or runs `dev/preview` with no image for the pinned commit present, the script shall build the image from `dev/Dockerfile` at the commit in `dev/rocknix.env`, and the host shall gain no installed packages. (US-1)
- AC-2: When the developer runs `dev/preview`, the script shall open a 640x480 Xephyr window showing EmulationStation with the Arc Stones system carousel. (US-2)
- AC-3: While the preview runs, the theme shall be read from the working tree, and when ES exits through its own quit (F4 or the menu), the script shall restart ES in the same window with the current files. (US-3)
- AC-4: When `dev/.state` holds no generated library and `dev/library/` is absent, the first run shall create placeholder ROMs, images, a `gamelist.xml` per system, and a `custom-<name>.cfg` with at least one game for each of the 26 theme collections, all enabled in ES. (US-4)
- AC-5: When `dev/library/roms/` exists, the preview shall show its systems, gamelists and media in place of the placeholders, and when `dev/library/collections/` exists, its `custom-*.cfg` files in place of the generated ones. (US-5)
- AC-6: The keyboard shall drive ES with no mapping prompt, and a theme option changed in ES's menu shall still be set after the preview is stopped and started again. (US-6)
- AC-7: While the preview runs, the terminal shall show ES's log, including theme parse errors and missing-file warnings. (US-7)
- AC-8: When the developer runs `dev/preview shot [name]` while the preview runs, the script shall write a 640x480 PNG of the window to `dev/shots/<name>.png`, with a timestamp as the default name. (US-8)
- AC-9: When the developer runs `dev/preview reset`, the script shall delete `dev/.state`, and the next run shall start from the fixtures. (US-9)
- AC-10: If Docker or Xephyr is missing, the Docker daemon refuses the user, the pinned commit cannot be fetched, or Xephyr does not come up within 5 seconds, then the script shall print the cause and exit non-zero without leaving a Xephyr process or container behind. (US-1, US-2)
- AC-11: When the preview is stopped with Ctrl+C or by closing the window, the script shall stop the container and Xephyr. (US-2)
- AC-12: After any number of preview runs, `git status` shall show no new files, and `git archive HEAD` shall contain no path under `dev/`, `docs/`, `.github/` or `.diskette/`, and no `MAINTENANCE.md`. (US-10)
- AC-13: `MAINTENANCE.md` shall have a Preview section giving the prerequisites (Docker, Xephyr), every `dev/preview` command, the keyboard mapping, the `dev/library/` layout and how to update the pinned commit. (US-10)

## Design

### `dev/rocknix.env`

Shell-style `KEY=value` lines read by `dev/preview` and passed to the build as build arguments: `ROCKNIX_BUILD` (the device build, `20260405 nightly 3f19a95`, documentation only) and `ES_COMMIT` (the full 40-character SHA, which git verifies on checkout). The image tag is `arc-stones-preview:<first 7 characters of ES_COMMIT>`, so changing the pin builds a new image and keeps the old one usable until removed.

### `dev/Dockerfile`

Two stages on the same Debian release. The build stage installs the build packages, clones `https://github.com/ROCKNIX/emulationstation-next`, checks out `ES_COMMIT` (stopping when the commit cannot be fetched), runs `git submodule update --init --recursive`, and compiles with the flags in Decisions, as the device's `git` package handler does. The runtime stage copies the `emulationstation` binary and its `resources/` to the paths ES reads, and installs only the runtime libraries, Mesa's software GL and GLES (`libgl1-mesa-dri`, `libegl1`, `libgles2`), ImageMagick and `tini`. The entrypoint is `dev/entrypoint.sh`, copied into the image.

Errors: a failed clone, checkout or compile fails `docker build`, and the script reports the failed step.

### `dev/fixtures/`

- `es_systems.cfg`: Rocknix-style system entries with `<path>/storage/roms/<system></path>` for arcade, neogeo, snes, megadrive, nes, gb, gba and psx, each with a `<theme>` equal to its name and a no-op `<command>`.
- `es_input.cfg`: one keyboard device. Arrow keys move, Return is A (select), Backspace is B (back), Space is Start (menu), Tab is Select, Page Up and Page Down are L1 and R1.
- `es_settings.cfg`: `ThemeSet` set to `arc-stones` and every collection in `games.txt` listed in `CollectionSystemsCustom`.
- `games.txt`: one line per placeholder game, `system|file|title|collection`, with an empty collection for games in no collection. At least one line per theme collection; the file names follow the patterns `.bin/generate-custom-collections.sh` matches, so the generated collections agree with the script's.

### `dev/seed.sh` (runs in the container)

Runs on container start. When `/storage/.config/emulationstation/es_settings.cfg` is absent it copies the three `.cfg` fixtures into `/storage/.config/emulationstation/`, and links `/storage/.emulationstation` to that folder as Rocknix does. When `/storage/roms` is empty and no library is mounted it reads `games.txt` and, per line, creates the empty ROM file, a 3:4 cover, a 4:3 screenshot and a wide marquee with ImageMagick (solid accent background and the title as text), appends the game to `/storage/roms/<system>/gamelist.xml` with `image`, `thumbnail` and `marquee` paths, and appends the ROM path to `/storage/.config/emulationstation/collections/custom-<collection>.cfg`. A second run changes nothing.

### `dev/entrypoint.sh` (runs in the container)

Runs `seed.sh`, starts `tail -F` on ES's log file so the log reaches the container's output, then loops: start `emulationstation --windowed --resolution 640 480 --no-splash --debug`; when it exits, stop the loop if the X socket `/tmp/.X11-unix/X<N>` no longer exists, otherwise start ES again. This is the restart that shows edits.

### `dev/preview` (runs on the host)

Bash, one script, run from anywhere (it resolves the repo root from its own path). Commands:

- no argument: check that `docker` and `Xephyr` exist and that `docker info` succeeds; build the image if its tag is missing; pick the first display number from 10 upward with no `/tmp/.X11-unix/X<N>`; start `Xephyr :<N> -screen 640x480 -title "Arc Stones preview" -no-host-grab`; wait up to 5 seconds for its socket; create `dev/.state` and `dev/shots`; run the container named `arc-stones-preview` in the foreground with `--rm`, `--user <uid>:<gid>`, `DISPLAY=:<N>`, `HOME=/storage`, and these mounts: the Xephyr socket, the repo read-only at `/storage/.config/emulationstation/themes/arc-stones`, `dev/.state` at `/storage`, `dev/shots` at `/shots`, and when present `dev/library/roms` at `/storage/roms` and `dev/library/collections` at `/storage/.config/emulationstation/collections`. A trap on exit and on Ctrl+C stops the container and kills Xephyr; a background watcher stops the container when Xephyr exits, which covers closing the window.
- `build`: build the image even if the tag exists, reusing Docker's cache.
- `shot [name]`: fail with a message when the container is not running; otherwise run ImageMagick's `import -window root` against the container's display through `docker exec` and write `/shots/<name>.png`, defaulting the name to the current date and time.
- `reset`: delete `dev/.state` after checking the container is not running.

Errors are the AC-10 list: each prints one line naming the cause and exits 1.

### Repository files

`.gitignore` gains `/dev/.state/`, `/dev/library/` and `/dev/shots/`. `.gitattributes` gains `export-ignore` for `dev/`, `docs/`, `.github/`, `.diskette/`, `MAINTENANCE.md`, `.gitattributes` and `.gitignore`, keeping its existing merge-driver line. `MAINTENANCE.md` gains the Preview section AC-13 describes, placed before the device testing steps, which stay as the smoke test.

## Verification Plan

### VP-1: Image builds from the pin (covers AC-1, AC-10)

- **Preconditions:** Docker running, no `arc-stones-preview` image present.
- **Expectations:** `dev/preview build` compiles ES at the pinned commit; a second `dev/preview build` reuses the cache; an `ES_COMMIT` that does not exist upstream fails the build.
- **Verified when:** `docker image ls arc-stones-preview` lists the tag `9b65ae0`; the second build finishes in under 1 minute; the unknown-commit build exits non-zero naming the checkout step, and `git status` is unchanged throughout.

### VP-2: The window shows the theme (covers AC-2, AC-7, AC-11)

- **Preconditions:** image built, `dev/.state` absent, X11 session.
- **Expectations:** `dev/preview` opens a 640x480 window with the Arc Stones carousel; the terminal shows ES's log; closing the window or pressing Ctrl+C stops everything.
- **Verified when:** a screenshot of the window is 640x480 and shows the Arc Stones carousel; the terminal log contains the parse error for `darkstalkers/theme.xml` while that defect exists; after each stop, `docker ps` shows no `arc-stones-preview` and no Xephyr process for the display remains.

### VP-3: Edits show after restart (covers AC-3)

- **Preconditions:** preview running.
- **Expectations:** a change to a colour in the working tree appears after quitting ES with F4, in the same window.
- **Verified when:** two screenshots taken before and after the edit and the F4 restart differ in that colour, the window never closed, and the restart took under 10 seconds.

### VP-4: Placeholder library and collections (covers AC-4)

- **Preconditions:** `dev/.state` absent, `dev/library/` absent.
- **Expectations:** first run creates the placeholder ROMs, images, gamelists and collections.
- **Verified when:** `dev/.state/.config/emulationstation/collections/` holds 26 `custom-*.cfg` files, each non-empty; the system carousel offers each collection; the Detailed view of one system shows the generated screenshot, and its Grid view shows the generated covers with Grid Image Source set to Thumbnail and the generated marquees with it set to Marquee.

### VP-5: Real library replaces placeholders (covers AC-5)

- **Preconditions:** `dev/library/roms/<system>/` with at least one ROM, a `gamelist.xml` and its media; optionally `dev/library/collections/custom-<name>.cfg`.
- **Expectations:** the preview shows that library and no placeholder games.
- **Verified when:** the gamelist of that system lists the library's games with their media, and no placeholder title appears in any system.

### VP-6: Keyboard and persisted options (covers AC-6, AC-9)

- **Preconditions:** preview running from a fresh `dev/.state`.
- **Expectations:** no controller mapping screen; changing Accent Color in Theme Configuration survives a stop and start; `dev/preview reset` brings back the defaults.
- **Verified when:** the first screen is the system carousel; after stop and start the chosen accent is still applied; after `reset` and start the accent is Old Gold again.

### VP-7: Screenshot command (covers AC-8)

- **Preconditions:** preview running; then preview stopped.
- **Expectations:** `dev/preview shot` writes a PNG of the window while running and refuses with a message when stopped.
- **Verified when:** `dev/shots/` holds a 640x480 PNG with a timestamp name, `dev/preview shot carousel` writes `dev/shots/carousel.png`, and the stopped case exits 1 with a message.

### VP-8: Failure messages (covers AC-10)

- **Preconditions:** each fault simulated in turn: `Xephyr` absent from `PATH`, `docker` absent from `PATH`, a Docker socket the user cannot reach.
- **Expectations:** the script names the cause and exits 1 with nothing left running.
- **Verified when:** each case prints a one-line cause, exits 1, and leaves no container or Xephyr process.

### VP-9: Repository stays clean and the zip excludes development files (covers AC-12, AC-13)

- **Preconditions:** the preview has run at least once with a screenshot taken; the change is committed.
- **Expectations:** generated files are ignored and the release archive holds only theme files; `MAINTENANCE.md` documents the preview.
- **Verified when:** `git status --porcelain` is empty; the file list of `git archive HEAD` has no entry under `dev/`, `docs/`, `.github/` or `.diskette/` and no `MAINTENANCE.md`; `MAINTENANCE.md` has a Preview section covering every item AC-13 lists.

## Amendments

- Scripts in `dev/` are mounted read-only at `/opt/preview` at run time instead of copied into the image, so script edits need no rebuild.
- The pinned EmulationStation commit is on no branch of the upstream repository (`master` does not contain it), so the image fetches it by hash with `git fetch origin <hash>` instead of cloning `master`.
- ES at commit 9b65ae0 does not log XML parse errors in a theme's per-system files (observed with the malformed `darkstalkers/theme.xml`), so `dev/entrypoint.sh` runs `xmllint` over the theme before each start and prints failures prefixed `theme XML:`. The device runs the same ES, so such a file fails silently there too.
- The restart loop ends when an X connection test (`import -display "$DISPLAY" ... null:`) fails after ES exits, and the host watcher in `dev/preview` stops the container when Xephyr exits. Testing for the socket file does not work: with only `/tmp/.X11-unix/X<N>` bind-mounted, the path survives Xephyr's death inside the container.
- `games.txt` follows the name patterns of `.bin/generate-custom-collections.sh`, but the two do not produce identical collections: that script accepts fewer file extensions (no `.md`, `.nes`, `.gb`, `.gba`, `.bin`) and has no `beatemup`, `bootlegs` or `capcomvssnk` entries. Seed writes the collections directly from `games.txt`.
- VP-4's pass bar now names what each view shows: the theme's Detailed layout (`detailed.xml`) has no cover or marquee element, so it shows the screenshot, and the Grid view shows covers or marquees by its Grid Image Source option.
