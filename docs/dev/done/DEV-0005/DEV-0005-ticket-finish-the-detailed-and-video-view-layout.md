---
title: Finish the Detailed and Video view layout
type: feature
priority: Medium
reporter: john-dionisio1
created: 2026-12-09T17:00:00+08:00
updated: 2026-12-09T21:01:56+08:00
resolved: 2026-12-09T21:01:56+08:00
---

### Goal

**As an ARC-S owner who prefers a list to a grid**, _I want a finished Detailed view (and the Video view built on it)_, **so that** _I can browse a system as a list and still see each game's art and details_.

### Need / Pain / Gain

The Detailed layout (`detailed.xml`) is unfinished. The selected game's image is drawn in the right half from the very top (`detailed.xml:41-46`, `pos 0.775 0`, `maxSize 0.55 1`), so it runs over the centred system logo and the clock. The layout has no description field, and it hides every metadata field (`detailed.xml:48-72`), so Game Metadata On shows nothing extra. The Video view uses the same layout, so it has the same faults. The README says the Detailed, Video and Basic layouts are still being finished and shows no screenshot of them.

### Business Value

Two of EmulationStation's four view styles become usable, and the README can show them.

### Out of Scope

- The Basic view (DEV-0006).
- The Grid view, which is finished.

### Additional information

- Source: chat on 2026-12-09, after the README screenshots showed the overlap ("Detailed View and Basic View are unfinished. We should file tickets").
- Design: N/A yet. Two options were raised: start the image below the header, or move the logo over the list in this view.
- Related: DEV-0001 (first release), DEV-0006 (Basic view). Reference screenshot: `gamelist-detailed.png` in commit 0d82a5f.
- Open questions: which of the two layout options, which metadata to show (description, year, genre, players), and whether Video should differ from Detailed.
