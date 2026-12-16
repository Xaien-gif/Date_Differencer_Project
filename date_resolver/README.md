# \# Date\_Differencer\_Project/README.md

# \# Date Resolver — Android Media Timestamp, Burst Order \& Format Fixer

# 

# \*\*Date Resolver\*\* is a lightweight, 100% offline, privacy-first Android 13+ utility (built with Flutter \& native Kotlin) that repairs scrambled photo and video timestamps before you transfer files to a Windows PC, back up to Google Photos, or browse in Gallery apps.

# 

# \---

# 

# \## Why Date Resolver Exists (Problems Solved)

# 

# \- \*\*Fix Identical Timestamps on Rapid Burst Downloads:\*\* When downloading batches of images or videos within the same second (e.g., from browsers, messaging apps, or social media), Android saves them all with identical `DATE\_MODIFIED` timestamps—causing galleries and Windows File Explorer to sort them out of order.

# \- \*\*Preserve True MediaStore Insertion Order:\*\* Uses Android's `MediaStore.\_ID` row order (plus share/pick order fallback) as a deterministic tie-breaker for same-second bursts, keeping sequence order intact across Windows PC USB transfers and Google Photos uploads.

# \- \*\*Detect \& Convert Disguised WEBP Files to Genuine JPG/PNG:\*\* Inspects real file header magic bytes—never trusting `.png` or `.jpg` extensions blindly—to detect disguised WEBP, PNG, JPG, HEIC, GIF, BMP, and AVIF images (including animated first-frame handling) and convert them to genuine JPG (adjustable quality `1–100`), lossless PNG, or Keep Original Format with verified EXIF `DateTimeOriginal`, `DateTimeDigitized`, `DateTime`, and local `OffsetTime\*` tags.

# \- \*\*Lossless MP4/MOV Video Export \& UTC Header Patching:\*\* Stream-copies video bytes verbatim (`inputSize == outputSize` verified, zero re-encoding) while patching `mvhd` and `tkhd` creation/modification UTC timestamps (`+2,082,844,800` QuickTime epoch offset) with independent read-back verification.

# \- \*\*Sync External Filesystem Dates (`File.lastModified`):\*\* Sets the exported file's outside filesystem mtime and runs `MediaScannerConnection.scanFile`, ensuring file managers (like Solid Explorer) and Windows PC transfers sort identically to Gallery apps.

# \- \*\*Smart EXIF Anchoring:\*\* Automatically anchors photos to embedded EXIF `DateTimeOriginal` when valid instead of a copied-today `DATE\_MODIFIED` timestamp.

# 

# \---

# 

# \## Key Features \& Privacy Guarantees

# 

# \- \*\*Originals Are Strictly Read-Only:\*\* Never edits, renames, moves, or deletes source media. Every export writes new files cleanly into `Pictures/<ChosenFolder>/` (default `DateResolver`) using Android `MediaStore` safe pending publishing (`IS\_PENDING = 1` → verified → `IS\_PENDING = 0`).

# \- \*\*Mandatory Dry Run Preview Gate:\*\* Review the exact calculated sequence, `#1, #2...` timestamps, micro-thumbnails, warning badges, and tap any card to inspect raw embedded vs. Android filesystem metadata before a single byte is written.

# \- \*\*100% Offline, Zero Tracking, Zero Ads:\*\* Requests \*\*zero internet permissions\*\*—runs entirely on-device.

# \- \*\*Granular Metadata Privacy:\*\*

# &#x20; - \*\*Preserve GPS location\*\* defaults to \*\*OFF\*\* (strips location tags by default; toggle ON anytime).

# &#x20; - \*\*Preserve photo details\*\* defaults to \*\*ON\*\* (copies camera Make, Model, Lens, ISO, Shutter Speed, Aperture, Focal Length independently of GPS).

# \- \*\*Three Ways to Load Media:\*\*

# &#x20; 1. Share directly from any Gallery or File Manager (`ACTION\_SEND` / `ACTION\_SEND\_MULTIPLE`).

# &#x20; 2. \*\*Add Folder\*\* (SAF `ACTION\_OPEN\_DOCUMENT\_TREE` top-level folder picker, 300-file cap).

# &#x20; 3. \*\*Add Files\*\* (SAF `ACTION\_OPEN\_DOCUMENT` multi-file picker, 300-file cap).

# \- \*\*Smooth Timeline \& Export Controls:\*\*

# &#x20; - Sliders + custom values for \*\*Step\*\* (`1s–60s`), \*\*Session Pause\*\* (`Off–5m`), \*\*Batch Gap\*\* (`Off–30m`).

# &#x20; - Display-only \*\*Filename length\*\* (`5 chars–Full name`) and \*\*Preview files\*\* (`5 files–All files`) limiters.

# &#x20; - Persistent settings and up to \*\*6 recent destination folder presets\*\*.

# &#x20; - \*\*Export Audit\*\* screen with truthful Succeeded / Warnings / Failed counts and an \*\*Open Gallery\*\* shortcut.

# 

# \---

# 

# \## How to Install APK

# 

# 1\. Go to the \*\*\[Releases](../../releases)\*\* page and download the latest `app-release.apk`.

# 2\. Open the downloaded `.apk` file on your Android 13+ phone (tested on \*\*Infinix Smart 8 / XOS 13\*\*).

# 3\. If prompted, tap \*\*Settings\*\* → enable \*\*Allow from this source\*\* for your browser or file manager, then tap \*\*Install\*\*.

# 

# \---

# 

# \## How to Use

# 

# \### Method A: Share from Gallery

# 1\. Open your phone's Gallery or Photos app and select your burst photos or videos.

# 2\. Tap \*\*Share\*\* → select \*\*Date Resolver\*\*.

# 3\. Adjust \*\*Timing Rules\*\* (default `1s` step works great for bursts), choose your \*\*Export Format\*\* (`JPG`, `PNG`, or `Original`), and set your \*\*File Destination\*\* inside `Pictures/`.

# 4\. Tap \*\*Review Dry Run ▶\*\* to verify the timeline and target filenames (tap any card to inspect raw embedded EXIF \& MediaStore fields).

# 5\. Tap \*\*Approve Export\*\*, review the \*\*Export Audit\*\* results, and tap \*\*Open Gallery\*\* or \*\*Done\*\*.

# 

# \### Method B: Add Folder or Add Files Inside the App

# 1\. Open \*\*Date Resolver\*\*.

# 2\. Tap \*\*Add Folder\*\* to scan a folder's top-level photos/videos, or \*\*Add Files\*\* to pick specific files in order (up to 300 items per batch).

# 3\. Review the Dry Run preview and tap \*\*Approve Export\*\* to write the resolved copies into `Pictures/<Folder>/`.

# 

# \---

# 

# \## Architecture Overview

# 

# Date Resolver enforces a strict 3-zone separation:

# \- \*\*Zone 1 (`date\_resolver/lib/zone1/`):\*\* Pure Dart sorting, timeline reconstruction math, export format resolution, and collision renaming (100% offline unit-tested).

# \- \*\*Zone 2 (`date\_resolver/android/.../kotlin/`):\*\* Native Android 13 bridge—3-tier MediaStore URI lookup, header byte sniffing, EXIF \& MP4 box patching, downsampled thumbnails, and SAF ingestion.

# \- \*\*Zone 3 (`date\_resolver/lib/zone3/`):\*\* Material 3 Flutter UI, local-state 60fps sliders, settings persistence, Dry Run preview gate, and Export Audit.

