---
title: Overhaul and first release
type: feature
priority: High
size: L
created: 2026-10-27T18:30:37+08:00
updated: 2026-12-09T15:40:00+08:00
---

Clean up the Arc Stones theme, document it, make the repo public and ship its first release. Repo: https://github.com/lioneil/arc-stones-es-theme

### Need / Pain / Gain

Arc Stones has been in development since at least April 2025 for the Anbernic RG ARC-S running Rocknix, yet it has never been tagged or released, so nobody else can install it.

### Business Value

The first public release of a finished theme, installable by any Rocknix (or Batocera-family EmulationStation) user with a 4:3 screen.

### User Story

As an ARC-S owner running Rocknix, I want a released Arc Stones theme with install instructions, so that I can install it without cloning the repo.

### Acceptance Criteria

1. [ ] **Given** the repo, **when** the XML check and `python3 dev/check-paths.py` run, **then** both pass (DEV-0004).
2. [x] The README covers Rocknix install steps, the theme options, the supported collections, screenshots, and credits for third-party art and fonts; RetroPie users are pointed to Obsidian.
3. [x] A `LICENSE` file exists: CC BY-NC-SA 4.0, with notes on trademarks and fonts.
4. [x] The default carousel shows colour artwork (DEV-0003).
5. [ ] The repo is public.
6. [ ] `v1.0.0` (or `v0.1.0`) is tagged with a GitHub release whose zip, built with `git archive`, installs and renders on the ARC-S.

### Out of Scope

- A redesign of the theme's look.
- RetroPie support: the sister theme Obsidian covers it.
- A CI workflow, dropped for now; the checks run locally.

### Additional Information

- Development preview: DEV-0002. Artwork carousel: DEV-0003. Release blockers: DEV-0004. Detailed and Video views: DEV-0005. Basic view: DEV-0006.
- Grid view caption: when a game has no year, the year and genre fields under the selected title overlap ("UnknownUnknown"), because "Unknown" is wider than the space left for a year.
- Should-fix items from the public-readiness review (not blocking): oversized images, unused files, missing shebangs, and credits for bundled sounds, video and icons.
- Open questions: none.
