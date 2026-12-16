# HISTORY_V2.md — Archived V2 Session History

> ARCHIVE ONLY. Do NOT read during session intake (see GEMINI.md File Map).
> Owner permission required before inspecting this file.

---

V2 session updates archived on 2026-12-16 upon completion of the V2 Track at tag `v2-complete`.

## V2 Session Updates Archive
- **V2.5 (2026-12-16) — DEVICE-PROVEN + FROZEN (Part 2):** Video pipeline wired end-to-end (intake `video/*`, `VideoIntakeHelper` ftyp peek, `VideoFormatClassifier`, lossless `VideoExporter` with size verification + MP4/MOV box patch + honest non-MP4 warning, `MixedExportRunner` per-item delegation, additive `isVideo` through pipeline). Owner Infinix Smart 8 test passed completely. Frozen + committed + tagged `v2-complete`.
- **V2.5 Part 1 (2026-12-16) — LOCAL-PROVEN:** Isolated `Mp4BoxDatePatcher.kt` + `Mp4BoxDatePatcherTest.kt` + JUnit dependency in `build.gradle.kts`. Pure `java.io` binary patcher tested with 4/4 synthetic tests passing.
- **V2.4 (2026-12-16) — DEVICE-PROVEN + FROZEN:** Settings persistence across restarts via `shared_preferences` + honest Interrupted Batch notice (Android expires temporary gallery URI grants on process death) + truthful audit summary (green/amber/red).
- **V2.3 (2026-12-16) — DEVICE-PROVEN + FROZEN:** PNG, Keep Original Format, and JPG Quality slider (1–100, default 90). Slider smoothness fix with isolated local state.
- **V2.2 (2026-12-15) — DEVICE-PROVEN + FROZEN:** Preserve GPS On/Off toggle (default OFF) + Custom typed Step/Pause (sec) / Batch Gap (min→sec).
- **V2.0 (2026-12-15) — DEVICE-PROVEN + FROZEN:** Strict EXIF AND verification + 4096px OOM panorama guard.