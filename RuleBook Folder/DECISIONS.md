# DECISIONS.md — Locked Decisions & V3 Backlog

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
1. **V2.1 [DEFERRED]:** SAF Folder Browser deferred to **V3.3** (inbound folder ingestion).
2. **V2.2 (GPS & Timers):** Preserve GPS toggle (default OFF); Custom typed numbers for Step, Pause, and Gap.
3. **V2.3 (Formats & Quality):** JPG (default), PNG, Keep Original Format; JPG Quality slider (`1–100`, default `90`, lossless note on PNG).
4. **V2.4 (Persistence):** Settings saved via `shared_preferences`; truthful audit summary; honest Interrupted Batch notice (no dead-URI Resume).
5. **V2.5 (Videos):** Lossless byte copy (`inputSize == outputSize`); MP4/MOV `mvhd`/`tkhd` UTC date patcher (`+2,082,844,800`); `FileTimeHelper` outside date; honest warning for WebM/MKV.
6. **V2.6 (Display Limiters & Card Redesign):** Stem-only filename limiter (`5/7/10/15 + Custom + Full`), preview card limiter (`5/7/15/20 + Custom + Full`).

## Locked V3 Decisions (Pro Ingestion & Preservation)
1. **Preserve Photo Details (`V3.1`) [AGREED]:** Toggle on Home, **DEFAULT ON**. Copies camera info (Make, Model, Lens, ISO, Shutter Speed, Aperture, Focal Length) into exported JPGs. OFF = strip camera tags.
2. **Smart EXIF Anchoring (`V3.1`) [AGREED]:** Inspect embedded EXIF `DateTimeOriginal` at intake; when valid, use it as the timeline anchor instead of copied-today `DATE_MODIFIED`.
3. **Raw Fields Date Split (`V3.1`) [AGREED]:** In `plan_card_sheet.dart`, separate dates into **Embedded Media Dates (Inside File)** (`Date Taken`, `Media Created`, `Date Digitized`, `GPS Date Stamp`) and **Filesystem Dates (Android)** (`Date Modified`, `Date Added`).
4. **Visual Micro-Thumbnails (`V3.2`) [AGREED]:** Compact `44dp × 44dp` square thumbnails beside card headers (`<= 100px` downsampled, cached to prevent OOM).
5. **Inbound Folder Ingestion (`V3.3`) [AGREED]:** SAF `ACTION_OPEN_DOCUMENT_TREE` picker to *import* and batch-process an entire folder.