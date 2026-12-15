# HANDOFF.md — Current Project State

## Current Status
- **Project:** Date Resolver (V1 complete + **V2 Track 100% COMPLETE**)
- **Active Milestone:** V1 COMPLETE + FROZEN at `v1-complete` (`5dc34f7`; `v1-final` + `v1-working` retained intact). **V2 COMPLETE + FROZEN at tag `v2-complete`** (this commit).
- **V2.0 (Safety): DEVICE-PROVEN + FROZEN 2026-12-15** — strict EXIF verification and OOM/panorama guard; owner phone test clean.
- **V2.2 (GPS & Timers): DEVICE-PROVEN + FROZEN 2026-12-15** — owner phone test: "everything works cleanly". Preserve GPS toggle + Custom Step/Pause/Gap timers. Local proof before freeze: `flutter analyze` clean, `flutter test --concurrency=1` 46/46, `flutter build apk --debug` built.
- **V2.3 (Formats): DEVICE-PROVEN + FROZEN 2026-12-16** — owner phone test clean (smooth JPG quality slider, PNG, and Keep Original exports). Format selector (JPG/PNG/Keep Original) + JPG quality 1–100 (default 90, local-state slider). Local proof before freeze: `flutter analyze` clean, `flutter test --concurrency=1` 70/70, `flutter build apk --debug` built.
- **V2.4 (Persistence): DEVICE-PROVEN + FROZEN 2026-12-16** — owner phone test clean (settings remembered across restarts, honest Interrupted Batch notice, truthful audit summary). Settings persistence (timers incl. customs, folder + recents, limiters, GPS, format/quality) via `shared_preferences`; interrupted batch saved at Dry Run entry — on restart it shows the "Interrupted Batch Detected" notice (re-share from Gallery; Android expires temporary gallery URI grants on process death, so no Resume) and "Clear & Dismiss" removes the stale batch. Local proof before freeze: `flutter analyze` clean, `flutter test --concurrency=1` 92/92, `flutter build apk --debug` built.
- **V2.1 (SAF Folder Browser): DEFERRED** — skipped for now, kept in `ROADMAP.md`.
- **V2.5 (Video Support): DEVICE-PROVEN + FROZEN 2026-12-16** — owner Infinix Smart 8 test passed completely (MP4 exported cleanly, plays without corruption, file size identical to original, Solid Explorer shows the assigned timeline date). Lossless stream-copy video export to `Pictures/<folder>/` with `inputSize == outputSize` verification (never re-encoded), MP4/MOV `mvhd`/`tkhd` UTC box patching on the output only, honest `WARN_VIDEO_NO_MP4_HEADER` for WebM/MKV, `FileTimeHelper` outside date for Solid Explorer, mixed photo/video pipeline in original order, `Video: MP4 → Output: MP4` pills in Dry Run/Audit. Local proof before freeze: `gradlew :app:testDebugUnitTest` passed, `flutter analyze` clean, `flutter test --concurrency=1` 105/105, `flutter build apk --debug` built.
- **V2 Track: 100% COMPLETE** — V2.0 (Safety), V2.2 (GPS & Timers), V2.3 (Formats), V2.4 (Persistence), and V2.5 (Video Support) all frozen and device-proven. **V2.1 (SAF Folder Browser) remains DEFERRED.**

