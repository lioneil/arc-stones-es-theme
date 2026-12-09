# Rocknix theme preview in Docker

Feature plan for DEV-0002. Spec: `/storage/development/lioneil/arc-stones-es-theme-retropie/docs/dev/in-progress/DEV-0002/DEV-0002-spec-rocknix-theme-preview-in-docker.md`.

## Code grounding

- Create: `dev/rocknix.env`: the pinned Rocknix build and EmulationStation commit.
- Create: `dev/Dockerfile`: two-stage image that compiles `ROCKNIX/emulationstation-next` with the device's flags.
- Create: `dev/fixtures/es_systems.cfg`, `dev/fixtures/es_input.cfg`, `dev/fixtures/es_settings.cfg`: Rocknix-style ES config for the preview.
- Create: `dev/fixtures/games.txt`: placeholder game list, one line per game.
- Create: `dev/seed.sh`: fills `/storage` from the fixtures on container start.
- Create: `dev/tests/seed-test.sh`: tests for `dev/seed.sh`, run inside the image.
- Create: `dev/entrypoint.sh`: seeds, streams the ES log, runs ES in a restart loop.
- Create: `dev/preview`: host command (`preview`, `build`, `shot`, `reset`).
- Modify: `.gitignore`: ignore `dev/.state/`, `dev/library/`, `dev/shots/`.
- Modify: `.gitattributes`: keep development files out of `git archive`.
- Modify: `MAINTENANCE.md:1-12`: add a Preview section before "Testing a change".

ES facts this plan relies on, read from `ROCKNIX/emulationstation-next` at `9b65ae08d35c3b1f68db85e7d22851efefef9cb0`:

- `es-core/src/Paths.cpp` (the `#if defined(ROCKNIX)` block): user config folder `/storage/.config/emulationstation`, themes `/storage/.config/emulationstation/themes`, log folder `/var/log` (so the log file is `/var/log/es_log.txt`), system config `/storage/.config/system/configs/system.cfg`. The ES path (resources) is the folder holding the `emulationstation` binary.
- `es-app/src/SystemData.cpp:1332-1346`: `es_systems.cfg` is read from `/storage/.config/emulationstation/es_systems_custom.cfg`, then `/storage/.config/emulationstation/es_systems.cfg`, then the binary's folder, then `/etc/emulationstation/es_systems.cfg`.
- `es-core/src/InputManager.cpp:1062-1064`: `es_input.cfg` is read from `/storage/.config/emulationstation/es_input.cfg`.
- `.gitmodules`: one submodule, `external/pugixml`.
- Rocknix `projects/ROCKNIX/packages/ui/emulationstation/package.mk` at distribution commit `3f19a95`: `-DROCKNIX=1 -DDISABLE_KODI=1 -DENABLE_FILEMANAGER=0 -DCEC=0 -DENABLE_PULSE=1 -DUSE_SYSTEM_PUGIXML=1`, plus `-DGLES2=1` for an OpenGL ES device such as the ARC-S. Source is fetched with `git clone` on branch `master`.

## Confidence

- Container display through Xephyr's socket only, mirroring the common `-v /tmp/.X11-unix/X<N>` pattern; rejected sharing the desktop display (exposes every window).
- Scripts in `dev/` are mounted read-only at `/opt/preview` at run time; rejected copying them into the image (every script edit would need a rebuild). This replaces the spec's "entrypoint copied into the image"; the spec's Amendments records it in Task 2.
- Untested while planning: that Mesa's software GLES2 gets a context through Xephyr (Task 2 proves it first and has the fallback), the exact `es_settings.cfg` root element (Task 1 step 3 reads it from `es-core/src/Settings.cpp`), and the keyboard key names in `es_input.cfg` (Task 1 step 2 reads them from `es-core/src/InputConfig.cpp`).

## Global Constraints

- One shell command per Bash call: no `&&`, `;`, pipes or redirection in tool calls. Scripts themselves may use any Bash.
- Every script starts with `#!/usr/bin/env bash` and `set -euo pipefail`, and is executable (`git update-index --chmod=+x` is not needed: `chmod +x` before the first `git add`).
- No em or en dashes in any file or commit message. No attribution trailers in commits.
- Commit messages: Conventional Commits subject only, describing the code (no ticket codes, no "per the plan").
- Work on branch `feature/DEV-0002-rocknix-preview`, created from the current branch with `git switch -c feature/DEV-0002-rocknix-preview` before Task 1. The working tree holds unrelated uncommitted changes (README.md, LICENSE, docs/, .diskette/, .github/, MAINTENANCE.md): stage only the paths each task names.
- The pinned values, written verbatim wherever used: `ES_COMMIT=9b65ae08d35c3b1f68db85e7d22851efefef9cb0`, image `arc-stones-preview:9b65ae0`, container name `arc-stones-preview`, window `640x480`.

## Phase 1: EmulationStation runs in Xephyr with placeholder games

Ships `dev/preview` and `dev/preview build`: one command opens the theme in a 640x480 window with generated games and collections, logs in the terminal, and cleans up on exit.

### Task 1: Fixtures

