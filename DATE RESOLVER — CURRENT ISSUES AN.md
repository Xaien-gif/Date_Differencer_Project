# DATE RESOLVER — CURRENT ISSUES AND IMPROVEMENTS

Act as a Senior Flutter Engineer and Android Systems Architect working on my existing Date Resolver application.

I am currently focusing on core functionality, reliability, and information presentation. I will redesign the overall UI later.

I have attached screenshots showing my current application and preview interface. Use them as visual references.

Please investigate and improve the following issues.

### 1. Strange Gallery Behavior

When I select images in my Android Gallery and share them with Date Resolver, the Gallery seems to remain behind or behave strangely, almost like a ghost screen inside Date Resolver.

I want Date Resolver to handle the entire workflow independently once the user shares files with it.

Expected behavior:

Gallery → Select Images → Share → Date Resolver → Process → Finish / Exit → Phone Home Screen.

After finishing or closing Date Resolver, I want to return to the Android Home screen, just like closing an app or pressing the phone's Home button.

I do NOT want to return to Gallery automatically.

If I manually tap Gallery afterward, it should open normally, without strange overlapping screens or unexpected navigation.

Inspect the existing Android Activity, task management, and share-intent behavior. Identify the actual cause before changing anything.

### 2. Preserve Original Source Order

The numbered indicator beside each filename, such as #001, #002, and #003, represents the original source order of the selected files.

Preserve this information separately from the final chronological ordering.

Do not confuse original source order with the final resolved order.

Investigate why some source information, including MediaStore IDs and original ordering, appears to disappear after processing.

Preserve useful historical information wherever technically possible.

### 3. Improve Date Readability

Currently, dates appear in generic numerical formats.

I want readable dates such as:

December 14, 2026 · 07:40:03 AM

Use month names and 12-hour time with AM/PM.

Keep the underlying timestamps accurate and machine-readable. Respect the device timezone and preserve seconds.

### 4. Improve Metadata Presentation

The current preview contains labels such as:

FileName, Actual Webp, DateModifiedSec, ID, Format, Animated.

I want these presented in a cleaner, more professional, and easier-to-understand way.

Consider:

- Filename
- Source Order
- Original Time
- Resolved Time
- Modified Time
- Source ID
- Source Format → Output Format
- Timeline Adjustment
- Warnings, when applicable

Remove unnecessary information from the primary view when appropriate, but retain useful technical details.

### 5. Filename Display Limiter

Long filenames occupy too much space on narrow phones.

Add a user-configurable filename display limit with:

- Presets such as 20, 30, 40, and 60 characters
- Manual number input
- Full filename option
- Ellipsis truncation

This must affect display only, never the actual filename or exported file.

### 6. Preview Display Limiter

Add a setting allowing users to control how many files appear in the preview.

Include:

- Presets such as 10, 20, 30, and 50 files
- Manual number input
- Full preview option
- Clear indication of displayed files versus total files

Example: Showing 20 of 150 files.

This must NOT limit actual processing, exporting, or audit generation.

### 7. Correct Preview Ordering

The preview currently appears to display numbered entries in a scrambled order.

Investigate why this happens.

The files should already appear in the correct final chronological order before the user approves processing.

Ensure deterministic ordering and correct numbering.

Do not merely rearrange the displayed numbers while leaving the underlying processing order incorrect.

### 8. Additional Lightweight Features

Recommend a few useful features that are relatively easy to implement and improve the application without unnecessarily increasing its complexity.

### Engineering Instructions

Inspect the existing code before implementation.

Identify the actual problems, their root causes, relevant files, and the safest solutions.

Preserve existing functionality, protect original files, avoid unnecessary dependencies, and minimize architectural disruption.

First provide a concise audit and implementation plan. Wait for my approval before implementing.

Inspect → Diagnose → Propose → Implement → Verify.