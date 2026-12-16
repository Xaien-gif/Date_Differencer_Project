# HANDOFF.md — Current Project State

## Current Status
- **Project:** Date Resolver (V1 & V2 Complete + **V3 Track Active**)
- **Active Milestone:** **V3.1 (Metadata Transparency & Photo Details Preservation)**
- **Baseline Checkpoints:** V1 frozen at `v1-complete` (`5dc34f7`), V2 frozen at `v2-complete` (`a0037fb`).
- **Next Single Task:** Build **V3.1** — "Preserve photo details" toggle (default ON), smart EXIF `DateTimeOriginal` timeline anchoring, and Embedded vs. Filesystem dates split in Raw Fields sheet.

## Active Contracts
- **MethodChannel:** `com.example.date_resolver/bridge`
- **Bridge methods:** `ping`, `hasPendingSharedItems`, `getPendingSharedItems`, `exportItems`, `exitToHome`, `openGallery`
- **Callbacks:** `onSharedMediaReady` (count), `onExportProgress` (current, total)
- **Export contract:** `{targetFolderName, items:[{uriString, originalName, targetName, assignedTimeSec, preserveGps, exportFormat, jpgQuality, isVideo}]}` *(V3.1 will add `preservePhotoDetails` + intake embedded dates).*
- **Safety laws:** Originals strictly read-only; never write files before Approve; never log full private paths/URIs; all source files `<= 170` lines.

## Frozen Files
Verified at `v2-complete` (total lines incl. blanks; all `<= 170` except `MediaStoreResolver.kt` at 188 ⚠️). Do not touch without owner approval + Rule 6 root-cause first.

| File | Lines | File | Lines |
|---|---|---|---|
| `lib/zone1/media_item_model.dart` | 128 | `lib/zone3/timeline_preset_controls.dart` | 170 |
| `lib/zone1/timeline_sorter.dart` | 28 | `lib/zone3/dry_run_screen.dart` | 154 |
| `lib/zone1/timeline_calculator.dart` | 124 | `lib/zone3/audit_screen.dart` | 170 |
| `lib/zone1/collision_resolver.dart` | 88 | `lib/zone3/audit_summary.dart` | 167 |
| `lib/zone1/export_format.dart` | 110 | `lib/zone3/audit_file_list.dart` | 74 |
| `android/.../AndroidManifest.xml` | 48 | `lib/zone3/audit_file_card.dart` | 169 |
| `android/.../ShareReceiver.kt` | 132 | `lib/zone3/audit_video_pill.dart` | 30 |
| `android/.../ImageHeaderSniffer.kt` | 153 | `lib/zone3/audit_action_bar.dart` | 48 |
| `android/.../MediaStoreResolver.kt` | 188 ⚠️ | `lib/zone3/display_limits.dart` | 98 |
| `android/.../ExifWriter.kt` | 109 | `lib/zone3/display_limit_controls.dart` | 164 |
| `android/.../FileTimeHelper.kt` | 82 | `lib/zone3/limiter_row.dart` | 96 |
| `android/.../ImageDecodeHelper.kt` | 119 | `lib/zone3/plan_card.dart` | 162 |
| `android/.../BridgeChannelHandler.kt` | 160 | `lib/zone3/plan_card_badges.dart` | 36 |
| `android/.../Mp4BoxDatePatcher.kt` | 165 | `lib/zone3/plan_card_grid.dart` | 112 |
| `android/.../VideoExporter.kt` | 143 | `lib/zone3/plan_time_row.dart` | 93 |
| `android/.../VideoFormatClassifier.kt` | 81 | `lib/zone3/plan_card_sheet.dart` | 136 |
| `android/.../VideoIntakeHelper.kt` | 89 | `lib/zone3/plan_detail_row.dart` | 123 |
| `android/.../MixedExportRunner.kt` | 51 | `lib/zone3/plan_display_format.dart` | 99 |
| `android/.../MainActivity.kt` | 46 | `lib/zone3/custom_timing_dialog.dart` | 90 |
| `android/.../ImageExporter.kt` | 168 | `lib/zone3/preserve_gps_toggle.dart` | 56 |
| `android/.../GpsExifHelper.kt` | 86 | `lib/zone3/export_format_selector.dart` | 149 |
| `android/.../ExportFormatHelper.kt` | 166 | `lib/zone3/home_review.dart` | 68 |
| `lib/main.dart` | 17 | `lib/zone3/quality_slider.dart` | 105 |
| `lib/zone3/bridge_client.dart` | 127 | `lib/zone3/recovery_models.dart` | 160 |
| `lib/zone3/bridge_models.dart` | 162 | `lib/zone3/recovery_store.dart` | 94 |
| `lib/zone3/preset_selector.dart` | 60 | `lib/zone3/home_recovery.dart` | 82 |
| `lib/zone3/home_screen.dart` | 158 | `lib/zone3/recovery_prompt.dart` | 31 |
| `lib/zone3/plan_list.dart` | 59 | `lib/zone3/audit_error_result.dart` | 23 |
| `lib/zone3/home_plan_section.dart` | 67 | `lib/zone3/dry_run_preview_hint.dart` | 34 |
| `lib/zone3/plan_builder.dart` | 36 | `lib/zone3/folder_input.dart` | 60 |

All V2 test files (`v22_*`, `v23_*`, `v24_*`, `v25_*`, `VideoFormatClassifierTest.kt`, `Mp4BoxDatePatcherTest.kt`) `<= 170`; legacy `zone3b_test.dart` (355).

## Session Updates
- **V3.0 (2026-12-16) — DOCS INITIALIZATION:** Initialized V3 Series (`V3.1`–`V3.3`), locked V3 product decisions, archived V2 history to `HISTORY_V2.md`, and slimmed `HANDOFF.md`. Ready for `V3.1`.
- [V1 history archived in `HISTORY_V1.md`; V2 history archived in `HISTORY_V2.md` — do not read without owner permission].

## Next Single Task
**Build V3.1: Metadata Transparency & Photo Details Preservation** (toggle default ON, EXIF `DateTimeOriginal` anchor, Raw Fields embedded vs. filesystem split).