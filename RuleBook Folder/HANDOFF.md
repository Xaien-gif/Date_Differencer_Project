# RuleBook Folder/HANDOFF.md
# HANDOFF.md — Current Project State

## Current Status
- **Project:** Date Resolver (V1, V2, V3, & **V4.1 Complete — Preparing Public GitHub Release**)
- **Active Milestone:** **V4.1 COMPLETE & FROZEN** (`V4.2` and `V4+` bonus features marked **`[DEFERRED — Future Roadmap]`**).
- **Baseline Checkpoints:** V1 frozen at `v1-complete` (`5dc34f7`), V2 frozen at `v2-complete` (`a0037fb`), V3 frozen at `v3-complete`, V4.1 ready for Release APK verification & tag `v4.1-release`.
- **Next Single Task:** Inspect `android/app/build.gradle.kts`, generate custom launcher mipmap icons, verify `flutter build apk --release`, and publish GitHub Release.

## Active Contracts
- **Bridge (`com.example.date_resolver/bridge`):** `ping`, `hasPendingSharedItems`, `getPendingSharedItems`, `exportItems`, `exitToHome`, `openGallery`. Callbacks: `onSharedMediaReady`, `onExportProgress`.
- **Thumbnail (`com.example.date_resolver/thumbnail`):** `getThumbnail {uriString, isVideo}` → `<= 180px` JPEG bytes or null.
- **Folder/Files (`com.example.date_resolver/folder`):** `pickFolder` (`ACTION_OPEN_DOCUMENT_TREE`, top-level) & `pickFiles` (`ACTION_OPEN_DOCUMENT`, multi-pick) → `{items, totalFound, truncated}` or null (300-file cap).
- **Export contract:** `{targetFolderName, items:[{uriString, originalName, targetName, assignedTimeSec, preserveGps, preservePhotoDetails, exportFormat, jpgQuality, isVideo}]}`.
- **Intake contract:** includes `embeddedDateTimeOriginalSec`, `embeddedDateTimeDigitizedSec`, `embeddedGpsDateStamp`, `embeddedMediaCreatedSec`, `dateAddedSec` (`effectiveTimeSec = anchorTimeSec ?? dateModifiedSec` for photos).
- **Safety laws:** Originals strictly read-only; never write before Approve; never log private paths/URIs; all source files target `<= 170` lines.

## Frozen Files
Zone 1 and Kotlin Zone 2 remain 100% frozen since `v3-complete` (`MediaStoreResolver.kt` pre-existing at 188 ⚠️). Zone 3 reflects V4.1 completion (`home_screen.dart` ⚠️ and `recovery_models.dart` ⚠️ noted for optional post-release split/trim).