## Active Contracts
- **MethodChannel:** `com.example.date_resolver/bridge`
- **Bridge client methods:** `ping`, `hasPendingSharedItems`, `getPendingSharedItems`, `exportItems`, `exitToHome` (retained, no longer called by Audit Done), `openGallery`
- **Native → Flutter callbacks:** `onSharedMediaReady` (count), `onExportProgress` (current, total)
- **Export contract:** `{targetFolderName, items:[{uriString, originalName, targetName, assignedTimeSec, preserveGps, exportFormat, jpgQuality, isVideo}]}` — missing/null `preserveGps` in Kotlin = OFF (V1 privacy behaviour, backwards compatible); missing/unknown `exportFormat` = `jpg`, missing `jpgQuality` = 90 (V2.3, backwards compatible); missing `isVideo` = false/image (V2.5, backwards compatible).
- **V2.2 GPS contract:** toggle OFF strips GPS; toggle ON copies whichever GPS tags exist and verifies read-back; copy/verify failure keeps the file as `warning`/`WARN_GPS_FAILED`; no-GPS source = silent skip, 0 warnings.
- **Custom timers:** Step/Pause typed in seconds, Batch Gap typed in minutes (`minutes * 60`); validation `> 0`; Zone 1 math unchanged (pure/deterministic), V2.1 untouched.
- **V2.3 formats contract:** `exportFormat` ∈ `jpg|png|keepOriginal`, `jpgQuality` 1–100 clamped (default 90). JPG encode = strict EXIF; PNG encode = lossless (quality ignored); Keep Original = sniffed-format encode for JPG/static PNG, byte-copy fallback for WEBP/GIF/HEIC/AVIF/BMP/animated (bytes exact, EXIF best-effort/skipped; timeline always via MediaStore `DATE_TAKEN`/`DATE_MODIFIED` + `FileTimeHelper` mtime). Keep+WEBP shows `WEBP EXIF Warning` badge (some platforms drop WEBP EXIF). Quality slider is local-state (`quality_slider.dart`); Home stores quality silently (no per-frame rebuild).
- **V2.4 persistence contract:** settings JSON + interrupted-batch JSON/progress int in `shared_preferences` (Zone 3 only, best-effort — corrupt/missing = defaults, never crash); batch snapshot saved at Dry Run entry, absolute progress persisted per exported item, cleared on finish/discard; on restart a surviving batch with remaining files shows the Interrupted Batch notice (re-share from Gallery — saved URIs are dead after process kill) and clears via "Clear & Dismiss". Zone 1 + Kotlin unchanged.
- **V2.5 video contract:** intake accepts `video/*` (SEND + SEND_MULTIPLE, order preserved); videos always keep their own extension (JPG/PNG selector ignored). Exporter stream-copies original bytes losslessly into a pending `MediaStore.Video` row in `Pictures/<folder>/`, verifies `inputSize == outputSize` (mismatch = `ERR_VIDEO_SIZE_MISMATCH`, output deleted), patches MP4/MOV header dates on the output only (patch/verify failure = `warning`/`WARN_VIDEO_PATCH_FAILED`, file kept), skips the box patcher for WebM/MKV/3GP/AVI (`warning`/`WARN_VIDEO_NO_MP4_HEADER`), then publishes and applies `FileTimeHelper` outside date. Mixed batches delegate per item in original order (video → `VideoExporter`, image → `ImageExporter`).
- **Safety laws:** Originals strictly read-only; never write files before Approve; never log full private paths/URIs.

## Frozen Files
Verified 2026-12-16 (total lines incl. blanks). All ≤170 except the one ⚠️ noted. Do not touch without owner approval + Rule 6 root-cause first.

