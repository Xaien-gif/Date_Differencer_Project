# HANDOFF.md — Current Project State

## Current Status
- **Project:** Date Resolver (V1 & V2 Complete + **V3 Series (V3.1–V3.4) 100% COMPLETE**)
- **Active Milestone:** **V3.4 ("Select Files") — COMPLETE & FROZEN** (phone-verified on Infinix Smart 8, 2026-12-16). **V3 Series closed** — next is V4 planning (owner-led; no queued code task).
- **Baseline Checkpoints:** V1 frozen at `v1-complete` (`5dc34f7`), V2 frozen at `v2-complete` (`a0037fb`), V3 frozen at `v3-complete`.
- **Next Single Task:** **Plan V4** with the owner — no implementation task is queued; do not start V4 work until the owner scopes it.

## Active Contracts
- **MethodChannel:** `com.example.date_resolver/bridge`
- **Bridge methods:** `ping`, `hasPendingSharedItems`, `getPendingSharedItems`, `exportItems`, `exitToHome`, `openGallery`
- **Callbacks:** `onSharedMediaReady` (count), `onExportProgress` (current, total)
- **Thumbnail channel (V3.2):** `com.example.date_resolver/thumbnail` — `getThumbnail {uriString, isVideo}` → `<= 180px` JPEG bytes or null. Separate from the frozen bridge channel above (owner-approved unfreezes for V3.2 were only `MainActivity.kt` registration + `plan_card.dart`).
- **Folder channel (V3.3/V3.4):** `com.example.date_resolver/folder` — `pickFolder` (V3.3, `ACTION_OPEN_DOCUMENT_TREE`, top-level-only scan) and `pickFiles` (V3.4, `ACTION_OPEN_DOCUMENT` multi-pick, pick order preserved) → `{items, totalFound, truncated}` or null on cancel. Separate from the frozen bridge channel above (owner-approved unfreezes: V3.3 only `MainActivity.kt` + `home_screen.dart` at `<= 170`; V3.4 only `FolderPickerChannel.kt`, `folder_picker_client.dart`, `folder_import_button.dart`, `v33_folder_test.dart` labels, plus new `DocumentPickHelper.kt` — `home_screen.dart`/`MainActivity.kt` untouched in V3.4). Both paths: strict supported-media filter, dedupe, deterministic 300-file cap (`totalFound` = supported pre-cap count), same Zone 2→3 resolved-item shape as Gallery Share.
- **Export contract:** `{targetFolderName, items:[{uriString, originalName, targetName, assignedTimeSec, preserveGps, preservePhotoDetails, exportFormat, jpgQuality, isVideo}]}` *(V3.1 added `preservePhotoDetails` (default ON, independent of GPS) + intake embedded dates).*
- **Intake contract (V3.1):** resolved items also carry `embeddedDateTimeOriginalSec`, `embeddedDateTimeDigitizedSec`, `embeddedGpsDateStamp` (raw string), `embeddedMediaCreatedSec`, `dateAddedSec` (sniffed read-only by `MetadataSniffer`; photos-only anchoring via `effectiveTimeSec = anchorTimeSec ?? dateModifiedSec`, filesystem `DATE_MODIFIED` never overwritten).
- **Safety laws:** Originals strictly read-only; never write files before Approve; never log full private paths/URIs; all source files `<= 170` lines.

## Frozen Files
Verified at `v2-complete`; **V3.1 files re-verified & FROZEN 2026-12-16**; **V3.2 files re-verified & FROZEN 2026-12-16**; **V3.3 files re-verified & FROZEN 2026-12-16**; **V3.4 files re-verified & FROZEN 2026-12-16** (total lines incl. blanks; all `<= 170`, V3.4 max 170 = `home_screen.dart` (untouched in V3.4), except `MediaStoreResolver.kt` at 188 ⚠️ — intentionally untouched). Do not touch without owner approval + Rule 6 root-cause first.