| File | Lines | File | Lines |
|---|---|---|---|
| `lib/zone1/media_item_model.dart` | 134 ⭐V3.1 | `lib/zone3/timeline_preset_controls.dart` | 105 ⭐V4.1 |
| `lib/zone1/timeline_sorter.dart` | 28 ⭐V3.1 | `lib/zone3/dry_run_screen.dart` | 166 ⭐V4.1 |
| `lib/zone1/timeline_calculator.dart` | 124 ⭐V3.1 | `lib/zone3/dry_run_header_card.dart` | 86 ⭐V4.1 |
| `lib/zone1/collision_resolver.dart` | 88 | `lib/zone3/dry_run_preview_hint.dart` | 38 ⭐V4.1 |
| `lib/zone1/export_format.dart` | 110 | `lib/zone3/audit_screen.dart` | 170 |
| `android/.../AndroidManifest.xml` | 48 | `lib/zone3/audit_summary.dart` | 167 |
| `android/.../ShareReceiver.kt` | 132 | `lib/zone3/audit_file_list.dart` | 74 |
| `android/.../ImageHeaderSniffer.kt` | 153 | `lib/zone3/audit_file_card.dart` | 169 |
| `android/.../MediaStoreResolver.kt` | 188 ⚠️ | `lib/zone3/audit_video_pill.dart` | 30 |
| `android/.../ExifWriter.kt` | 109 | `lib/zone3/audit_action_bar.dart` | 48 |
| `android/.../FileTimeHelper.kt` | 82 | `lib/zone3/display_limits.dart` | 98 |
| `android/.../ImageDecodeHelper.kt` | 119 | `lib/zone3/display_limit_controls.dart` | 63 ⭐V4.1 |
| `android/.../BridgeChannelHandler.kt` | 160 ⭐V3.1 | `lib/zone3/custom_limit_dialog.dart` | 74 ⭐V4.1 |
| `android/.../Mp4BoxDatePatcher.kt` | 165 | `lib/zone3/plan_card.dart` | 124 ⭐V3.2 |
| `android/.../VideoExporter.kt` | 143 | `lib/zone3/plan_card_badges.dart` | 36 |
| `android/.../VideoFormatClassifier.kt` | 81 | `lib/zone3/plan_card_grid.dart` | 112 |
| `android/.../VideoIntakeHelper.kt` | 89 | `lib/zone3/plan_time_row.dart` | 93 |
| `android/.../MixedExportRunner.kt` | 51 | `lib/zone3/plan_card_sheet.dart` | 150 ⭐V3.1 |
| `android/.../MainActivity.kt` | 68 ⭐V3.3 | `lib/zone3/plan_detail_row.dart` | 123 |
| `android/.../ImageExporter.kt` | 164 ⭐V3.1 | `lib/zone3/plan_display_format.dart` | 99 |
| `android/.../GpsExifHelper.kt` | 86 | `lib/zone3/custom_timing_dialog.dart` | 90 |
| `android/.../ExportFormatHelper.kt` | 166 | `lib/zone3/preserve_gps_toggle.dart` | 56 ⭐V4.1 |
| `lib/main.dart` | 17 | `lib/zone3/export_format_selector.dart` | 130 ⭐V4.1 |
| `lib/zone3/bridge_client.dart` | 127 | `lib/zone3/home_review.dart` | 68 ⭐V4.1 |
| `lib/zone3/bridge_models.dart` | 164 ⭐V3.1 | `lib/zone3/quality_slider.dart` | 119 ⭐V4.1 |
| `lib/zone3/home_section_card.dart` | 153 ⭐V4.1 | `lib/zone3/recovery_models.dart` | ~205 ⚠️ |
| `lib/zone3/home_slider_row.dart` | 149 ⭐V4.1 | `lib/zone3/recovery_store.dart` | 94 |
| `lib/zone3/home_bottom_bar.dart` | 42 ⭐V4.1 | `lib/zone3/home_recovery.dart` | 82 ⭐V3.1 |
| `lib/zone3/source_queue_card.dart` | 51 ⭐V4.1 | `lib/zone3/recovery_prompt.dart` | 31 |
| `lib/zone3/home_screen.dart` | ~228 ⚠️ | `lib/zone3/audit_error_result.dart` | 23 |
| `lib/zone3/plan_list.dart` | 70 ⭐V4.1 | `lib/zone3/folder_input.dart` | 145 ⭐V4.1 |
| `lib/zone3/home_plan_section.dart` | 71 ⭐V4.1 | `android/.../ExifDateParser.kt` | 60 ⭐V3.1 |
| `lib/zone3/plan_builder.dart` | 36 ⭐V3.1 | `android/.../MetadataSniffer.kt` | 109 ⭐V3.1 |
| `lib/zone3/preserve_photo_details_toggle.dart` | 58 ⭐V4.1 | `lib/zone3/plan_card_thumbnail.dart` | 158 ⭐V3.2 |
| `android/.../PhotoDetailsHelper.kt` | 113 ⭐V3.1 | `android/.../ThumbnailLoader.kt` | 157 ⭐V3.2 |
| `android/.../Mp4CreationSniffer.kt` | 87 ⭐V3.1 | `lib/zone3/folder_picker_client.dart` | 99 ⭐V3.4 |
| `lib/zone3/thumbnail_client.dart` | 78 ⭐V3.2 | `android/.../FolderScanner.kt` | 133 ⭐V3.3 |
| `lib/zone3/plan_card_header.dart` | 90 ⭐V3.2 | `android/.../DocumentPickHelper.kt` | 146 ⭐V3.4 |
| `android/.../ThumbnailChannelHandler.kt` | 74 ⭐V3.2 | `lib/zone3/folder_import_button.dart` | 90 ⭐V4.1 |
| `android/.../FolderPickerChannel.kt` | 162 ⭐V3.4 | | |

## Session Updates
- **V4.1 (2026-12-16) — COMPLETE & FROZEN:** Modern Material 3 slider Home redesign (Source Queue, smooth local-drag Timing & Display sliders, non-jumping solid-purple Custom pill, 12dp card spacing, soft-purple tap hint pill, persistent 6-folder presets), Dry Run centered pill AppBar + scrollable compact summary card, and custom app icon setup. `V4.2` & `V4+` deferred for future roadmap.
- **V4.0 (2026-12-16) — DOCS INITIALIZATION:** Archived V3 history to `HISTORY_V3.md`, slimmed `HANDOFF.md`, and initialized `V4`.
- [Archives: `HISTORY_V1.md`, `HISTORY_V2.md`, `HISTORY_V3.md` — do not read without owner permission].

## Next Single Task
Verify `android/app/build.gradle.kts` release config & R8 safety, build release APK, and publish the first GitHub Release (`v4.1-release`).