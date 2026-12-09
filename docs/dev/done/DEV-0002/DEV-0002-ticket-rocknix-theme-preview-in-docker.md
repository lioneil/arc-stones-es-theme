---
title: Rocknix theme preview in Docker
type: feature
priority: High
reporter: john-dionisio1
created: 2026-12-09T12:56:07+08:00
updated: 2026-12-09T17:27:55+08:00
resolved: 2026-12-09T17:27:55+08:00
---

### Goal

**As the theme developer**, _I want one command that opens Rocknix's EmulationStation with Arc Stones in a 640x480 window on my desktop_, **so that** _I can check theme changes without copying them to the ARC-S, which stays for smoke tests_.

### Need / Pain / Gain

Every theme change today means copying files to the Anbernic RG ARC-S and restarting EmulationStation on it. Defects such as the broken `darkstalkers/theme.xml` and the missing carousel file reach the device before anyone sees them. A local preview built from the same EmulationStation commit as the device catches them on the desktop in seconds.

### Business Value

Faster theme iteration and fewer broken releases, with the device kept for final smoke tests. The preview also produces the README screenshots the first release still lacks.

### Out of Scope

- Launching games or emulators from the preview.
- Frontends other than Rocknix's EmulationStation.
- Running the preview in CI.
- Installing anything on the host outside the repo: Docker and Xephyr are already present.

### Additional information

- Source: chat request on 2026-12-09.
- Design: approved in chat on 2026-12-09; written up in the ticket's spec.
- Device: Rocknix 20260405 nightly, build 3f19a95 (next), which builds `ROCKNIX/emulationstation-next` at `9b65ae08d35c3b1f68db85e7d22851efefef9cb0` with `-DROCKNIX=1 -DGLES2=1`.
- Related: DEV-0001 (first release; the preview supplies its screenshots and its `.gitattributes` export rules).
- Open questions: none.