**Kind:** peripheral (config data)
**Breaking cases:** a title holding `&` and an apostrophe (`Sonic & Knuckles`, `JoJo's Bizarre Adventure`) must survive into valid XML (targets unescaped titles in Task 3); every one of the 26 collections has at least one line (targets a collection ES shows empty)

**Files:**
- Create: `dev/fixtures/es_systems.cfg`
- Create: `dev/fixtures/es_input.cfg`
- Create: `dev/fixtures/es_settings.cfg`
- Create: `dev/fixtures/games.txt`

- [x] **Step 1: `es_systems.cfg`.** A `<systemList>` with one `<system>` each for `arcade`, `neogeo`, `snes`, `megadrive`, `nes`, `gb`, `gba`, `psx`. Each has `<name>`, `<fullname>` (Arcade, Neo Geo, Super Nintendo, Mega Drive, Nintendo Entertainment System, Game Boy, Game Boy Advance, PlayStation), `<path>/storage/roms/<name></path>`, `<extension>` covering the placeholder files (`.zip` for arcade and neogeo, `.sfc .smc .zip` for snes, `.md .gen .zip` for megadrive, `.nes .zip` for nes, `.gb .zip` for gb, `.gba .zip` for gba, `.bin .cue .chd` for psx), `<command>true</command>`, `<platform>` and `<theme>` equal to the name.
- [x] **Step 2: `es_input.cfg`.** Open `es-core/src/InputConfig.cpp` at the pinned commit (`gh api "repos/ROCKNIX/emulationstation-next/contents/es-core/src/InputConfig.cpp?ref=9b65ae08d35c3b1f68db85e7d22851efefef9cb0" -H "Accept: application/vnd.github.raw"`) and confirm the input names it accepts. Write one `<inputConfig type="keyboard" deviceName="Keyboard" deviceGUID="-1">` under `<inputList>` with SDL keycodes: up `1073741906`, down `1073741905`, left `1073741904`, right `1073741903`, a = Return `13`, b = Backspace `8`, start = Space `32`, select = Tab `9`, pageup = Page Up `1073741899`, pagedown = Page Down `1073741902`, each as `<input name="<name>" type="key" id="<code>" value="1" />`. Use the shoulder names the source accepts if they differ from `pageup`/`pagedown`.
- [x] **Step 3: `es_settings.cfg`.** Open `es-core/src/Settings.cpp` at the pinned commit (same `gh api` form, path `es-core/src/Settings.cpp`) and copy the root element and value element shape it writes. Set `ThemeSet` to `arc-stones` and `CollectionSystemsCustom` to the 26 collection names, comma-separated: `artoffighting,asterix,beatemup,bootlegs,capcomvssnk,contra,darkstalkers,earthwormjim,fatalfury,finalfight,jojo,kof,marvelvscapcom,megamanx,metalslug,metroid,pokemon,powerinstinct,romhacks,samuraishodown,sonic,streetfighter,streetsofrage,supermario,tmnt,zelda`.
- [x] **Step 4: `games.txt`.** Format `system|file|title|collection`, `#` lines are comments, an empty fourth field means no collection. Exactly these lines:

```text
# system|file|title|collection
arcade|sf2.zip|Street Fighter II|streetfighter
arcade|sfa3.zip|Street Fighter Alpha 3|streetfighter
arcade|kof98.zip|The King of Fighters '98|kof
arcade|dstlk.zip|Darkstalkers|darkstalkers
arcade|ffight.zip|Final Fight|finalfight
arcade|jojo.zip|JoJo's Bizarre Adventure|jojo
arcade|mvsc.zip|Marvel vs. Capcom|marvelvscapcom
arcade|pwrinst2.zip|Power Instinct 2|powerinstinct
arcade|sfiii3an.zip|Street Fighter III 3rd Strike (hack)|romhacks
arcade|tmnt.zip|Teenage Mutant Ninja Turtles|tmnt
arcade|cvs2.zip|Capcom vs. SNK 2|capcomvssnk
arcade|ddragon.zip|Double Dragon|beatemup
arcade|sf2koryu.zip|Street Fighter II Koryu|bootlegs
arcade|pacman.zip|Pac-Man|
neogeo|mslug.zip|Metal Slug|metalslug
neogeo|aof.zip|Art of Fighting|artoffighting
neogeo|fatfury1.zip|Fatal Fury|fatalfury
neogeo|samsho.zip|Samurai Shodown|samuraishodown
snes|Contra III The Alien Wars.sfc|Contra III: The Alien Wars|contra
snes|Mega Man X.sfc|Mega Man X|megamanx
snes|Super Metroid.sfc|Super Metroid|metroid
snes|Super Mario World.sfc|Super Mario World|supermario
snes|Earthworm Jim.sfc|Earthworm Jim|earthwormjim
snes|Asterix.sfc|Asterix|asterix
snes|The Legend of Zelda A Link to the Past.sfc|The Legend of Zelda: A Link to the Past|zelda
megadrive|Sonic the Hedgehog.md|Sonic the Hedgehog|sonic
megadrive|Sonic and Knuckles.md|Sonic & Knuckles|sonic
megadrive|Streets of Rage 2.md|Streets of Rage 2|streetsofrage
nes|Contra.nes|Contra|contra
nes|Super Mario Bros.nes|Super Mario Bros.|supermario
gb|Tetris.gb|Tetris|
gba|Pokemon Emerald.gba|Pokemon Emerald|pokemon
psx|Mega Man X4.bin|Mega Man X4|megamanx
```