| File | Lines | File | Lines |
|---|---|---|---|
| `lib/zone1/media_item_model.dart` | 134 ⭐V3.1 | `lib/zone3/timeline_preset_controls.dart` | 170 |
| `lib/zone1/timeline_sorter.dart` | 28 ⭐V3.1 | `lib/zone3/dry_run_screen.dart` | 154 ⭐V3.1 |
| `lib/zone1/timeline_calculator.dart` | 124 ⭐V3.1 | `lib/zone3/audit_screen.dart` | 170 |
| `lib/zone1/collision_resolver.dart` | 88 | `lib/zone3/audit_summary.dart` | 167 |
| `lib/zone1/export_format.dart` | 110 | `lib/zone3/audit_file_list.dart` | 74 |
| `android/.../AndroidManifest.xml` | 48 | `lib/zone3/audit_file_card.dart` | 169 |
| `android/.../ShareReceiver.kt` | 132 | `lib/zone3/audit_video_pill.dart` | 30 |
| `android/.../ImageHeaderSniffer.kt` | 153 | `lib/zone3/audit_action_bar.dart` | 48 |
| `android/.../MediaStoreResolver.kt` | 188 ⚠️ | `lib/zone3/display_limits.dart` | 98 |
| `android/.../ExifWriter.kt` | 109 | `lib/zone3/display_limit_controls.dart` | 164 |
| `android/.../FileTimeHelper.kt` | 82 | `lib/zone3/limiter_row.dart` | 96 |
| `android/.../ImageDecodeHelper.kt` | 119 | `lib/zone3/plan_card.dart` | 124 ⭐V3.2 |
| `android/.../BridgeChannelHandler.kt` | 160 ⭐V3.1 | `lib/zone3/plan_card_badges.dart` | 36 |
| `android/.../Mp4BoxDatePatcher.kt` | 165 | `lib/zone3/plan_card_grid.dart` | 112 |
| `android/.../VideoExporter.kt` | 143 | `lib/zone3/plan_time_row.dart` | 93 |
| `android/.../VideoFormatClassifier.kt` | 81 | `lib/zone3/plan_card_sheet.dart` | 150 ⭐V3.1 |
| `android/.../VideoIntakeHelper.kt` | 89 | `lib/zone3/plan_detail_row.dart` | 123 |
| `android/.../MixedExportRunner.kt` | 51 | `lib/zone3/plan_display_format.dart` | 99 |
| `android/.../MainActivity.kt` | 68 ⭐V3.3 | `lib/zone3/custom_timing_dialog.dart` | 90 |
| `android/.../ImageExporter.kt` | 164 ⭐V3.1 | `lib/zone3/preserve_gps_toggle.dart` | 56 |
| `android/.../GpsExifHelper.kt` | 86 | `lib/zone3/export_format_selector.dart` | 149 |
| `android/.../ExportFormatHelper.kt` | 166 | `lib/zone3/home_review.dart` | 68 ⭐V3.1 |
| `lib/main.dart` | 17 | `lib/zone3/quality_slider.dart` | 105 |
| `lib/zone3/bridge_client.dart` | 127 | `lib/zone3/recovery_models.dart` | 163 ⭐V3.1 |
| `lib/zone3/bridge_models.dart` | 164 ⭐V3.1 | `lib/zone3/recovery_store.dart` | 94 |
| `lib/zone3/preset_selector.dart` | 60 | `lib/zone3/home_recovery.dart` | 82 ⭐V3.1 |
| `lib/zone3/home_screen.dart` | 170 ⭐V3.3 | `lib/zone3/recovery_prompt.dart` | 31 |
| `lib/zone3/plan_list.dart` | 59 | `lib/zone3/audit_error_result.dart` | 23 |
| `lib/zone3/home_plan_section.dart` | 67 | `lib/zone3/dry_run_preview_hint.dart` | 34 |
| `lib/zone3/plan_builder.dart` | 36 ⭐V3.1 | `lib/zone3/folder_input.dart` | 60 |
| `lib/zone3/preserve_photo_details_toggle.dart` | 58 ⭐V3.1 NEW | `android/.../ExifDateParser.kt` | 60 ⭐V3.1 NEW |
| `android/.../PhotoDetailsHelper.kt` | 113 ⭐V3.1 NEW | `android/.../MetadataSniffer.kt` | 109 ⭐V3.1 NEW |
| `android/.../Mp4CreationSniffer.kt` | 87 ⭐V3.1 NEW | | |
| `lib/zone3/thumbnail_client.dart` | 78 ⭐V3.2 NEW | `lib/zone3/plan_card_thumbnail.dart` | 158 ⭐V3.2 NEW |
| `lib/zone3/plan_card_header.dart` | 90 ⭐V3.2 NEW | `android/.../ThumbnailLoader.kt` | 157 ⭐V3.2 NEW |
| `android/.../ThumbnailChannelHandler.kt` | 74 ⭐V3.2 NEW | | |
| `android/.../FolderScanner.kt` | 133 ⭐V3.3 NEW | `lib/zone3/folder_picker_client.dart` | 99 ⭐V3.4 |
| `android/.../FolderPickerChannel.kt` | 162 ⭐V3.4 | `lib/zone3/folder_import_button.dart` | 89 ⭐V3.4 |
| `android/.../DocumentPickHelper.kt` | 146 ⭐V3.4 NEW | | |