| File | Lines | Status |
|---|---|---|
| `lib/zone1/media_item_model.dart` | 128 | FROZEN (V2.5 `isVideo`; V2.3 badges) |
| `lib/zone1/timeline_sorter.dart` | 28 | FROZEN |
| `lib/zone1/timeline_calculator.dart` | 124 | FROZEN (V2.5 `isVideo` propagation, no video badges; math unchanged) |
| `lib/zone1/collision_resolver.dart` | 88 | FROZEN (V2.5 video extensions; V2.3 targets) |
| `lib/zone1/export_format.dart` | 110 | FROZEN (V2.5 video extensions; V2.3 new) |
| `android/.../AndroidManifest.xml` | 48 | FROZEN (V2.5 `video/*` intents) |
| `android/.../ShareReceiver.kt` | 132 | FROZEN (V2.5 `video/*` intake) |
| `android/.../ImageHeaderSniffer.kt` | 153 | FROZEN |
| `android/.../MediaStoreResolver.kt` | 188 | FROZEN ⚠️ exceeds 170 cap (pre-existing; do not touch without owner approval) |
| `android/.../ExifWriter.kt` | 109 | FROZEN (V2.0) |
| `android/.../FileTimeHelper.kt` | 82 | FROZEN (V2.0) |
| `android/.../ImageDecodeHelper.kt` | 119 | FROZEN (V2.0) |
| `android/.../BridgeChannelHandler.kt` | 160 | FROZEN (V2.5 video enrich + mixed-export wiring) |
| `android/.../Mp4BoxDatePatcher.kt` | 165 | FROZEN (V2.5 Part 1 new) |
| `android/.../VideoExporter.kt` | 143 | FROZEN (V2.5 new) |
| `android/.../VideoFormatClassifier.kt` | 81 | FROZEN (V2.5 new) |
| `android/.../VideoIntakeHelper.kt` | 89 | FROZEN (V2.5 new) |
| `android/.../MixedExportRunner.kt` | 51 | FROZEN (V2.5 new) |
| `android/.../MainActivity.kt` | 46 | FROZEN |
| `android/.../ImageExporter.kt` | 168 | FROZEN (V2.3 format wiring; GPS warn/keep-file retained) |
| `android/.../GpsExifHelper.kt` | 86 | FROZEN (V2.2 new) |
| `android/.../ExportFormatHelper.kt` | 166 | FROZEN (V2.3 new) |
| `lib/main.dart` | 17 | FROZEN |
| `lib/zone3/bridge_client.dart` | 127 | FROZEN |
| `lib/zone3/bridge_models.dart` | 162 | FROZEN (V2.5 `isVideo`; V2.3 formats) |
| `lib/zone3/preset_selector.dart` | 60 | FROZEN (V2.2 Custom chip) |
| `lib/zone3/home_screen.dart` | 158 | FROZEN (V2.4 settings restore + interrupted-notice wiring; silent quality store) |
| `lib/zone3/plan_list.dart` | 59 | FROZEN |
| `lib/zone3/home_plan_section.dart` | 67 | FROZEN |
| `lib/zone3/plan_builder.dart` | 36 | FROZEN (V2.5 `isVideo` mapping) |
| `lib/zone3/folder_input.dart` | 60 | FROZEN (V2.4 `onChanged` persist reports; V2.2 `nextRecentFolders`) |
| `lib/zone3/timeline_preset_controls.dart` | 170 | FROZEN (V2.4 seeded customs + change reports; V2.2 Custom) |
| `lib/zone3/dry_run_screen.dart` | 154 | FROZEN (V2.4 absolute progress callbacks; preview hint extracted) |
| `lib/zone3/audit_screen.dart` | 170 | FROZEN (V2.4 progress persist; error-result extracted) |
| `lib/zone3/audit_summary.dart` | 167 | FROZEN (V2.4 truthful green/amber/red header) |
| `lib/zone3/audit_file_list.dart` | 74 | FROZEN |
| `lib/zone3/audit_file_card.dart` | 169 | FROZEN (V2.5 video pill) |
| `lib/zone3/audit_video_pill.dart` | 30 | FROZEN (V2.5 new; extracted for cap) |
| `lib/zone3/audit_action_bar.dart` | 48 | FROZEN |
| `lib/zone3/display_limits.dart` | 98 | FROZEN (V2.6) |
| `lib/zone3/display_limit_controls.dart` | 164 | FROZEN (V2.6) |
| `lib/zone3/limiter_row.dart` | 96 | FROZEN (V2.6) |
| `lib/zone3/plan_card.dart` | 162 | FROZEN (V2.5 video pill label; V2.6 base) |
| `lib/zone3/plan_card_badges.dart` | 36 | FROZEN (V2.6) |
| `lib/zone3/plan_card_grid.dart` | 112 | FROZEN (V2.6) |
| `lib/zone3/plan_time_row.dart` | 93 | FROZEN (V2.6) |
| `lib/zone3/plan_card_sheet.dart` | 136 | FROZEN (V2.5 media-type row + honest note) |
| `lib/zone3/plan_detail_row.dart` | 123 | FROZEN |
| `lib/zone3/plan_display_format.dart` | 99 | FROZEN (V2.5 `Video: X → Output: Y` label) |
| `lib/zone3/custom_timing_dialog.dart` | 90 | FROZEN (V2.2 new) |
| `lib/zone3/preserve_gps_toggle.dart` | 56 | FROZEN (V2.2 new) |
| `lib/zone3/export_format_selector.dart` | 149 | FROZEN (V2.4 quality `onChangeEnd` save wiring; V2.3 new) |
| `lib/zone3/home_review.dart` | 68 | FROZEN (V2.4 batch snapshot save; V2.3 new) |
| `lib/zone3/quality_slider.dart` | 105 | FROZEN (V2.4 `onChangeEnd` once-per-drag; local-state slider) |
| `lib/zone3/recovery_models.dart` | 160 | FROZEN (V2.5 `isVideo` snapshot; V2.4 new) |
| `lib/zone3/recovery_store.dart` | 94 | FROZEN (V2.4 new) |
| `lib/zone3/home_recovery.dart` | 82 | FROZEN (V2.4 new) |
| `lib/zone3/recovery_prompt.dart` | 31 | FROZEN (V2.4 new) |
| `lib/zone3/audit_error_result.dart` | 23 | FROZEN (V2.4 new; extracted from `audit_screen.dart`) |
| `lib/zone3/dry_run_preview_hint.dart` | 34 | FROZEN (V2.4 new; extracted from `dry_run_screen.dart`) |

V2.2 tests (also ≤170): `test/zone3/v22_test.dart` (94), `test/zone3/v22_gps_test.dart` (116).
V2.3 tests (also ≤170): `test/zone1/v23_format_test.dart` (165), `test/zone3/v23_format_test.dart` (147), `test/zone3/v23_dryrun_test.dart` (94).
V2.4 tests (also ≤170): `test/zone3/v24_settings_test.dart` (160), `test/zone3/v24_models_store_test.dart` (169), `test/zone3/v24_batch_test.dart` (121), `test/zone3/v24_audit_summary_test.dart` (62). Legacy `test/zone3/zone3b_test.dart` pre-exists over cap (355 lines); V2.4 changed only its audit-header expectation, V2.5 changed only its sheet-footer expectation (both line-neutral).
V2.5 tests (also ≤170): `test/zone1/v25_video_test.dart` (101), `test/zone3/v25_video_test.dart` (95), `android/.../VideoFormatClassifierTest.kt` (65), `android/.../Mp4BoxDatePatcherTest.kt` (122).