- [x] **Step 5: Commit.** `git add dev/fixtures`, then `git commit -m "feat: add EmulationStation fixtures for the theme preview"`.

Covered by: Task 3's `dev/tests/seed-test.sh` (titles, 26 collections) and User Testing Guide step 6 (keyboard).

### Task 2: Pinned image and the GLES2 spike

**Kind:** peripheral (build config)
**Breaking cases:** GLES2 under Mesa's software renderer through Xephyr (targets a black window or a context error); an `ES_COMMIT` that does not exist upstream (targets a build that silently uses `master`)

**Files:**
- Create: `dev/rocknix.env`
- Create: `dev/Dockerfile`
- Modify: `.gitignore`
- Modify: `/storage/development/lioneil/arc-stones-es-theme-retropie/docs/dev/in-progress/DEV-0002/DEV-0002-spec-rocknix-theme-preview-in-docker.md` (Amendments)

- [x] **Step 1: `dev/rocknix.env`.** Exactly:

```sh
# Rocknix build on the ARC-S this preview matches: 20260405 nightly, build 3f19a95 (next).
# ES_COMMIT is PKG_VERSION in projects/ROCKNIX/packages/ui/emulationstation/package.mk at that build.
ROCKNIX_BUILD="20260405 nightly 3f19a95"
ES_COMMIT=9b65ae08d35c3b1f68db85e7d22851efefef9cb0
ES_RENDERER=GLES2
```

- [x] **Step 2: `.gitignore`.** Append `/dev/.state/`, `/dev/library/` and `/dev/shots/`, one per line, keeping the existing lines.
- [x] **Step 3: `dev/Dockerfile`.** Both stages `FROM debian:bookworm`. Build arguments `ES_COMMIT` and `ES_RENDERER` (default `GLES2`).
  - Build stage: install `build-essential cmake git ca-certificates pkg-config libsdl2-dev libsdl2-mixer-dev libfreeimage-dev libfreetype6-dev libcurl4-openssl-dev rapidjson-dev libasound2-dev libgles2-mesa-dev libegl1-mesa-dev libgl1-mesa-dev libboost-all-dev libvlc-dev libvlccore-dev libpugixml-dev gettext`; `git clone --branch master https://github.com/ROCKNIX/emulationstation-next /src`; `git -C /src checkout "$ES_COMMIT"` (fails the build for an unknown commit); `git -C /src submodule update --init --recursive`; configure with `cmake -S /src -B /build -DCMAKE_BUILD_TYPE=Release -DROCKNIX=1 -D${ES_RENDERER}=1 -DDISABLE_KODI=1 -DENABLE_FILEMANAGER=0 -DCEC=0 -DUSE_SYSTEM_PUGIXML=1` and build with `cmake --build /build -j"$(nproc)"`. Find where the binary lands (`/src/emulationstation` for in-tree output); the ES README builds in-tree, so use `cmake -S /src -B /src` if the out-of-tree build does not place the binary predictably.
  - Runtime stage: install `libsdl2-2.0-0 libsdl2-mixer-2.0-0 libfreeimage3 libfreetype6 libcurl4 libasound2 libgl1-mesa-dri libegl1 libgles2 libgl1 libvlc5 vlc-plugin-base libpugixml1v5 libboost-filesystem1.74.0 libboost-locale1.74.0 imagemagick libxml2-utils tini fonts-dejavu-core`, plus any other `libboost-*` the binary needs (`ldd /opt/es/emulationstation` inside the image must report no `not found`). Copy the binary to `/opt/es/emulationstation` and `/src/resources` to `/opt/es/resources`. `RUN chmod 1777 /var/log` so the non-root user can write `/var/log/es_log.txt`. `ENV LIBGL_ALWAYS_SOFTWARE=1`. `ENTRYPOINT ["/usr/bin/tini", "--", "/opt/preview/entrypoint.sh"]`.