All V2 test files (`v22_*`, `v23_*`, `v24_*`, `v25_*`, `VideoFormatClassifierTest.kt`, `Mp4BoxDatePatcherTest.kt`) `<= 170`; legacy `zone3b_test.dart` (355). V3.1 tests (`v31_anchor_test.dart` 63, `v31_photo_details_test.dart` 148, `ExifDateParserTest.kt` 57) `<= 170` ⭐FROZEN. V3.2 tests (`v32_thumbnail_test.dart` 169, `ThumbnailLoaderTest.kt` 47) `<= 170` ⭐FROZEN. V3.3 tests (`v33_folder_test.dart` 169, `FolderScannerTest.kt` 97) `<= 170` ⭐FROZEN. V3.4 tests (`v34_files_test.dart` 152 incl. 360dp narrow-screen widget checks, `DocumentPickHelperTest.kt` 99; `v33_folder_test.dart` updated only for the short "Select Folder" label, still 169) `<= 170` ⭐FROZEN.

## Session Updates
- **V3.4 (2026-12-16) — COMPLETE & FROZEN (V3 Series 100% COMPLETE, tag `v3-complete`):** "Select Files" button beside "Select Folder" (short labels, side-by-side `Row`, one shared busy guard with per-button "Scanning folder…"/"Scanning files…" labels; 360dp widget-tested for the Infinix Smart 8). Native `pickFiles` (request 7332) on the existing `.../folder` channel uses `ACTION_OPEN_DOCUMENT` (`CATEGORY_OPENABLE`, `EXTRA_ALLOW_MULTIPLE`, type `*/*` + `EXTRA_MIME_TYPES [image/*, video/*]`); new `DocumentPickHelper` extracts `clipData`-first/single-`data` URIs, takes persistable grants safely (try/catch), dedupes identical URIs keeping first, preserves user pick order as `incomingOrder`, applies the strict supported-media filter + 300-file cap (`totalFound` = supported deduped pre-cap count), then runs the exact frozen `MediaStoreResolver → VideoIntakeHelper → MetadataSniffer` chain (EXIF anchoring + V3.2 thumbnails). `fromFolder`-aware status wording ("File selection cancelled." / "No supported photos or videos in that selection." / "Loaded X of Y photos/videos. File limit reached."); Home's V3.3 Q3 gate (replace only non-cancelled + non-empty) covers files unchanged — `home_screen.dart` and `MainActivity.kt` untouched in V3.4. Verified: analyze clean, 145 Dart tests + 31 Kotlin tests pass, debug APK built, **phone-verified on Infinix Smart 8**. All V3.4 files `<= 170` (source max 162) and FROZEN; **V3 Series (V3.1–V3.4) closed**.
- **V3.3 (2026-12-16) — COMPLETE & FROZEN:** "Select Folder to Process" Home button → SAF `ACTION_OPEN_DOCUMENT_TREE` picker (separate `.../folder` channel; frozen bridge untouched). `FolderScanner` queries only the picked folder's top level (never recurses, so picking `Pictures/`/`Downloads/` can't swallow subfolders), strict media MIME whitelist with extension fallback only for null/blank/`octet-stream`, dedupe by documentId, deterministic sort by `(displayName lowercase, documentId)`, 300-file cap with "Loaded 300 of N…" warning. Background chain reuses frozen `MediaStoreResolver → VideoIntakeHelper → MetadataSniffer` (full EXIF anchoring + V3.2 thumbnails); `takePersistableUriPermission` try/catch-guarded (protects long-idle previews only — V2.4 Resume stays off). Home replaces the batch only on non-cancelled, non-empty results; cancel/empty/error keep the current batch and show a status notice. Verified: analyze clean, 135 Dart tests + 25 Kotlin tests pass, debug APK built, **phone-verified on Infinix Smart 8**. All V3.3 files `<= 170` (max 170 = `home_screen.dart`) and FROZEN.
- **V3.2 (2026-12-16) — COMPLETE & FROZEN:** `64dp × 64dp` photo/video micro-thumbnails on Home + Dry Run cards (header extracted to `plan_card_header.dart`; `plan_card.dart` shrank 162→124); native `ThumbnailLoader` downsamples to `<= 180px` (`ImageDecoder` sampled, `BitmapFactory`+EXIF-rotation fallback; `MediaMetadataRetriever` scaled t=0 frame + rotation), JPEG q70, 2MB LruCache, bitmaps recycled immediately; separate `.../thumbnail` channel (frozen bridge untouched); Dart `ThumbnailClient` in-flight dedupe + 60-entry LRU; centered Play badge (26dp translucent circle, white `play_arrow_rounded`) on loaded video frames only. Verified: analyze clean, 126 Dart tests + 19 Kotlin tests pass, debug APK built, **phone-verified on Infinix Smart 8**. All V3.2 files `<= 170` (source max 158) and FROZEN.
- **V3.1 (2026-12-16) — COMPLETE & FROZEN:** "Preserve photo details" toggle (default ON, persisted, strictly independent of GPS — whitelist never copies GPS/dates/orientation/serials); smart EXIF `DateTimeOriginal` anchoring (`effectiveTimeSec = anchorTimeSec ?? dateModifiedSec`, photos only, `DATE_MODIFIED` untouched); read-only intake sniffing (`MetadataSniffer` EXIF + `Mp4CreationSniffer` mvhd via seekable descriptor); Raw Fields sheet reorganized into 3 sections (Embedded / Filesystem / File & Pipeline Details). Verified: analyze clean, 117 Dart tests + 13 Kotlin tests pass, debug APK built, **phone-verified on Infinix Smart 8**. All V3.1 files `<= 170` (max 164) and FROZEN.
- **V3.0 (2026-12-16) — DOCS INITIALIZATION:** Initialized V3 Series (`V3.1`–`V3.3`), locked V3 product decisions, archived V2 history to `HISTORY_V2.md`, and slimmed `HANDOFF.md`. Ready for `V3.1`.
- [V1 history archived in `HISTORY_V1.md`; V2 history archived in `HISTORY_V2.md` — do not read without owner permission].

## Next Single Task
**Plan V4 with the owner.** The V3 Series (V3.1–V3.4) is 100% complete and frozen at tag `v3-complete`; no V4 scope is queued yet. Do not start implementation until the owner scopes V4.