## Session Updates
- **V2.5 (2026-12-16) — DEVICE-PROVEN + FROZEN (Part 2):** Video pipeline wired end-to-end (intake `video/*`, `VideoIntakeHelper` ftyp peek beside frozen `MediaStoreResolver`, `VideoFormatClassifier`, lossless `VideoExporter` with size verification + MP4/MOV box patch + honest non-MP4 warning, `MixedExportRunner` per-item delegation leaving `ImageExporter.kt` untouched, additive `isVideo` through Zone 1/Zone 3/export contract, Dry Run/Audit video pills). Owner Infinix Smart 8 test passed completely (clean MP4 export, no corruption, identical byte size, Solid Explorer shows assigned date). Frozen + committed + tagged `v2-complete` at this wrap-up; ROADMAP V2.5 ticked. **V2 Track 100% COMPLETE** (V2.1 SAF remains deferred).
- **V2.5 Part 1 (2026-12-16) — LOCAL-PROVEN ONLY (not device-proven, not frozen):** Isolated `Mp4BoxDatePatcher.kt` (165 lines, `RandomAccessFile` seek-skip over `mdat`, patches `mvhd`+`tkhd` creation/modification for v0 32-bit and v1 64-bit, Unix→MP4 epoch +2,082,844,800, independent read-back verify) + `Mp4BoxDatePatcherTest.kt` (122 lines, synthetic `ftyp`/`moov`/`mvhd`/`tkhd`/`mdat` cases incl. fake-`mvhd`-inside-`mdat` untouched) + `testImplementation("junit:junit:4.13.2")` in `build.gradle.kts`. Pure `java.io` (no Android imports), currently unwired/dead code pending Part 2. Zone 1, Zone 3, and all existing Kotlin 100% untouched (git-verified). ROADMAP V2.5 intentionally NOT ticked.
- **V2.4 (2026-12-16) — DEVICE-PROVEN + FROZEN (Option 2):** Settings persistence across restarts (timers incl. customs even after tapping another preset, folder text + recents max 5, both Display Limiters, GPS toggle, format/quality) + honest Interrupted Batch notice (no Resume: Android expires temporary gallery URI grants on process death, so resumed URIs all fail `ERR_PERMISSION_DENIED` — device-proven; restart instead explains re-share from Gallery and "Clear & Dismiss" clears the stale batch) + truthful audit summary (green "N Files Exported" only on full success; amber partial; red total failure). New: `recovery_models.dart`, `recovery_store.dart`, `home_recovery.dart`, `recovery_prompt.dart`, `audit_error_result.dart`, `dry_run_preview_hint.dart`. Zone 1 + all Kotlin untouched (only `kotlin.incremental=false` build flag in `gradle.properties`); V2.1 deferred untouched. Owner phone test passed cleanly; frozen + committed at this wrap-up. ROADMAP V2.4 ticked.
- **V2.3 (2026-12-16) — DEVICE-PROVEN + FROZEN:** PNG, Keep Original Format, and JPG Quality slider (1–100, default 90). New: `export_format.dart`, `export_format_selector.dart`, `home_review.dart`, `quality_slider.dart`, `ExportFormatHelper.kt`. Slider smoothness fix included (local-state slider; Home stores quality silently — no per-frame rebuild). Owner phone test passed cleanly (smooth slider, PNG, Keep Original); frozen + committed at this wrap-up. ROADMAP V2.3 ticked.
- **V2.2 (2026-12-15) — DEVICE-PROVEN + FROZEN:** Preserve GPS On/Off toggle (default OFF) + Custom typed Step/Pause (sec) / Batch Gap (min→sec). New: `custom_timing_dialog.dart`, `preserve_gps_toggle.dart`, `GpsExifHelper.kt`. Zone 1 untouched; V2.1 deferred untouched. Owner phone test passed cleanly; frozen + committed at this wrap-up. ROADMAP V2.2 ticked.
- [Old session history archived in `RuleBook Folder/HISTORY_V1.md` — do not read without owner permission].
- **Session-close procedure:** (1) finish only device-proven work, (2) update this file's top section + frozen line counts, (3) commit code + HANDOFF together, (4) end session.

## Next Single Task
**Ready for V3 Series (Pro Ingestion & Preservation)** — V2 Track is 100% COMPLETE and frozen at `v2-complete` (V2.1 SAF remains deferred). Do not touch frozen files without owner approval + Rule 6 root-cause first. Work one piece at a time.
