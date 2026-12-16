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

* \[ ] <b>~~V2.1:~~</b> ~~Full SAF Folder Browser (`ACTION\\\_OPEN\\\_DOCUMENT\\\_TREE`).~~ *(DEFERRED to V3.3)*
* \[x] **V2.2:** Preserve GPS (On/Off) toggle + Custom typed timing numbers. **FROZEN.**
* \[x] **V2.3:** PNG \& Keep Original Format export options + JPG Quality slider (1–100, default 90). **FROZEN.**
* \[x] **V2.4:** Settings persistence across restarts + honest interrupted-batch notice + truthful audit summary. **FROZEN.**
* \[x] **V2.5:** Video support (lossless copy + MP4 `CreateDate` UTC box patcher + read-back). **FROZEN at `v2-complete`.**
* \[x] **V2.6:** Display limiters (Phase C) + preview card redesign (stem limiter + 2-col grid). **FROZEN.**

## V3: Pro Ingestion \& Preservation — \[100% COMPLETE at tag `v3-complete`]

* \[x] **V3.1 (Metadata Transparency \& Photo Details Preservation):** **FROZEN.**

  * "Preserve photo details" toggle on Home (Default **ON**): copies camera make, model, lens, ISO, shutter speed, aperture, and focal length into exported JPGs.
  * Smart EXIF timeline anchoring: use embedded EXIF `DateTimeOriginal` as the source timestamp when present, falling back to MediaStore `DATE\\\_MODIFIED`.
  * Raw Fields bottom sheet: display "Embedded Media Dates (Inside File)" vs. "Filesystem Dates (Android)", plus "File & Pipeline Details".
  * *Done when:* Sharing camera photos with existing EXIF preserves camera info and anchors to true shoot date on phone.
* \[x] **V3.2 (Visual Micro-Thumbnails):** **FROZEN.**

  * Compact `64dp × 64dp` square micro-thumbnails on Home and Dry Run preview cards for both photos and videos, with a centered Play badge on loaded video frames.
  * Safe memory downsampling (`<= 180px`) and capped caching (Kotlin 2MB LRU + Dart 60-entry LRU, bitmaps recycled immediately) to prevent OOM on large batches.
  * *Done when:* Cards show instant visual thumbnails with zero lag or memory crashes on Infinix Smart 8.
* \[x] **V3.3 (Inbound Full Folder Ingestion):** **FROZEN.**

  * Standalone batch ingestion: "Select Folder to Process" button using SAF `ACTION\\\_OPEN\\\_DOCUMENT\\\_TREE`.
  * Scans the picked folder's top level only (never recurses into subfolders) and loads all photos/videos directly into the resolver without needing Gallery share; deterministic 300-file cap with a clear "Loaded 300 of N…" warning; cancel/empty/error never clobber the current batch.
  * *Done when:* User selects a local folder and all files inside populate the Dry Run preview list. *(Phone-verified on Infinix Smart 8, 2026-12-16.)*
* \[x] **V3.4 (Individual File Ingestion):** **FROZEN.**

  * In-app multi-file picker: "Select Files" button side-by-side with "Select Folder" on Home (short labels, shared busy guard; 360dp-verified so nothing overflows on Infinix Smart 8).
  * Uses SAF `ACTION_OPEN_DOCUMENT` (multi-select, `image/*` + `video/*` MIME types) on the existing folder channel; selected URIs (single or `clipData` multi-pick) are deduped, strict-filtered to supported photos/videos, capped at 300 (user pick order preserved), and enriched through the same `MediaStoreResolver → VideoIntakeHelper → MetadataSniffer` chain — EXIF anchoring and V3.2 thumbnails included.
  * Same safety gate as V3.3: cancel/empty/error never clobber the current batch; source-aware status wording for folder vs. files.
  * *Done when:* User multi-selects individual photos/videos in-app and they populate the Dry Run preview list without Gallery share. *(Phone-verified on Infinix Smart 8, 2026-12-16.)*