- [x] **Step 4: Build.** `docker build -f dev/Dockerfile --build-arg ES_COMMIT=9b65ae08d35c3b1f68db85e7d22851efefef9cb0 --build-arg ES_RENDERER=GLES2 -t arc-stones-preview:9b65ae0 dev`. Expect success. Then `docker run --rm --entrypoint ldd arc-stones-preview:9b65ae0 /opt/es/emulationstation` and confirm no `not found` line.
- [x] **Step 5: Spike: show the carousel.** Make a scratch state under the ignored folder: create `dev/.state/.config/emulationstation/`, copy the three `.cfg` files from `dev/fixtures/` into it, and create one empty file `dev/.state/roms/snes/Super Metroid.sfc`. Start `Xephyr :19 -screen 640x480 -title "Arc Stones spike" -no-host-grab` in the background. Run `docker run --rm --user 1000:1000 -e DISPLAY=:19 -e HOME=/storage -v /tmp/.X11-unix/X19:/tmp/.X11-unix/X19 -v /storage/development/lioneil/arc-stones-es-theme-retropie/dev/.state:/storage -v /storage/development/lioneil/arc-stones-es-theme-retropie:/storage/.config/emulationstation/themes/arc-stones:ro --entrypoint /opt/es/emulationstation arc-stones-preview:9b65ae0 --windowed --resolution 640 480 --no-splash` (use `id -u` and `id -g` for the user if not 1000). Expect the Arc Stones system carousel in the Xephyr window. Capture it: `docker run --rm --user 1000:1000 -e DISPLAY=:19 -v /tmp/.X11-unix/X19:/tmp/.X11-unix/X19 -v /storage/development/lioneil/arc-stones-es-theme-retropie/dev/.state:/out --entrypoint import arc-stones-preview:9b65ae0 -window root /out/spike.png`, then open `dev/.state/spike.png` and confirm the carousel shows. Stop the container and kill the Xephyr process. Delete `dev/.state`.
- [x] **Step 6: If step 5 shows a black window or a GL or EGL context error.** Retry once with `-e SDL_VIDEO_X11_FORCE_EGL=1`. If it still fails, set `ES_RENDERER=GL` in `dev/rocknix.env` (the Dockerfile then passes `-DGL=1`), rebuild with `--build-arg ES_RENDERER=GL`, repeat step 5, and add to the spec's `## Amendments`: "The preview renders with ES's desktop GL renderer: GLES2 through Mesa's software renderer could not get a context in Xephyr (<the log line>). The device renders with GLES2, so renderer-specific defects can still differ." If GLES2 worked, add only: "Scripts in `dev/` are mounted read-only at `/opt/preview` at run time instead of copied into the image, so script edits need no rebuild."
- [x] **Step 7: Commit.** `git add dev/rocknix.env dev/Dockerfile .gitignore`, then `git commit -m "feat: build Rocknix EmulationStation in a preview image"`.

Covered by: step 5 (spike screenshot) and User Testing Guide steps 2 and 3.

### Task 3: Seed script

**Kind:** core (generates the gamelists and collections every view reads)
**Breaking cases:** a second run must change no file (reused state, targets duplicated gamelist entries); titles `Sonic & Knuckles` and `JoJo's Bizarre Adventure` must produce valid XML (non-plain input, targets unescaped output)

**Files:**
- Create: `dev/seed.sh`
- Create: `dev/tests/seed-test.sh`

**Interfaces:**
- Produces: `dev/seed.sh`, no arguments. Environment: `STORAGE` (default `/storage`), `FIXTURES` (default `/opt/preview/fixtures`). Exit 0 on success.
- Writes, under `$STORAGE`: `.config/emulationstation/{es_systems.cfg,es_input.cfg,es_settings.cfg}` (only when `es_settings.cfg` is absent), symlink `.emulationstation -> .config/emulationstation`, folder `.config/system/configs/`, and when `$STORAGE/roms` has no files: `roms/<system>/<file>` (empty), `roms/<system>/media/covers/<base>.png` (300x400), `roms/<system>/media/images/<base>.png` (640x480), `roms/<system>/media/marquees/<base>.png` (600x200), `roms/<system>/gamelist.xml`, `.config/emulationstation/collections/custom-<collection>.cfg`. `<base>` is the file name without its extension.

- [x] **Step 1: Write `dev/tests/seed-test.sh`** and a stub `dev/seed.sh` that only `exit 0`. The test runs seed into `STORAGE=$(mktemp -d)` with `FIXTURES=/opt/preview/fixtures` and asserts, printing `FAIL: <what>` and exiting 1 on the first failure, `PASS` at the end:
  1. `ls $STORAGE/.config/emulationstation/collections/custom-*.cfg` counts 26 files, and every line of every file names an existing file under `$STORAGE/roms/`.
  2. `xmllint --noout` passes on every `$STORAGE/roms/*/gamelist.xml`, and `xmllint --xpath 'string(//game[path="./Sonic and Knuckles.md"]/name)' $STORAGE/roms/megadrive/gamelist.xml` prints `Sonic & Knuckles`.
  3. For `Super Metroid`: `identify -format %w %h` on the cover prints `300 400`, on the image `640 480`, on the marquee `600 200`.
  4. `$STORAGE/.emulationstation` is a symlink to `.config/emulationstation`, and `es_settings.cfg` contains `arc-stones`.
  5. Idempotence: touch a stamp file, run seed again, and `find $STORAGE -newer <stamp> -type f` prints nothing.
  6. Library mode: a fresh `STORAGE` with one file `roms/snes/Real Game.sfc` gets the three `.cfg` files but no `media/` folder, no `gamelist.xml` and no `collections/` folder from seed.
