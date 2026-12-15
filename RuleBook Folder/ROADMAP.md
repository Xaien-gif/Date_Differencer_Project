# ROADMAP.md — Milestone Checklist

Work advances ONLY when a chat's "Done When" check passes.

## V1: Core Image Chronology Fixer (6 Chats)
- [x] **Chat 1 — Zone 1 (Pure Dart Logic):** Build `media_item_model`, `timeline_sorter`, `timeline_calculator`, `collision_resolver` + unit tests.
  - *Done when:* `flutter test` proves burst tie-breaking, Batch Gap `3:00:50 → 3:03:50`, `0`-date fallback, and duplicate naming. **Freeze Zone 1.**
- [x] **Chat 2 — Zone 2A (Kotlin Intake & Resolution):** Build `share_receiver` + `mediastore_resolver` (3-tier lookup) + basic `MethodChannel` test hook.
  - *Done when:* Sharing 1 image and multiple mixed images delivers real names, `dateModifiedSec`, and `_ID` clues cleanly.
- [x] **Chat 3 — Zone 2B (Kotlin Export & EXIF Safety):** Build `image_exporter` + `exif_writer` (`IS_PENDING`, real-byte WEBP→JPG decode, memory recycling, EXIF write + read-back verify, URI re-check).
  - *Done when:* Misnamed WEBP exports as real JPG in `Pictures/<Folder>/` with verified EXIF dates and zero crashes. **Freeze Zone 2.**
- [x] **Chat 4 — Zone 3A (Flutter Bridge & Home):** Build `bridge_client` + `home_screen` (waiting state, preset chips, custom subfolder name + recent chips).
  - *Done when:* App receives Share intent cleanly and passes timing settings + folder name.
- [x] **Chat 5 — Zone 3B (Preview & Audit UI):** Build `dry_run_screen` + `audit_screen` (warning badges, Approve gate, progress display, Copy Log).
  - *Done when:* Dry Run writes 0 files before Approve, Approve writes & verifies batch, Audit shows exact counts. **Freeze Zone 3.**
- [x] **Chat 6 — V1 Device Lock:** Real-device test on Infinix Smart 8 (burst WEBP + disguised JPG + corrupt file test → copy `Pictures/<Folder>/` to Windows and confirm viewing order). **Passed on device 2026-12-15** (owner side-by-side compare: burst anime sequence sorted correctly); backup `v1-working` saved, **V1 Frozen**.
  - *Done when:* All tests pass. Save backup **`v1-working`** and **Freeze V1.**

## V2: Safe Upgrades (One Piece at a Time After `v1-working`)
- [ ] ~~**V2.1:** Full SAF Folder Browser (`ACTION_OPEN_DOCUMENT_TREE`).~~ *(DEFERRED — Keep for later, skipped for now)*
- [x] **V2.2:** Preserve GPS (On/Off) toggle + Custom typed timing numbers. *Device-proven + frozen 2026-12-15 (owner phone test clean).*
- [x] **V2.3:** PNG & Keep Original Format export options + JPG Quality slider. *Device-proven + frozen 2026-12-16 (owner phone test clean).*
- [x] **V2.4:** Settings persistence across restarts + honest interrupted-batch notice + truthful audit summary. *Device-proven + frozen 2026-12-16 (owner phone test clean).*
- [x] **V2.5:** Video support (only after proving real MP4 `CreateDate` UTC writing & read-back). *Device-proven + frozen 2026-12-16 (owner Infinix Smart 8 test clean: clean MP4 export, no corruption, identical byte size, Solid Explorer shows assigned date). **V2 Track 100% COMPLETE** at tag `v2-complete`; V2.1 remains deferred.*
- [ ] **V2.6:** Display limiters (Phase C) + preview card redesign — filename stem limiter 5/7/10/15+Custom+Full (extension intact, display-only), preview limiter 5/7/15/20+Custom+Full, cleaner shorter Dry Run/Home cards. *Built out of order at owner request 2026-12-15 (before V2.1–V2.5); tick + freeze only after device proof.*