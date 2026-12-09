---
title: Artwork carousel replaces the lineart style
type: feature
priority: Medium
reporter: john-dionisio1
created: 2026-12-09T13:54:54+08:00
updated: 2026-12-09T17:27:55+08:00
resolved: 2026-12-09T17:27:55+08:00
---

### Goal

**As an ARC-S owner using Arc Stones**, _I want the system carousel to show each collection's colour artwork by default_, **so that** _the carousel looks finished out of the box and none of the shipped artwork goes unseen_.

### Need / Pain / Gain

The System Carousel Style option lists "Logos and Artwork", but `settings/carousel/artwork.xml` does not exist and the subset has no default. The "Logos and Lineart" style shows greyscale line art for collections, so the colour `artwork.png` files are never seen, and the colour images in `assets/artworks/` (Arcade and the auto collections) lose to the lineart SVG in the path order.

### Business Value

A first-release theme whose default carousel uses all of its shipped art, with one fewer half-built option.

### Out of Scope

- New artwork for the collections that only have a greyscale `lineart.png` (Ikemen Go, MUGEN, Power Instinct).
- Other theme options and the remaining public-readiness blockers.

### Additional information

- Source: chat request on 2026-12-09: "remove Logos and Lineart and just support Logos, and Logos and Artwork. Or make sure we don't lose any artworks." Ordinary systems keep the faint tinted SVG line drawing (user choice).
- Design: N/A, the look follows the existing lineart style's layout.
- Related: DEV-0001 (first release), DEV-0002 (the preview used to check this).
- Open questions: none.