- [x] **Step 2: Run it, watch it fail.** `docker run --rm --user 1000:1000 -v /storage/development/lioneil/arc-stones-es-theme-retropie/dev:/opt/preview:ro --entrypoint /opt/preview/tests/seed-test.sh arc-stones-preview:9b65ae0` → `FAIL: expected 26 collection files, found 0`. Record the line as `Failure seen:`.
- [x] **Step 3: Implement `dev/seed.sh`.** Config copy and symlink as the interface says. Placeholder generation only when `find "$STORAGE/roms" -type f` finds nothing (a missing `roms` folder counts as empty). Read `games.txt` skipping blank and `#` lines, splitting on `|`. Per line: create the ROM file; create the three images with ImageMagick `convert -size WxH xc:'#1A1A1A' -fill '#C9A227' -gravity center -pointsize <n> caption:'<title>' ...` (any legible layout; the colours are the theme's dark background and Old Gold accent); collect a `<game>` entry with `<path>./<file></path>`, `<name>`, `<image>./media/images/<base>.png</image>`, `<thumbnail>./media/covers/<base>.png</thumbnail>`, `<marquee>./media/marquees/<base>.png</marquee>`; when the collection field is set, append `/storage/roms/<system>/<file>` to `custom-<collection>.cfg`. XML-escape titles (`&` → `&amp;`, `<` → `&lt;`, `>` → `&gt;`, `'` → `&apos;`, `"` → `&quot;`, with `&` replaced first). Write each `gamelist.xml` once, after all its games are collected, as `<?xml version="1.0"?>` then `<gameList>` and the entries. The collection paths always use `/storage/roms/...` because that is where the container mounts them, even when `STORAGE` points elsewhere for the test.

  Adjust assertion 1 accordingly: the test maps the `/storage/roms/` prefix in each collection line to `$STORAGE/roms/` before checking the file exists.
- [x] **Step 4: Run it, watch it pass.** Same `docker run` command as step 2 → `PASS`.
- [x] **Step 5: Commit.** `chmod +x dev/seed.sh dev/tests/seed-test.sh`, `git add dev/seed.sh dev/tests/seed-test.sh`, then `git commit -m "feat: generate placeholder games and collections for the preview"`.

### Task 4: Entrypoint

**Kind:** peripheral (process wiring)
**Breaking cases:** quitting ES twice in a row restarts it both times (sequence, targets a loop that runs once); closing Xephyr ends the loop (targets a container spinning on a dead display)

**Files:**
- Create: `dev/entrypoint.sh`

**Interfaces:**
- Consumes: `dev/seed.sh` (no arguments, `STORAGE=/storage`), environment `DISPLAY=:<N>`.
- Produces: container process; ES log lines on stdout.

- [x] **Step 1: Write `dev/entrypoint.sh`.** Run `/opt/preview/seed.sh`. Touch `/var/log/es_log.txt` and start `tail -n 0 -F /var/log/es_log.txt &`. Derive the socket path `/tmp/.X11-unix/X${DISPLAY#:}`. Loop: run `/opt/es/emulationstation --windowed --resolution 640 480 --no-splash --debug`; after it exits, `break` when the socket path no longer exists, else print `ES exited, restarting with the current theme files` and loop. After the loop, kill the `tail`.
- [x] **Step 2: Commit.** `chmod +x dev/entrypoint.sh`, `git add dev/entrypoint.sh`, then `git commit -m "feat: run EmulationStation in a restart loop with its log on stdout"`.

Covered by: User Testing Guide steps 3, 4 and 9.

### Task 5: `dev/preview` run and build

**Kind:** peripheral (CLI wiring)
**Breaking cases:** display `:10` already taken by another X server (targets a fixed display number); Ctrl+C during the run leaves no Xephyr and no container (targets a missing trap)

**Files:**
- Create: `dev/preview`

**Interfaces:**
- Consumes: `dev/rocknix.env` (`ES_COMMIT`, `ES_RENDERER`); image tag `arc-stones-preview:${ES_COMMIT:0:7}`; container entrypoint `/opt/preview/entrypoint.sh`.
- Produces: `dev/preview [build|shot [name]|reset]`; no argument runs the preview. Exit 1 with one line `preview: <cause>` on any failure.

- [x] **Step 1: Shared setup.** Resolve `REPO` as the parent of the script's own folder (`$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)`), source `$REPO/dev/rocknix.env`, set `IMAGE=arc-stones-preview:${ES_COMMIT:0:7}` and `NAME=arc-stones-preview`. A `die` function prints `preview: <message>` to stderr and exits 1.
- [x] **Step 2: Checks.** `command -v docker` else `die "docker not found; install Docker to use the preview"`; `command -v Xephyr` else `die "Xephyr not found; install the xserver-xephyr package"`; `docker info` with output discarded, else `die "cannot reach the Docker daemon as $(id -un); start Docker or add yourself to the docker group"`.
- [x] **Step 3: `build`.** `docker build -f "$REPO/dev/Dockerfile" --build-arg ES_COMMIT="$ES_COMMIT" --build-arg ES_RENDERER="$ES_RENDERER" -t "$IMAGE" "$REPO/dev"`; on failure `die "image build failed; the Docker output above names the step"`. The run command calls this when `docker image inspect "$IMAGE"` fails.
- [x] **Step 4: Run.** Refuse with `die "a preview is already running; stop it first"` when `docker ps -q -f name=^arc-stones-preview$` prints an id. Pick the first `N` from 10 to 99 with no `/tmp/.X11-unix/X$N` and no `/tmp/.X$N-lock`. Start `Xephyr :$N -screen 640x480 -title "Arc Stones preview" -no-host-grab` in the background, keep its PID, and wait up to 5 seconds (0.1 s polls) for `/tmp/.X11-unix/X$N`, else kill it and `die "Xephyr did not start on :$N"`. Create `dev/.state` and `dev/shots`. Write `$N` to `dev/.state/display` for `shot`. Set `trap cleanup EXIT INT TERM`, where `cleanup` runs `docker stop -t 2 arc-stones-preview` (errors ignored), kills Xephyr and the watcher, and removes `dev/.state/display`. Start the watcher in the background: poll `kill -0 <Xephyr PID>` every second and `docker stop -t 2 arc-stones-preview` when it fails (this covers closing the window). Run the container in the foreground: `docker run --rm --name arc-stones-preview` plus `-it` only when stdin is a terminal (`[ -t 0 ]`), `--user "$(id -u):$(id -g)"`, `-e DISPLAY=:$N -e HOME=/storage`, and mounts `/tmp/.X11-unix/X$N:/tmp/.X11-unix/X$N`, `$REPO/dev:/opt/preview:ro`, `$REPO:/storage/.config/emulationstation/themes/arc-stones:ro`, `$REPO/dev/.state:/storage`, `$REPO/dev/shots:/shots`, and when `$REPO/dev/library/roms` is a folder `$REPO/dev/library/roms:/storage/roms`, and when `$REPO/dev/library/collections` is a folder `$REPO/dev/library/collections:/storage/.config/emulationstation/collections`. Mount order matters: `/storage` before the paths nested in it.
- [x] **Step 5: Unknown command.** Any other first argument prints `usage: dev/preview [build | shot [name] | reset]` and exits 1. `shot` and `reset` are added in Phase 2; until then they fall into this branch.
- [x] **Step 6: Commit.** `chmod +x dev/preview`, `git add dev/preview`, then `git commit -m "feat: add dev/preview to open the theme in a Xephyr window"`.

Covered by: Phase 1 Manual and User Testing Guide steps 1 to 4.

### Testing

- [x] **Unit** · `dev/tests/seed-test.sh` run with `docker run --rm --user 1000:1000 -v /storage/development/lioneil/arc-stones-es-theme-retropie/dev:/opt/preview:ro --entrypoint /opt/preview/tests/seed-test.sh arc-stones-preview:9b65ae0` prints `PASS`.
- [x] **Feature** · N/A: no automated end-to-end harness; a shell script driving a real X window is covered by the Manual below.
- [x] **Verification** · Spec VP-1, VP-2, VP-4: tick only after each Verified when holds (use the `verification` skill). Verified 2026-12-09: seed test PASS; image tag 9b65ae0, rebuild 0.47 s, unknown commit fails at the fetch step; carousel at 640x480; terminal shows `theme XML: ... darkstalkers/theme.xml:12: parser error`; Ctrl+C and window close leave nothing running; 26 collections, snes Detailed shows the screenshot, Grid shows covers (Thumbnail) and marquees (Marquee).

##### Manual *(covers VP-1, VP-2, VP-4)*

1. From `/storage/development/lioneil/arc-stones-es-theme-retropie`, run `docker image rm arc-stones-preview:9b65ae0` (ignore "No such image"), then time `dev/preview build`. Expect success; `docker image ls arc-stones-preview` lists `9b65ae0`.
2. Run `dev/preview build` again. Expect it to finish in under 1 minute.
3. Temporarily set `ES_COMMIT=0000000000000000000000000000000000000000` in `dev/rocknix.env` and run `dev/preview build`. Expect exit 1 with `preview: image build failed` and the Docker output naming the `git checkout` step. Restore `ES_COMMIT=9b65ae08d35c3b1f68db85e7d22851efefef9cb0`.
4. Delete `dev/.state` if present. Run `dev/preview`. Expect a 640x480 window titled `Arc Stones preview` within 15 seconds showing the Arc Stones carousel, and the terminal printing ES log lines, including an error for `darkstalkers/theme.xml`.
5. In a second terminal, run `docker run --rm --user 1000:1000 -e DISPLAY=:<N from dev/.state/display> -v /tmp/.X11-unix/X<N>:/tmp/.X11-unix/X<N> -v /storage/development/lioneil/arc-stones-es-theme-retropie/dev/shots:/out --entrypoint import arc-stones-preview:9b65ae0 -window root /out/p1.png`, open `dev/shots/p1.png`, and confirm it is 640x480 with the carousel.
6. Expect `dev/.state/.config/emulationstation/collections/` to hold 26 non-empty `custom-*.cfg` files. In the window, press Right until a collection (for example Street Fighter) shows, press Return, and expect the placeholder games with their generated cover.
7. Press Ctrl+C in the first terminal. Expect `docker ps` to show no `arc-stones-preview` and `pgrep -a Xephyr` to show no process for that display.
8. Run `dev/preview` again and close the window with its close button. Expect the same clean state as step 7.
9. Cleanup: delete `dev/shots/p1.png`.

## Phase 2: Iterate, use a real library, capture, document

Adds the edit-and-restart loop proof, the real library mount, `shot`, `reset`, the release-archive exclusions and the `MAINTENANCE.md` section.

### Task 6: `shot` and `reset`

**Kind:** peripheral (CLI wiring)
**Breaking cases:** `shot` with a name containing a space (`dev/preview shot "grid view"`) writes `dev/shots/grid view.png` (targets unquoted paths); `reset` while the preview runs is refused (targets deleting state under a running container)

**Files:**
- Modify: `dev/preview`

**Interfaces:**
- Consumes: container name `arc-stones-preview`; `dev/.state/display` holding the display number; mount `dev/shots:/shots`.

- [x] **Step 1: `shot [name]`.** When `docker ps -q -f name=^arc-stones-preview$` prints nothing, `die "no preview is running; start one with dev/preview"`. Name defaults to `$(date +%Y%m%d-%H%M%S)`. Run `docker exec arc-stones-preview import -display ":$(cat dev/.state/display)" -window root "/shots/$name.png"`, then print `saved dev/shots/$name.png`.
- [x] **Step 2: `reset`.** When the container is running, `die "stop the preview before resetting"`. Otherwise `rm -rf "$REPO/dev/.state"` and print `cleared dev/.state`.
- [x] **Step 3: Commit.** `git add dev/preview`, then `git commit -m "feat: add shot and reset commands to dev/preview"`.

Covered by: Phase 2 Manual steps 6 to 9 and User Testing Guide steps 8 to 10.

### Task 7: Release archive exclusions

**Kind:** peripheral (repository config)
**Breaking cases:** N/A: a fixed list of paths, checked by listing the archive

**Files:**
- Modify: `.gitattributes`

- [x] **Step 1:** Keep the existing line `.diskette/sequence merge=diskette-sequence` and add, one per line: `dev/ export-ignore`, `docs/ export-ignore`, `.github/ export-ignore`, `.diskette/ export-ignore`, `MAINTENANCE.md export-ignore`, `.gitattributes export-ignore`, `.gitignore export-ignore`.
- [x] **Step 2: Commit.** `git add .gitattributes`, then `git commit -m "chore: keep development files out of release archives"`.

Covered by: Phase 2 Manual step 10.

### Task 8: `MAINTENANCE.md` Preview section

**Kind:** peripheral (docs)
**Breaking cases:** N/A: documentation, checked against the commands in Phase 2 Manual

**Files:**
- Modify: `MAINTENANCE.md` (new `## Preview` section after the `# Maintenance` heading, before `## Testing a change`)

- [x] **Step 1:** Write the section with: prerequisites (Docker with the user able to run it, Xephyr from the `xserver-xephyr` package, an X11 session); what the preview is (Rocknix EmulationStation at the commit in `dev/rocknix.env`, 640x480 window, theme mounted read-only from the working tree); each command in its own fenced `bash` block, run from the repo root: `dev/preview`, `dev/preview build`, `dev/preview shot`, `dev/preview shot <name>`, `dev/preview reset`; that F4 quits ES and the script restarts it with the current files, and Ctrl+C or closing the window stops everything; the keyboard table (arrows move, Return select, Backspace back, Space menu, Tab select button, Page Up and Page Down shoulders); the `dev/library/` layout (`dev/library/roms/<system>/` with `gamelist.xml` and media as on the device, optional `dev/library/collections/custom-<name>.cfg` with `/storage/roms/...` paths), copied from `/storage/roms` and `/storage/.config/emulationstation/collections` on the device; how to update the pin (read `PKG_VERSION` in `projects/ROCKNIX/packages/ui/emulationstation/package.mk` at the device's build commit on `ROCKNIX/distribution`, set `ES_COMMIT` and `ROCKNIX_BUILD` in `dev/rocknix.env`, run `dev/preview build`). Rename the existing `## Testing a change` heading to `## Testing on the device` and add one sentence under it that it is the smoke test after the preview. No dashes, no hard wraps.
- [x] **Step 2: Commit.** `git add MAINTENANCE.md`, then `git commit -m "docs: document the Rocknix theme preview"`.

Covered by: Phase 2 Manual step 11.

### Testing

- [x] **Unit** · `dev/tests/seed-test.sh` still prints `PASS` with the Phase 1 command.
- [x] **Feature** · N/A: no automated end-to-end harness; the Manual below drives the real window.
- [x] **Verification** · Spec VP-3, VP-5, VP-6, VP-7, VP-8, VP-9: tick only after each Verified when holds (use the `verification` skill). Verified 2026-12-09: F4 restart in 1 to 2 s with the edited colour shown; library replaced placeholders; accent persisted and reset restored Old Gold; named and timestamped shots 640x480, refused when stopped; three fault cases exit 1 with one-line causes and nothing left running; `git status -- dev .gitignore .gitattributes` empty and the archive holds no development files.

##### Manual *(covers VP-3, VP-5, VP-6, VP-7, VP-8, VP-9)*

1. From `/storage/development/lioneil/arc-stones-es-theme-retropie`, run `dev/preview reset`, then `dev/preview`. Expect the carousel with no controller mapping screen.
2. In a second terminal: `dev/preview shot before`.
3. In `settings/colorsets/oldgold.xml`, change the accent value to `FF00FF` (note the original). Focus the window, press F4. Expect ES back in the same window within 10 seconds. Run `dev/preview shot after`; expect `dev/shots/after.png` to differ from `before.png` in the accent colour. Restore the original value.
4. Press Space, open UI Settings > Theme Configuration, set Accent Color to Red, back out. Press Ctrl+C in the first terminal, run `dev/preview` again, expect the red accent.
5. Run `dev/preview shot "grid view"`; expect `dev/shots/grid view.png`, 640x480.
6. Run `dev/preview reset` while the preview runs; expect exit 1 with `preview: stop the preview before resetting`.
7. Press Ctrl+C. Run `dev/preview shot`; expect exit 1 with `preview: no preview is running; start one with dev/preview`.
8. Run `dev/preview reset`, then `dev/preview`; expect the Old Gold accent again. Press Ctrl+C.
9. Make `dev/library/roms/snes/` holding one empty file `My Real Game.sfc` and a `gamelist.xml` naming it with `<name>My Real Game</name>`; run `dev/preview reset`, then `dev/preview`; expect the snes gamelist to show only `My Real Game` and no placeholder title in any system. Press Ctrl+C, delete `dev/library`.
10. Write a helper script in `/tmp/claude-1000/s/806869499843/scratchpad/` that fills a folder `fakebin-nodocker` with symlinks to every program in `/usr/bin` except `docker`, and a folder `fakebin-noxephyr` the same way except `Xephyr`. Run `PATH=/tmp/claude-1000/s/806869499843/scratchpad/fakebin-nodocker dev/preview`; expect exit 1 with `preview: docker not found; install Docker to use the preview`. Run `PATH=/tmp/claude-1000/s/806869499843/scratchpad/fakebin-noxephyr dev/preview`; expect exit 1 with `preview: Xephyr not found; install the xserver-xephyr package`. Run `DOCKER_HOST=unix:///nonexistent.sock dev/preview`; expect exit 1 naming the Docker daemon. Delete both fakebin folders. After each, `docker ps` shows no `arc-stones-preview` and `pgrep -a Xephyr` shows none started.
11. Commit-level checks: `git status --porcelain -- dev .gitignore .gitattributes` prints nothing; `git archive HEAD` listed with `git archive --format=tar HEAD -o /tmp/claude-1000/s/806869499843/scratchpad/archive.tar` then `tar -tf /tmp/claude-1000/s/806869499843/scratchpad/archive.tar` shows no `dev/`, `docs/`, `.github/`, `.diskette/` entry and no `MAINTENANCE.md`; `MAINTENANCE.md` has a `## Preview` section with every command, the keyboard table, the `dev/library/` layout and the pin update steps.
12. Cleanup: delete `dev/shots/before.png`, `dev/shots/after.png`, `dev/shots/grid view.png`; run `dev/preview reset`.

## User Testing Guide

*Rehearsed 2026-12-09: driven once, 5 steps corrected and re-driven (Walkthrough 3, 4, 5, 6, 7 and 9 reworded; step 4 reworded twice).*
*Needs you: nothing beyond an X11 desktop session with Docker usable as your user. Clicking the title bar for keyboard focus (step 4) was not agent-driven.*

### Setup

1. The image `arc-stones-preview:9b65ae0` is already built. To rebuild it yourself, run this from `/storage/development/lioneil/arc-stones-es-theme-retropie`:

```bash
dev/preview build
```

2. Make sure you are on the desktop, since the preview opens a window there.

### Walkthrough *(covers VP-2, VP-3, VP-4, VP-5, VP-6, VP-7)*

1. From `/storage/development/lioneil/arc-stones-es-theme-retropie`, start clean:

```bash
dev/preview reset
```

2. Start the preview:

```bash
dev/preview
```

3. Expect a 640x480 window titled `Arc Stones preview` with the Arc Stones system carousel within 15 seconds, and ES log lines streaming in the terminal. Scroll the terminal to the first lines of the run: they start with `theme XML:` and name `darkstalkers/theme.xml` while that file is still broken.
4. Click the window's title bar so it has the keyboard (a click inside the window opens the highlighted system). Press Right until the Street Fighter logo is centred (it comes right after Sonic), press Return, and expect `Street Fighter II` and `Street Fighter Alpha 3` with generated covers.
5. Press Backspace, then Left once to reach Sonic, press Return, and expect `Sonic & Knuckles` listed with its ampersand.
6. Press Backspace to return to the carousel, then press Space to open the menu. No controller mapping screen should have appeared at any point.
7. In User Interface Settings > Theme Configuration, set Accent Color to Red, then press Backspace three times to return to the carousel.
8. In a second terminal, from the same folder, save a screenshot:

```bash
dev/preview shot red-accent
```

9. Open `dev/shots/red-accent.png` and expect a 640x480 image where the small game count caption under the system logo (for example `2 GAMES`) is now red.
10. In the repo, change any colour in `settings/colorsets/red.xml`, focus the window and press F4. Expect ES to come back in the same window within 10 seconds with the new colour. Undo the edit.
11. Press Ctrl+C in the first terminal. Start `dev/preview` again and expect the red accent still set.
12. Close the window with its close button and expect the terminal to return to the prompt.

### Cleanup

1. From `/storage/development/lioneil/arc-stones-es-theme-retropie`, clear the preview state:

```bash
dev/preview reset
```

2. Delete `dev/shots/red-accent.png`.
