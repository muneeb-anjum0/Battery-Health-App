Battery Health App v6 (Windows)
===============================

WHAT'S NEW IN V6
----------------
- Replaced the overlapping fade/clip-path reveal on the 20-block pixel battery
  bar with a crisp, discrete one-bar-at-a-time step animation (80ms per block,
  full width and full opacity, zero overlap, zero vertical motion).
- Unified filled and worn-out blocks onto the same --bi sequence so bars always
  appear strictly in order from 1 to 20.
- Fixed the white shimmer overlay sitting over blocks 1-5 during the initial
  charge-up; it stays hidden off-screen until the boot sequence finishes.
- Extended the boot animation window to 2200ms and synced the hero percentage
  count-up linearly to match the bar-by-bar progression.

PREVIOUS (V5)
-------------
- Made the 20-block pixel battery bar completely non-interactable:
  removed the .px-block:hover lift/brightness effect and disabled pointer
  events & text selection on both .pixel-battery-shell and .px-block.
- Removed upward animation on individual battery blocks (both filled and
  empty blocks): replaced the vertical scale/bounce in @keyframes pxBlockCharge
  and the upward tileIn fallback on unfilled blocks with a pure left-to-right
  clip-path reveal staggered via --bi.
- Kept the left-to-right shimmer light sweep across .pixel-battery-shell::after.

PREVIOUS (V4)
-------------
- Inverted font pairing to match your preference:
  * Crisp, clean Inter (bold tabular numbers) on ALL main card numeric readouts
    (hero 100%, Last Charge, Typical Runtime, Charge Cycles, Wear %, tank Wh,
    energy chips, and chart axis ticks) so 5 never looks like S and 0 never looks like O
  * Readable Pixelify Sans across headings, labels, buttons, badges, card titles,
    accordion headers, unit words ("lost" / "worn"), and text readouts — replacing
    Silkscreen so C never looks like O and bumping small labels to 11px-12px
  * IBM Plex Mono kept on body descriptions and table data for easy scanning
- Full hardware boot & mechanical card animation system:
  * Top scanline sweep, topbar drop-in, and staggered brutalist card stamp-in
  * Animated number count-ups for hero score, charge %, runtime, cycles, and wear
  * Sequential left-to-right 20-block battery charge-up + subtle shimmer sweep
  * Tactile card hover lifts (battery blocks are static/non-interactable in v5)
  * Smooth CSS Grid open/close accordion drawers with morphing + / - square icon
  * Self-drawing SVG line charts, rising bar charts, popping markers, tank bar fill,
    staggered spec/energy tiles, and row slide-ins on table tab switches
  * Staggered Expand All / Collapse All cascade
  * Fully respects reduced-motion preferences and prints cleanly with zero glitches

HOW TO USE
----------
1. Extract this entire ZIP folder somewhere convenient (e.g., Desktop or Documents).
   Do NOT run BatteryHealth.bat from inside the ZIP preview window.
2. Double-click BatteryHealth.bat.
   - Silently generates a fresh Windows report via powercfg /batteryreport
   - Bundles it locally into data\battery-data.js (no CORS issues)
   - Automatically opens BatteryHealth.html in your default web browser
3. Repeat anytime you want fresh stats!

FILES
-----
- BatteryHealth.bat              Main launcher (double-click this)
- BatteryHealth.html             Interactive animated dashboard (Pixelify UI + Inter numbers)
- scripts\generate-report.ps1   Hidden background PowerShell runner
- data\battery-report.html      Raw Windows report (auto-created on run)
- data\battery-data.js          Local JS bundle of the raw report (auto-created)

NOTE ON FONTS
-------------
Inter, Pixelify Sans, and IBM Plex Mono load from Google Fonts when online,
and automatically fall back to your system sans-serif and monospace fonts offline.
