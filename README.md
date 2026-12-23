# PixCell (Battery Health App)

Zero-install Windows battery health dashboard that silently runs `powercfg /batteryreport` and opens a local, offline pixelated HTML dashboard with wear stats, interactive charts, and collapsible logs.

## What's New in v6

* **Discrete step animation:** Replaced the overlapping fade/clip-path reveal on the 20-block pixel battery bar with a crisp, one-bar-at-a-time snap-on animation (`80ms` per block, full width and opacity, zero overlap, zero vertical motion).
* **Unified timeline:** Aligned filled and worn-out blocks onto the same `--bi` sequence so bars always appear strictly in order from `1` to `20`.
* **Shimmer fix:** Fixed the white shimmer overlay sitting over blocks `1–5` during the initial charge-up; it now stays hidden until the bar finishes filling.
* **Synced counter:** Extended the boot animation window to `2200ms` and synced the hero percentage count-up linearly to match the bar-by-bar progression.

### Earlier Highlights (v5)

* **Non-interactable battery bar:** Removed hover lift/brightness flash and added `pointer-events: none` and `user-select: none` on both the shell and individual blocks.
* **Zero-bounce reveal:** Removed vertical scale/bounce motion from the battery bar reveal while keeping the continuous left-to-right `batteryShimmer` light sweep.

## Files in This Repository

* `BatteryHealth.bat` — Double-click launcher (runs silently in the background).
* `scripts/generate-report.ps1` — Calls Windows `powercfg /batteryreport`, writes `data/battery-report.html` and `battery-data.js`, and opens the dashboard in your default browser.
* `BatteryHealth.html` — Single-file offline dashboard (HTML + CSS + JS).
* `data/battery-report.html` — Created/overwritten locally each time you run `BatteryHealth.bat`.
* `battery-data.js` — Created/overwritten locally each time you run `BatteryHealth.bat`.

## How It Works

1. Double-click `BatteryHealth.bat`.
2. PowerShell runs `powercfg /batteryreport` to a temporary file, then moves it to `data/battery-report.html` (overwriting the previous snapshot).
3. The script wraps the latest report and a `generatedAt` timestamp into `battery-data.js` and opens `BatteryHealth.html`.
4. Windows includes your historical logs inside each new report, so overwriting the file still keeps capacity and usage history up to date.

## Drag-and-Drop / Other Laptops

You can drag and drop any saved Windows `battery-report.html` directly onto the `BatteryHealth.html` window (or click **Open HTML Report**) to inspect it locally in your browser. Nothing is uploaded anywhere; zero external CDNs are required.

## Requirements

* Windows 10 or Windows 11 laptop (with a battery supported by `powercfg`)
* PowerShell 5.1+ (built into Windows)
* Any modern browser (Edge, Chrome, Firefox, Brave)