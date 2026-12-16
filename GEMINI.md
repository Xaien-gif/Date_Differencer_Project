# GEMINI.md — Master Rules for Date Resolver

You are building **Date Resolver**, an Android 13 utility app using **Dart + Flutter** with a **Kotlin native bridge** (target device: Infinix Smart 8, Android 13 / XOS 13).
Follow these **7 Project Rules** strictly. Write explanations in plain English.

## The 7 Core Engineering Rules
1. **Single File Responsibility (150–170 Lines Max):** Every source file must do ONE clear job and stay strictly under **150–170 lines**. If a file nears 170 lines, STOP and split it cleanly. Keep `MainActivity.kt` tiny.
2. **Strict 3-Zone Boundaries:** Never mix these three zones:
   - **Zone 1 (Pure Dart Logic):** Sorting, timeline math, collision naming. Zero Flutter UI, zero Android or file I/O.
   - **Zone 2 (Kotlin Android Bridge):** Share intents, 3-tier MediaStore lookup, real-byte image decoding, JPG export, EXIF writing/verification, thumbnails, SAF ingestion.
   - **Zone 3 (Flutter UI):** Thin screens, settings, preview, audit display, and MethodChannel client. Zero math or file logic.
3. **Freeze Working Code:** Once a file or zone passes its tests, mark it **FROZEN** in `HANDOFF.md`. Never rewrite or touch frozen files during unrelated tasks unless fixing a proven bug with owner approval.
4. **Contract Thinking:** Zones communicate ONLY using the fixed data shapes in `HANDOFF.md` / `ARCHITECTURE.md`. Never send raw bitmaps across the main bridge, leak Android URIs into Zone 1, or hide math inside Zone 3.
5. **Incremental Milestone Discipline:** Build ONLY the single active milestone in `HANDOFF.md`. Write and verify one small file at a time (skeleton first, edge cases second).
6. **Debugging by Hypothesis:** Before editing code for any bug, state the **likely root cause in 2–3 plain-English sentences** based on logs/tests. Never blindly guess-edit files.
7. **AI Task Narrowing & Session Handoff:** Work strictly on today's milestone. Before ending a session, update `HANDOFF.md` with what changed, real test results, frozen files, and the next single task.

## Non-Negotiable Safety Laws
- **Originals Are Sacred:** Strict read-only on source files. Never rename, edit, move, delete, or overwrite originals.
- **Dry Run Gate:** Never write any export file before the user taps **Approve** on the preview screen.
- **Safe Publishing (`IS_PENDING`):** Write new exports as pending (`IS_PENDING = 1`), verify read-back and size, then publish (`IS_PENDING = 0`). Clean up only incomplete files this app created.
- **Memory & Battery Guard:** Process one image/video at a time, recycle bitmaps immediately, downsample oversized images and micro-thumbnails, and show active foreground progress so XOS 13 does not kill jobs silently.
- **No Fake Results:** Never claim a feature works until its matching test runs and passes. If two documents disagree, STOP and ask the owner before coding.

## Commit Naming (V2–V4 Onward)
- **V2 onward only** — all old V1 commit messages stay untouched exactly as-is; never rename or rewrite them.
- Use a clean, consistent format: `V4.x (<Short Topic>): <clear plain-English summary>`
- Examples: `V4.0 (Docs): archive V3 history and initialize V4 UI redesign roadmap` · `V4.1 (UI): modern slider Home layout and persistent 4-folder presets`

## File Map (Where Truth Lives)
*(Note: The rulebook files below live inside `RuleBook Folder/`.)*
- `GEMINI.md` — Rules and safety laws (read every session).
- `RuleBook Folder/HANDOFF.md` — Current checkpoint and today's task (read & update every session).
- `RuleBook Folder/ARCHITECTURE.md` — Module map, exact timeline formula, and zone contracts (read when wiring or starting a zone).
- `RuleBook Folder/DECISIONS.md` — Permanent locked scope and edge-case rules (check before proposing changes).
- `RuleBook Folder/ROADMAP.md` — V1, V2, V3, and V4 milestone plans.
- **STRICT ARCHIVE RULE:** DO NOT read `RuleBook Folder/HISTORY_V1.md`, `RuleBook Folder/HISTORY_V2.md`, or `RuleBook Folder/HISTORY_V3.md` during session intake. They are archive files only. Never inspect them unless the owner gives explicit permission.