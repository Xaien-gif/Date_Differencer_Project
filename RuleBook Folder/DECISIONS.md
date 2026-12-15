# DECISIONS.md — Locked Decisions & V2 Backlog

*(Rule: Keep history if a decision changes—mark old ones `[REPLACED]`, never silently delete.)*

## Locked V1 Scope & Platform Decisions
1. **App Name & Stack [AGREED]:** **Date Resolver**, built with **Dart + Flutter** (UI & pure timeline math) + **Kotlin** (Android 13 native storage/image/EXIF bridge). Target device: Infinix Smart 8 (Android 13 / XOS 13).
2. **V1 Media Scope [AGREED]:**
   - **Inputs:** Any image format/extension (JPG, WEBP, PNG, HEIC, or misnamed extensions like WEBP pretending to be `.jpg`) received via `ACTION_SEND` / `ACTION_SEND_MULTIPLE`.
   - **Outputs:** Export strictly as new **JPG** files.
3. **Export Save Location [AGREED]:** Saves into `Pictures/<ChosenFolderName>/` (default: `DateResolver`). Users can type any subfolder name or tap recent folder chips inside `Pictures/`. Avoids slow SAF permission bugs in V1.
4. **Timeline Default Presets [AGREED]:**
   - Step Offset: default `1s` (presets: 1s, 2s, 3s, 7s, 10s)
   - Session Pause Threshold: default `30s` (presets: 10s, 20s, 30s, 40s, 50s, 60s)
   - Batch Gap: default `3m` (presets: Off, 1m, 2m, 3m, 5m, 7m, 10m)
5. **Timezone & Privacy (GPS) [AGREED]:** Write EXIF `DateTime*` and `OffsetTime*` using the device's current local timezone. Strip private GPS EXIF in V1 by default (re-encoding to JPG cleans old tags safely).
6. **Edge-Case & Safety Policies [AGREED]:**
   - **Dry Run First:** Zero writes until user taps Approve.
   - **URI Re-Check:** Verify Android read permission right before exporting; if expired (`SecurityException`), skip item, log reason, continue batch.
   - **Animated WEBP/GIF:** Convert first frame only and tag with `Animated First-Frame` warning badge.
   - **Duplicate Names:** Check collisions *after* `.jpg` conversion and auto-rename (`photo_1.jpg`, `photo_2.jpg`).
   - **Corrupt/Partial Files:** Skip failed file, log exact error code/reason, continue batch.

## Strictly Deferred to V2 (Build ONLY After V1 Backup `v1-working` Is Frozen)
- **Videos:** Lossless copy + verified internal MP4 `CreateDate` (`mvhd`/`tkhd` UTC header writer + independent read-back check; never trust `MediaMuxer` alone).
- **Extra Formats:** PNG and "Keep Original Format" (with explicit warning if WEBP drops EXIF).
- **Preserve GPS Toggle:** Optional switch to copy GPS coordinates when present.
- **Full Folder Browser:** Android SAF (`ACTION_OPEN_DOCUMENT_TREE`) picker to browse anywhere outside `Pictures/`.
- **Custom Numeric Inputs & Crash Recovery:** User-typed custom timers and saving Dry Run/Audit state across OS process death.

## Future Backlog (Post-V2.2 / V3)
- **Use EXIF DateTimeOriginal When Available:** Optional date anchor — use the source image's EXIF `DateTimeOriginal` when present. *(Recorded for later, post-V2.2/V3.)*
- **Preserve Camera Metadata Toggle:** Optional "Preserve Camera Metadata (Make/Model/ISO/Lens)" toggle. *(Recorded for later, post-V2.2/V3.)*