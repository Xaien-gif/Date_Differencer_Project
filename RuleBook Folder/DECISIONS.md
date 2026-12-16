# RuleBook Folder/DECISIONS.md
# DECISIONS.md — Locked Decisions & V4 UI Rules

*(Rule: Keep history if a decision changes—mark old ones `[REPLACED]`, never silently delete.)*

## Locked V1 Scope & Platform Decisions
1. **App Name & Stack [AGREED]:** **Date Resolver**, built with **Dart + Flutter** + **Kotlin** (Infinix Smart 8, Android 13 / XOS 13).
2. **V1 Media Scope [AGREED]:** Inputs: any image via `ACTION_SEND` / `ACTION_SEND_MULTIPLE`. Outputs: new **JPG** files.
3. **Export Save Location [AGREED]:** Saves into `Pictures/<ChosenFolderName>/` (default: `DateResolver`).
4. **Timeline Default Presets [AGREED]:**
   - Step Offset: default `1s` (presets: 1s, 2s, 3s, 7s, 10s)
   - Session Pause Threshold: default `30s` (presets: 10s, 20s, 30s, 40s, 50s, 60s)
   - Batch Gap: default `3m` (presets: Off, 1m, 2m, 3m, 5m, 7m, 10m)
5. **Timezone & Privacy (GPS) [AGREED]:** Local device timezone. Strip GPS by default in V1.
6. **Edge-Case & Safety Policies [AGREED]:** Dry Run first; URI re-check; Animated first-frame only; Collision rename (`photo_1.jpg`); Skip corrupt files.

## Locked V2 Upgrades (Completed at `v2-complete`)
1. **V2.1 [DEFERRED → COMPLETED IN V3.3]:** SAF Folder Browser implemented as inbound folder ingestion.
2. **V2.2 (GPS & Timers):** Preserve GPS toggle (default OFF); Custom typed numbers for Step, Pause, and Gap.
3. **V2.3 (Formats & Quality):** JPG (default), PNG, Keep Original Format; JPG Quality slider (`1–100`, default `90`, lossless note on PNG).
4. **V2.4 (Persistence):** Settings saved via `shared_preferences`; truthful audit summary; honest Interrupted Batch notice (no dead-URI Resume). `[REPLACED in V4.1]` Recent folder chip cap updated from 5 to **4** (later updated to **6** in V4.1 polish), saved persistently on submit/chip tap/review.
5. **V2.5 (Videos):** Lossless byte copy (`inputSize == outputSize`); MP4/MOV `mvhd`/`tkhd` UTC date patcher (`+2,082,844,800`); `FileTimeHelper` outside date; honest warning for WebM/MKV.
6. **V2.6 (Display Limiters & Card Redesign):** Stem-only filename limiter (`5/7/10/15 + Custom + Full`), preview card limiter (`5/7/15/20 + Custom + Full`).

## Locked V3 Decisions (Completed at `v3-complete`)
1. **Preserve Photo Details (`V3.1`) [AGREED]:** Toggle on Home, **DEFAULT ON**. Copies camera info (Make, Model, Lens, ISO, Shutter Speed, Aperture, Focal Length) into exported JPGs. OFF = strip camera tags. Strictly independent of GPS.
2. **Smart EXIF Anchoring (`V3.1`) [AGREED]:** Inspect embedded EXIF `DateTimeOriginal` at intake (photos only); when valid, use it as the timeline anchor instead of copied-today `DATE_MODIFIED`.
3. **Raw Fields Date Split (`V3.1`) [AGREED]:** In `plan_card_sheet.dart`, separate into **Embedded Media Dates (Inside File)**, **Filesystem Dates (Android)**, and **File & Pipeline Details**.
4. **Visual Micro-Thumbnails (`V3.2`) [AGREED]:** Compact `64dp × 64dp` square thumbnails beside card headers (`<= 180px` downsampled, cached to prevent OOM; Play overlay on loaded video thumbnails).
5. **Inbound Ingestion (`V3.3` & `V3.4`) [AGREED]:** SAF `ACTION_OPEN_DOCUMENT_TREE` (top-level folder, 300 cap) and `ACTION_OPEN_DOCUMENT` (multi-file pick, 300 cap).

## Locked V4 Decisions (UI Redesign & Release Scope)
1. **Input vs. Output Clarity (`V4.1`) [AGREED]:** Top **Source Queue** card handles media intake (`Add Folder` / `Add Files`) with dynamic empty vs. active state; bottom **File Destination** card strictly handles `Saved inside Pictures/` (never display preset-cap numbers in subtitle).
2. **Slider Smoothness & Custom Pill (`V4.1`) [AGREED]:** Timing Rules (`1s–60s`, `Off–5m`, `Off–30m`) and Display Limiters (`5 chars–Full name`, `5 files–All files`) use sliders with `Custom` pills + local drag state (`onChangeEnd` commits/rebuilds) so Infinix Smart 8 never stutters. Active `Custom` uses solid purple fill + white text with no checkmark icon so pill width stays constant.
3. **Folder Presets & Validation (`V4.1`) [REPLACED cap 4 → 6 in V4.1 polish] [AGREED]:** Cap recent folder chips at **6** *(was 4 in initial V4.1 draft)*, persist permanently across force-close/swipe-away (never saved per-keystroke while typing, never trigger timeline math while typing), and disable `Review Dry Run ▶` with `"Input folder name please"` when empty.
4. **Dry Run Preview Polish & Custom Icon (`V4.1`) [AGREED]:** Centered soft-purple pill AppBar title (`Dry Run Preview`), compact outlined scrollable summary card at the top of `PlanListView`, and custom launcher icon via `flutter_launcher_icons`.
5. **Safe Queue Removal (`V4.2`) [DEFERRED — Future Roadmap]:** Selection checkboxes + `Select all` + red trashcan **`Clear`** button strictly remove items from the app queue—never label `"Delete"`, never touch originals on disk. Parked for post-release roadmap.
6. **Bonus Features Parking (`V4+`) [DEFERRED — Future Roadmap]:** Additional bonus visual/feature ideas stay parked for post-release roadmap.