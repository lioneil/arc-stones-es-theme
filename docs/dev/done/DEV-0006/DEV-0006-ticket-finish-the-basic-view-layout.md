---
title: Finish the Basic view layout
type: feature
priority: Low
reporter: john-dionisio1
created: 2026-12-09T17:00:00+08:00
updated: 2026-12-09T19:19:11+08:00
resolved: 2026-12-09T19:19:11+08:00
---

### Goal

**As an ARC-S owner without scraped media**, _I want a finished Basic view_, **so that** _an unscraped system still looks deliberate when I browse it_.

### Need / Pain / Gain

The Basic layout (`basic.xml`) is unfinished: it shows the system's line drawing at 30% width on the left and a plain text list on the right. The owner marked it as unfinished on 2026-12-09, and the README says the Detailed, Video and Basic layouts are still being finished.

### Business Value

A complete fallback view for systems without scraped art.

### Out of Scope

- The Detailed and Video views (DEV-0005).
- The Grid view, which is finished.

### Additional information

- Source: chat on 2026-12-09 ("Detailed View and Basic View are unfinished. We should file tickets").
- Design: N/A yet.
- Related: DEV-0001 (first release), DEV-0005 (Detailed view). Reference screenshot: `gamelist-basic.png` in commit 0d82a5f.
- Open questions: what the finished Basic view should show beyond the line drawing and the list.
