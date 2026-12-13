# ARCHITECTURE.md — System Design, Formula & Contracts

## 1. Three-Zone Module Map (Every Source File 150–170 Lines Max)

### Zone 1: Pure Dart Logic (100% Offline Testable)
1. `media_item_model` — Immutable input/output structs and warning badge enums (`+1s Step`, `+3m Batch Gap`, `Collision Rename`, `WEBP → JPG`, `Animated First-Frame`, `Self-Healed Batch`, `Missing Date Fallback`).
2. `timeline_sorter` — Deterministic sort: primary `dateModifiedSec ASC`, secondary `mediaStoreId ASC` (only when timestamps match and ID exists), final fallback `incomingOrder ASC`.
3. `timeline_calculator` — Exact timeline math engine (formula below).
4. `collision_resolver` — Computes unique `.jpg` target names *after* assuming `.jpg` conversion (`photo.jpg`, `photo_1.jpg`, `photo_2.jpg`).

### Zone 2: Kotlin Android Bridge (Android 13 Native Only)
5. `share_receiver` — Catches `ACTION_SEND` and `ACTION_SEND_MULTIPLE` for images; preserves incoming order index; checks URI read validity.
6. `mediastore_resolver` — Mandatory 3-Tier URI Resolution:
   - **Tier 1:** Direct extraction of MediaStore `_ID` from standard MediaStore or Android Photo Picker URIs.
   - **Tier 2:** If no ID exists, query MediaStore by `DISPLAY_NAME` + `SIZE`.
   - **Tier 3:** Fallback—read directly from `ContentResolver` stream using `incomingOrder` (never reject or crash if MediaStore lookup fails).
7. `image_exporter` — Inspects real file header/bytes (never trusts extension alone; detects disguised WEBP/HEIC/PNG/animated images), decodes 1 image at a time with downsampling guard + `recycle()`, converts to genuine `.jpg` using `MediaStore` `IS_PENDING = 1` in `Pictures/<TargetFolder>/`.
8. `exif_writer` — Writes `DateTimeOriginal`, `DateTimeDigitized`, `DateTime`, and `OffsetTime*` (device local timezone; strips private GPS in V1), reads EXIF back to verify match, verifies `size > 0`, sets `IS_PENDING = 0`, triggers media scan.

### Zone 3: Flutter UI (Thin Display Layer)
9. `bridge_client` — Clean `MethodChannel` messenger between Flutter and Kotlin using fixed error codes (never logs full private paths/URIs).
10. `home_screen` — Waiting screen + share instructions, Step/Pause/Gap preset selectors, recent-folder chips + custom export folder input (default: `DateResolver`).
11. `dry_run_screen` — Shows Original vs Target Name, Original vs Calculated Time, warning badges, and **Approve Export** button.
12. `audit_screen` — Shows exact Succeeded / Warnings / Failed counts, per-file details/reasons, and **Copy Log** button.

## 2. Exact Timeline Reconstruction Formula (Zone 1)
After deterministic sorting:
- **First item:** `assignedTime = originalTime` (if `originalTime <= 0`, use current fallback anchor + `Missing Date Fallback` badge).
- **Remaining items:** `realGap = currentOriginalTime - previousOriginalTime`
  - **Same Session (`realGap < sessionPauseThreshold`):**
    `assignedTime = max(currentOriginalTime, lastAssignedTime + stepOffset)`
  - **New Session (`realGap >= sessionPauseThreshold`):**
    - If **Collision** (`currentOriginalTime <= lastAssignedTime` and `batchGap > 0`):
      `assignedTime = lastAssignedTime + batchGap` *(tag `Batch Gap` / `Self-Healed Batch`)*
    - Else:
      `assignedTime = currentOriginalTime`

## 3. Zone-to-Zone Data Contracts (No Raw Bitmaps Over Bridge)
- **Zone 2 → Zone 3 → Zone 1 (Resolved Inputs):**
  `[{ incomingOrder, uriString, originalName, dateModifiedSec, mediaStoreId, realFormatHint, isAnimated }]`
- **Zone 1 → Zone 3 (Dry Run Plan):**
  `[{ incomingOrder, uriString, originalName, targetName, originalTimeSec, assignedTimeSec, warningBadges[] }]`
- **Zone 3 → Zone 2 (Approved Export Request):**
  `{ targetFolderName, items: [{ uriString, targetName, assignedTimeSec }] }`
- **Zone 2 → Zone 3 (Audit Result):**
  `{ succeededCount, warningCount, failedCount, fileLogs: [{ originalName, targetName, status, errorCode, reason }] }`