# HANDOFF.md — Current Project State

## Current Status
- **Project:** Date Resolver (V1 complete + V2 track)
- **Active Milestone:** V1 COMPLETE + FROZEN at `v1-complete` (`5dc34f7`; `v1-final` + `v1-working` retained intact).
- **V2.0 (Safety): DEVICE-PROVEN + FROZEN 2026-12-15** — strict EXIF verification and OOM/panorama guard; owner phone test clean.
- **V2.2 (GPS & Timers): DEVICE-PROVEN + FROZEN 2026-12-15** — owner phone test: "everything works cleanly". Preserve GPS toggle + Custom Step/Pause/Gap timers. Local proof before freeze: `flutter analyze` clean, `flutter test --concurrency=1` 46/46, `flutter build apk --debug` built.
- **V2.1 (SAF Folder Browser): DEFERRED** — skipped for now, kept in `ROADMAP.md`.
- **Next: V2.3 (PNG & Keep Original Format export options + JPG Quality slider).**

## Active Contracts
- **MethodChannel:** `com.example.date_resolver/bridge`
- **Bridge client methods:** `ping`, `hasPendingSharedItems`, `getPendingSharedItems`, `exportItems`, `exitToHome` (retained, no longer called by Audit Done), `openGallery`
- **Native → Flutter callbacks:** `onSharedMediaReady` (count), `onExportProgress` (current, total)
- **Export contract:** `{targetFolderName, items:[{uriString, originalName, targetName, assignedTimeSec, preserveGps}]}` — missing/null `preserveGps` in Kotlin = OFF (V1 privacy behaviour, backwards compatible).
- **V2.2 GPS contract:** toggle OFF strips GPS; toggle ON copies whichever GPS tags exist and verifies read-back; copy/verify failure keeps the file as `warning`/`WARN_GPS_FAILED`; no-GPS source = silent skip, 0 warnings.
- **Custom timers:** Step/Pause typed in seconds, Batch Gap typed in minutes (`minutes * 60`); validation `> 0`; Zone 1 math unchanged (pure/deterministic), V2.1 untouched.
- **Safety laws:** Originals strictly read-only; never write files before Approve; never log full private paths/URIs.

## Frozen Files
Verified 2026-12-15 (total lines incl. blanks). All ≤170 except the one ⚠️ noted. Do not touch without owner approval + Rule 6 root-cause first.

| File | Lines | Status |
|---|---|---|
| `lib/zone1/media_item_model.dart` | 112 | FROZEN |
| `lib/zone1/timeline_sorter.dart` | 28 | FROZEN |
| `lib/zone1/timeline_calculator.dart` | 105 | FROZEN |
| `lib/zone1/collision_resolver.dart` | 68 | FROZEN |
| `android/.../AndroidManifest.xml` | 46 | FROZEN |
| `android/.../ShareReceiver.kt` | 131 | FROZEN |
| `android/.../ImageHeaderSniffer.kt` | 153 | FROZEN |
| `android/.../MediaStoreResolver.kt` | 188 | FROZEN ⚠️ exceeds 170 cap (pre-existing; do not touch without owner approval) |
| `android/.../ExifWriter.kt` | 109 | FROZEN (V2.0) |
| `android/.../FileTimeHelper.kt` | 82 | FROZEN (V2.0) |
| `android/.../ImageDecodeHelper.kt` | 119 | FROZEN (V2.0) |
| `android/.../BridgeChannelHandler.kt` | 160 | FROZEN (V2.0) |
| `android/.../MainActivity.kt` | 46 | FROZEN |
| `android/.../ImageExporter.kt` | 168 | FROZEN (V2.2 wiring — GPS warn/keep-file) |
| `android/.../GpsExifHelper.kt` | 86 | FROZEN (V2.2 new) |
| `lib/main.dart` | 17 | FROZEN |
| `lib/zone3/bridge_client.dart` | 127 | FROZEN |
| `lib/zone3/bridge_models.dart` | 118 | FROZEN (V2.2 `preserveGps`) |
| `lib/zone3/preset_selector.dart` | 60 | FROZEN (V2.2 Custom chip) |
| `lib/zone3/home_screen.dart` | 170 | FROZEN (V2.2 GPS toggle wiring; at cap) |
| `lib/zone3/plan_list.dart` | 59 | FROZEN |
| `lib/zone3/home_plan_section.dart` | 67 | FROZEN |
| `lib/zone3/plan_builder.dart` | 24 | FROZEN |
| `lib/zone3/folder_input.dart` | 52 | FROZEN (V2.2 `nextRecentFolders` extracted) |
| `lib/zone3/timeline_preset_controls.dart` | 133 | FROZEN (V2.2 Custom) |
| `lib/zone3/dry_run_screen.dart` | 158 | FROZEN (V2.2 `preserveGps` stamp) |
| `lib/zone3/audit_screen.dart` | 169 | FROZEN |
| `lib/zone3/audit_summary.dart` | 160 | FROZEN |
| `lib/zone3/audit_file_list.dart` | 74 | FROZEN |
| `lib/zone3/audit_file_card.dart` | 166 | FROZEN |
| `lib/zone3/audit_action_bar.dart` | 48 | FROZEN |
| `lib/zone3/display_limits.dart` | 98 | FROZEN (V2.6) |
| `lib/zone3/display_limit_controls.dart` | 164 | FROZEN (V2.6) |
| `lib/zone3/limiter_row.dart` | 96 | FROZEN (V2.6) |
| `lib/zone3/plan_card.dart` | 157 | FROZEN (V2.6) |
| `lib/zone3/plan_card_badges.dart` | 36 | FROZEN (V2.6) |
| `lib/zone3/plan_card_grid.dart` | 112 | FROZEN (V2.6) |
| `lib/zone3/plan_time_row.dart` | 93 | FROZEN (V2.6) |
| `lib/zone3/plan_card_sheet.dart` | 138 | FROZEN |
| `lib/zone3/plan_detail_row.dart` | 123 | FROZEN |
| `lib/zone3/plan_display_format.dart` | 75 | FROZEN |
| `lib/zone3/custom_timing_dialog.dart` | 90 | FROZEN (V2.2 new) |
| `lib/zone3/preserve_gps_toggle.dart` | 56 | FROZEN (V2.2 new) |

V2.2 tests (also ≤170): `test/zone3/v22_test.dart` (94), `test/zone3/v22_gps_test.dart` (116).

## Session Updates
- **V2.2 (2026-12-15) — DEVICE-PROVEN + FROZEN:** Preserve GPS On/Off toggle (default OFF) + Custom typed Step/Pause (sec) / Batch Gap (min→sec). New: `custom_timing_dialog.dart`, `preserve_gps_toggle.dart`, `GpsExifHelper.kt`. Zone 1 untouched; V2.1 deferred untouched. Owner phone test passed cleanly; frozen + committed at this wrap-up. ROADMAP V2.2 ticked.
- [Old session history archived in `RuleBook Folder/HISTORY_V1.md` — do not read without owner permission].
- **Session-close procedure:** (1) finish only device-proven work, (2) update this file's top section + frozen line counts, (3) commit code + HANDOFF together, (4) end session.

## Next Single Task
**V2.3 (PNG & Keep Original Format export options + JPG Quality slider)** — see `ROADMAP.md` / `DECISIONS.md`. Build only V2.3; do not touch frozen files without owner approval + Rule 6 root-cause first. Work one piece at a time.
