# Maintenance

## Preview

The preview runs the Rocknix build of EmulationStation, the same one the ARC-S runs, in a 640x480 window on a Linux desktop. The theme is mounted read-only from your working tree, so every edit is visible after an EmulationStation restart. Nothing is installed on the system beyond the prerequisites below.

Prerequisites:

- Docker, with your user able to run it (`docker info` works without `sudo`).
- Xephyr, from the `xserver-xephyr` package.
- An X11 session.

The build is pinned in `dev/rocknix.env`: `ES_COMMIT` is the EmulationStation commit and `ROCKNIX_BUILD` names the Rocknix build it came from. EmulationStation's log streams to the terminal, including theme parse errors and missing-file warnings. Before each EmulationStation start, every theme XML file is also checked and any parse error is printed with a `theme XML:` prefix.

From the repo root, open the preview. The first run builds the Docker image, which takes about 10 to 20 minutes.

```bash
dev/preview
```

Build or rebuild the image without opening a window. A change to `dev/Dockerfile` or `ES_RENDERER` needs this command to take effect:

```bash
dev/preview build
```

While a preview is running, save a screenshot of the window to `dev/shots/` (named by date and time):

```bash
dev/preview shot
```

Or give it a name, which saves `dev/shots/<name>.png`:

```bash
dev/preview shot <name>
```

Clear the saved EmulationStation state in `dev/.state` (settings, caches and the sample library), after stopping the preview:

```bash
dev/preview reset
```

F4, or quitting from the EmulationStation menu, makes EmulationStation exit. The preview restarts it in the same window with the current theme files. Ctrl+C in the terminal or closing the window stops everything.

Keyboard map:

| Key | Button |
| --- | --- |
| Arrow keys | Move |
| Return | A (select) |
| Backspace | B (back) |
| Space | Start (menu) |
| Tab | Select |
| Page Up and Page Down | Shoulder buttons |

`dev/.state` holds the state, `dev/shots` holds the screenshots and `dev/library` holds an optional real library. All three are gitignored.

### Using your own library

By default the preview seeds a small sample library. To see your own games, copy the folders from the device into `dev/library/`:

- `dev/library/roms/<system>/` holds each system's `gamelist.xml` and media exactly as on the device, copied from `/storage/roms`.
- `dev/library/collections/` holds your custom collection files, such as `custom-<name>.cfg`, copied from `/storage/.config/emulationstation/collections`. Their paths stay as `/storage/roms/...`, which is where the preview mounts `dev/library/roms`.
- `dev/library/es_systems.cfg` is the device's system list, so systems beyond the eight sample ones appear. Rocknix reads `/storage/.config/emulationstation/es_systems_custom.cfg`, then `/storage/.config/emulationstation/es_systems.cfg`, then `/etc/emulationstation/es_systems.cfg` (a link to the system copy), so copy the system list from `/usr/config/emulationstation/es_systems.cfg` on the device (the `/etc` link points into the build tree and is dangling on a running device): `scp rocknix:/usr/config/emulationstation/es_systems.cfg dev/library/`. When the file exists it is used in place of `dev/fixtures/es_systems.cfg`.

Each folder is mounted only when it exists. A mounted `roms` folder replaces the sample library, and a mounted `collections` folder replaces the sample collections. The system list is copied on the first run after a reset, so run `dev/preview reset` after adding, changing or removing anything in `dev/library`.

### Updating the pin

1. Read `PKG_VERSION` in `projects/ROCKNIX/packages/ui/emulationstation/package.mk` at the device's build commit on the `ROCKNIX/distribution` repository.
2. Set `ES_COMMIT` and `ROCKNIX_BUILD` in `dev/rocknix.env`.
3. Rebuild the image from the repo root:

```bash
dev/preview build
```

The current commit `9b65ae08d35c3b1f68db85e7d22851efefef9cb0` is not on any upstream branch, so the Dockerfile fetches it by hash. A future pin may be on `master` or may again need fetching by hash, and the build handles both.

## Testing on the device

The preview is the first check. This section is the smoke test on real hardware after it.

The theme is plain XML and image files, so testing means copying changed files to a device and reloading EmulationStation.

1. Enable SSH on the device (Rocknix: System Settings, Network Settings, Enable SSH) and add a host entry for it, named `rocknix` here, to `~/.ssh/config`.
2. From the repo root, copy the theme to the device. Rocknix keeps user themes in `/storage/.config/emulationstation/themes/`:

```bash
rsync -av --exclude .git --exclude dev --exclude docs --exclude .diskette ./ rocknix:/storage/.config/emulationstation/themes/arc-stones/
```

3. On the device, select Arc Stones under User Interface Settings, Theme Set, and restart EmulationStation after each change.
4. Check the system view, then each gamelist view (basic, detailed, video, grid).

The `retropie/`, `retroarch/` and `retrobat/` folders are system themes for those carousel entries, like any other system folder.

## Checks

Run both from the repo root.

```bash
find . -name '*.xml' -not -path './.git/*' -print0 | xargs -0 -n1 xmllint --noout
```

```bash
python3 dev/check-paths.py
```

The first command prints nothing when every XML file is well-formed. The second reports every file referenced from the XML that is missing on disk and exits non-zero if any are. XML under `dev/` and `docs/` is not checked. Paths that contain an unresolved `${...}` variable are listed as skipped and do not fail the check.

The preview's seed script has its own test. Run it from the repo root:

```bash
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD/dev:/opt/preview:ro" --entrypoint /opt/preview/tests/seed-test.sh arc-stones-preview:9b65ae0
```

It prints `PASS` when every check holds.

## Monthly upkeep

- Run the checks above on the default branch.
- Check the EmulationStation and ES-DE release notes and theme documentation for changes to the theme format, then test the theme on a current image.

## Releasing

The first release is still outstanding. Start at `v0.1.0`, or `v1.0.0` once the theme is stable.

1. Pick the next semantic version and tag it `vX.Y.Z`, then push the tag.
2. Build the zip: `git archive --format=zip --prefix=arc-stones/ -o arc-stones-vX.Y.Z.zip vX.Y.Z`
3. Create the release with the zip attached and screenshots from `assets/screenshots/` in the notes: `gh release create vX.Y.Z arc-stones-vX.Y.Z.zip --title vX.Y.Z --notes-file notes.md`
