# HANDOFF.md — Current Project State

## Current Status
- **Project:** Date Resolver (V1, V2, & V3 Complete + **V4 Track Active**)
- **Active Milestone:** **V4.1 (Home UI Redesign & 4-Folder Persistence Fix)**
- **Baseline Checkpoints:** V1 frozen at `v1-complete` (`5dc34f7`), V2 frozen at `v2-complete` (`a0037fb`), V3 frozen at `v3-complete`.
- **Next Single Task:** Build **V4.1** (Zone 3 UI & persistence only — Zone 1 & all Kotlin Zone 2 remain 100% frozen untouched).

## Active Contracts
- **Bridge (`com.example.date_resolver/bridge`):** `ping`, `hasPendingSharedItems`, `getPendingSharedItems`, `exportItems`, `exitToHome`, `openGallery`. Callbacks: `onSharedMediaReady`, `onExportProgress`.
- **Thumbnail (`com.example.date_resolver/thumbnail`):** `getThumbnail {uriString, isVideo}` → `<= 180px` JPEG bytes or null.
- **Folder/Files (`com.example.date_resolver/folder`):** `pickFolder` (`ACTION_OPEN_DOCUMENT_TREE`, top-level) & `pickFiles` (`ACTION_OPEN_DOCUMENT`, multi-pick) → `{items, totalFound, truncated}` or null (300-file cap).
- **Export contract:** `{targetFolderName, items:[{uriString, originalName, targetName, assignedTimeSec, preserveGps, preservePhotoDetails, exportFormat, jpgQuality, isVideo}]}`.
- **Intake contract:** includes `embeddedDateTimeOriginalSec`, `embeddedDateTimeDigitizedSec`, `embeddedGpsDateStamp`, `embeddedMediaCreatedSec`, `dateAddedSec` (`effectiveTimeSec = anchorTimeSec ?? dateModifiedSec` for photos).
- **Safety laws:** Originals strictly read-only; never write before Approve; never log private paths/URIs; all source files `<= 170` lines.

## Frozen Files
Verified at `v3-complete` (total lines incl. blanks; all `<= 170` except `MediaStoreResolver.kt` at 188 ⚠️). Do not touch without owner approval + Rule 6 root-cause first.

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
| `lib/zone3/preserve_photo_details_toggle.dart` | 58 ⭐V3.1 | `android/.../ExifDateParser.kt` | 60 ⭐V3.1 |
| `android/.../PhotoDetailsHelper.kt` | 113 ⭐V3.1 | `android/.../MetadataSniffer.kt` | 109 ⭐V3.1 |
| `android/.../Mp4CreationSniffer.kt` | 87 ⭐V3.1 | `lib/zone3/plan_card_thumbnail.dart` | 158 ⭐V3.2 |
| `lib/zone3/thumbnail_client.dart` | 78 ⭐V3.2 | `android/.../ThumbnailLoader.kt` | 157 ⭐V3.2 |
| `lib/zone3/plan_card_header.dart` | 90 ⭐V3.2 | `lib/zone3/folder_picker_client.dart` | 99 ⭐V3.4 |
| `android/.../ThumbnailChannelHandler.kt` | 74 ⭐V3.2 | `lib/zone3/folder_import_button.dart` | 89 ⭐V3.4 |
| `android/.../FolderScanner.kt` | 133 ⭐V3.3 | `android/.../DocumentPickHelper.kt` | 146 ⭐V3.4 |
| `android/.../FolderPickerChannel.kt` | 162 ⭐V3.4 | | |

All V2 & V3 test files `<= 170`; legacy `zone3b_test.dart` (355).

## Session Updates
- **V4.0 (2026-12-16) — DOCS INITIALIZATION:** Archived V3 history to `HISTORY_V3.md`, slimmed `HANDOFF.md`, and initialized `V4` (`V4.1` UI Redesign & 4-Folder Persistence Fix; `V4.2` Queue Checkboxes & Red `Clear`).
- [Archives: `HISTORY_V1.md`, `HISTORY_V2.md`, `HISTORY_V3.md` — do not read without owner permission].

## Next Single Task
**Build V4.1: Home UI Redesign & 4-Folder Persistence Fix** (Zone 3 only — Source Queue top card, smooth Timing & Display Limiter sliders, Export Format/Destination polish, persistent max-4 folder chips, empty-folder hint, pinned `Review Dry Run`).