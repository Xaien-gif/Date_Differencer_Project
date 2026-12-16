# RuleBook Folder/ROADMAP.md

# ROADMAP.md — Milestone Checklist

Work advances ONLY when a chat's "Done When" check passes.

## V1: Core Image Chronology Fixer (6 Chats) — \[100% COMPLETE]

* \[x] **Chat 1 — Zone 1 (Pure Dart Logic):** Sorter, calculator, collision resolver. **FROZEN.**
* \[x] **Chat 2 — Zone 2A (Kotlin Intake \& Resolution):** Share receiver + 3-tier resolver. **FROZEN.**
* \[x] **Chat 3 — Zone 2B (Kotlin Export \& EXIF Safety):** Exporter + ExifWriter. **FROZEN.**
* \[x] **Chat 4 — Zone 3A (Flutter Bridge \& Home):** Bridge client + Home screen. **FROZEN.**
* \[x] **Chat 5 — Zone 3B (Preview \& Audit UI):** Dry Run + Export Audit. **FROZEN.**
* \[x] **Chat 6 — V1 Device Lock:** Infinix Smart 8 batch tests passed. Backup tag **`v1-working`** saved. **FROZEN.**
* \[x] **V1 Polish:** Chat 8 Solid Explorer outside date fix + Audit Filename fix. Tag **`v1-complete`** saved.

## V2: Safe Upgrades — \[100% COMPLETE at tag `v2-complete`]

* \[ ] <b>~~V2.1:~~</b> <del>Full SAF Folder Browser (`ACTION\_OPEN\_DOCUMENT\_TREE`).</del> *(Moved \& completed in V3.3)*
* \[x] **V2.2:** Preserve GPS (On/Off) toggle + Custom typed timing numbers. **FROZEN.**
* \[x] **V2.3:** PNG \& Keep Original Format export options + JPG Quality slider (1–100, default 90). **FROZEN.**
* \[x] **V2.4:** Settings persistence across restarts + honest interrupted-batch notice + truthful audit summary. **FROZEN.**
* \[x] **V2.5:** Video support (lossless copy + MP4 `CreateDate` UTC box patcher + read-back). **FROZEN at `v2-complete`.**
* \[x] **V2.6:** Display limiters (Phase C) + preview card redesign (stem limiter + 2-col grid). **FROZEN.**

## V3: Pro Ingestion \& Preservation — \[100% COMPLETE at tag `v3-complete`]

* \[x] **V3.1 (Metadata Transparency \& Photo Details Preservation):** "Preserve photo details" toggle (default ON), smart EXIF anchoring, 3-section Raw Fields sheet. **FROZEN.**
* \[x] **V3.2 (Visual Micro-Thumbnails):** `64dp × 64dp` photo/video thumbnails (`<= 180px`) + video Play badge. **FROZEN.**
* \[x] **V3.3 (Inbound Full Folder Ingestion):** SAF `ACTION\_OPEN\_DOCUMENT\_TREE` top-level folder picker (`Add Folder`, 300-file cap). **FROZEN.**
* \[x] **V3.4 (Individual File Ingestion):** SAF `ACTION\_OPEN\_DOCUMENT` multi-file picker (`Add Files`, 300-file cap). **FROZEN at `v3-complete`.**

## V4: Modern UI Redesign \& Public Release

* \[x] **V4.1 (Home UI Redesign, 6-Folder Persistence \& Dry Run Polish):** **COMPLETE \& FROZEN.**

  * Clean AppBar (`Date Resolver` title only); top **Source Queue** card (`Waiting for shared images` vs. `X files selected`; side-by-side `Add Folder` and `Add Files` buttons).
  * Modern slider-based **Timing Rules** (`Step 1s–60s`, `Pause Off–5m`, `Gap Off–30m` + non-jumping solid-purple `Custom` pill + live badge, smooth local drag + `onChangeEnd` commit).
  * Modern slider-based **Display Limiters** (`Filename length 5 chars–Full name`, `Preview files 5 files–All files` + `Custom` + live badge, `onChangeEnd`).
  * Clean **Export Format** (`JPG | PNG | Original`, `Quality` `Min–Max` + descriptive quality badge) \& **File Destination** (`Saved inside Pictures/`, **max 6** folder presets persisted across force-close, no wasted rebuild while typing, blank folder name disables `Review Dry Run ▶` with `"Input folder name please"`), plus soft-purple `"Tap any card for raw fields"` hint pill and consistent `12dp` card spacing.
  * Pinned bottom **`Review Dry Run ▶`** CTA bar.
  * **Dry Run Preview Polish:** Centered soft-purple pill AppBar (`Dry Run Preview`) + tight outlined `DryRunHeaderCard` that scrolls smoothly with `PlanListView`.
  * **Custom App Icon:** Adaptive launcher icon (`#1B1238` background + custom artwork).
  * *Done when:* Verified on Infinix Smart 8—sliders track smoothly, 6 folder presets survive force-close, Dry Run summary card scrolls cleanly, and all tests pass.

## Future Roadmap — \[DEFERRED — Future Roadmap]

* \[ ] **V4.2 (Queue Selection \& Red Clear Action) \[DEFERRED — Future Roadmap]:**

  * Small circle selection checkbox per loaded preview card + top `Select all` circle + red trashcan **`Clear`** button (strictly removes items from app queue—never `"Delete"`, never touches originals on disk; recalculates `#1, #2...` timeline on remaining items).
* \[ ] **V4+ Bonus Backlog \[DEFERRED — Future Roadmap]:**

  * Dry Run Sequence Filmstrip + Reverse Order, Optional Chronological Filename Prefix, Session Dividers, Dark Mode.

