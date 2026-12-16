# 🕒 Date Resolver

**Fix scrambled photo and video dates. Get your media back in the right order.**

Date Resolver is an offline Android app that fixes incorrectly ordered photos and videos, especially when downloading multiple files quickly or transferring them between devices.

### 📌 Release Information

* **GitHub Release:** v1.0.0 — First Public Release
* **App Version:** v1.0.0
* **Platform:** Android 13+
* **APK Size:** Approximately 48.5 MB
* **Built with:** Flutter and native Android
* **Tested on:** Infinix Smart 8 (XOS 13)
* **Internet:** Not required



## 🤔 Why Date Resolver?

Imagine downloading **50 anime images from TikTok in just 10 seconds**. That's approximately five images every second!

Android may give those five images the exact same save time, making it difficult for Gallery apps and file managers to know which came first.

For example:



|Image|Before|After (1-second Step)|
|-|-|-|
|Anime\_01|12:00:00|12:00:00|
|Anime\_02|12:00:00|12:00:01|
|Anime\_03|12:00:00|12:00:02|
|Anime\_04|12:00:00|12:00:03|
|Anime\_05|12:00:00|12:00:04|



Instead of five images sharing the same save time, Date Resolver gives each one its own place in the timeline!

Other problems it helps solve:

* 💻 File dates changing after transferring photos to a PC.
* 🖼️ WEBP images disguised as JPG or PNG files.
* 🔄 Different dates appearing in Gallery apps and file managers.

It corrects both internal media dates and outside file dates, then refreshes Android's media library to help keep everything organized.



## ✨ Key Features

### 🧠 Smart Date Restoration



* **Original Photo Dates:** Uses the real camera date when available.
* **Download Order Recovery:** Uses Android's saved file order and file selection order to help reconstruct the correct sequence.
* **Unique Times:** Separates files downloaded within the same second.
* **Session Detection:** Recognizes pauses between separate groups of downloads.



### ⏱️ Custom Timeline Controls

One of Date Resolver's most important features!

When several files share the same save time, they need to be separated into a sensible order. Date Resolver uses three settings to organize those files and distinguish separate download sessions.



|Setting|Default|What it does|
|-|-:|-|
|**Step**|1 second|Adds time between consecutive files in the same group.|
|**Pause**|30 seconds|Helps recognize when one download group ends and another begins.|
|**Gap**|3 minutes|Keeps separate download sessions apart to prevent their corrected times from overlapping.|





**Example:** Five images all have the same original save time of `12:00:00`. With the default 1-second Step, they become `12:00:00`, `12:00:01`, `12:00:02`, `12:00:03`, and `12:00:04`.



**💡 Recommended for beginners:** Keep all three settings at their default values. They provide a ready-to-use starting point for organizing your media. You don't need to understand or adjust them to use Date Resolver.

You can customize them later when you understand how they affect your Photos \& Videos order.

Available ranges:

* Step: 1–60 seconds.
* Pause: Off–5 minutes.
* Gap: Off–30 minutes.

You can use the sliders or enter your own values.



### 📂 Three Ways to Add Your Media

Date Resolver gives you three ways to select the photos and videos you want to fix. Choose the method that best fits your needs.

**1. 📤 Share — Recommended**

The easiest way to fix specific photos and videos.

1. Open your Gallery, Google Photos, or File Manager.
2. Select the photos and videos you want to fix.
3. Tap **Share** and choose **Date Resolver**.
4. Your selected media will be sent directly to the app for processing.

This is particularly useful when fixing a specific collection of downloaded anime images, memes, screenshots, or videos without having to search for them again inside Date Resolver.



**2. 📁 Add Folder**

Use this when you want to process multiple files from the same folder.

1. Open Date Resolver.
2. Tap **Add Folder**.
3. Choose the folder containing your photos and videos.
4. Date Resolver scans the files directly inside that folder.

**Important:** Only the selected folder's top-level files are scanned. Nested folders are safely ignored, so selecting `Pictures/` won't automatically include files from all its other folders.



**3. 🗂️ Add Files**

Use this when you want more control over exactly which files are included.

1. Open Date Resolver.
2. Tap **Add Files**.
3. Browse your device and select the specific photos and videos you need.
4. Add them to your processing list in your preferred selection order.

This is useful when your media is scattered across different folders or you only want to fix a few particular files.

*Both Add Folder and Add Files support up to 300 files per batch.*



### 🖼️ Image Formats \& Conversion

Recognizes actual image formats, even when their file extensions are incorrect.

**Supported:** JPG, PNG, WEBP, HEIC, GIF, BMP, and AVIF.

Choose from three export options:

* **JPG:** Adjustable quality from 1–100 (default: 90).
* **PNG:** Lossless output.
* **Original:** Keeps the original file format.

A warning appears when JPG quality is below 60. Animated images use their first frame when converted.



### 🎬 Video Date Fixing

* Supports MP4, MOV, and other video files.
* Copies videos without re-encoding or reducing quality.
* Fixes and verifies internal creation dates in MP4 and MOV files.
* Warns when formats such as WebM and MKV cannot have their internal dates updated in the same way.
* Checks copied file sizes to help verify that video content remains unchanged.



### 🛡️ Original Files Stay Safe

Your original photos and videos are **never edited, moved, renamed, or deleted**.

Date Resolver creates separate corrected copies in `Pictures/DateResolver/` (or any custom folder you choose).

* **Dry Run Preview:** Nothing is saved until you review the changes and tap **Approve Export**.
* **File Protection:** Duplicate filenames are automatically renamed instead of overwritten.
* **Safe Saving:** Checks exported files before making them visible in your Gallery.



### 👀 Detailed Preview

Before exporting, you can review:

* Small photo thumbnails and video icons.
* Old and new dates.
* Time adjustments such as `+1s` or `+3m`.
* Helpful warning messages.
* Detailed information about internal media dates and Android file dates.

You can also control filename lengths and how many preview cards appear. These settings never exclude files from the actual export.



### 🔐 Privacy \& Metadata

Date Resolver works **100% offline** and requests zero internet permissions.

* No ads, analytics, accounts, tracking, or cloud sync.
* **Preserve GPS Location:** OFF by default. Enable it to keep available location information.
* **Preserve Photo Details:** ON by default. Keeps available camera brand, model, lens, ISO, and shutter information.



### ⚙️ Other Useful Features

* Remembers your settings after restarting the app.
* Saves up to 6 recent destination folders.
* Processes large photos one at a time to reduce memory pressure.
* Provides an **Export Audit** showing Succeeded, Warnings, and Failed counts.
* Includes an **Open Gallery** button after exporting.



## 📲 Installation

1. Visit the [**GitHub Releases**](https://github.com/Xaien-gif/Date_Differencer_Project/releases) page.
2. Download `app-release.apk`.
3. Open the downloaded APK on Android 13 or later.
4. Allow installation from unknown sources if Android asks.
5. Install and open Date Resolver.



## 🚀 How to Use

Just follow five simple steps:

1. **Add Media:** Share files, select a folder, or choose individual files.
2. **Adjust Settings:** Choose your timeline settings, output format, and destination folder. Beginners are recommended to keep the default timeline values.
3. **Preview:** Tap **Review Dry Run** and check the changes.
4. **Export:** Tap **Approve Export** to save your corrected copies.
5. **Finish:** Check the results and tap **Open Gallery** or **Done**.

Your original files remain untouched!

\---

## 💜 About Date Resolver

Date Resolver was created to solve one simple but frustrating problem: **keeping downloaded and transferred photos and videos in the correct order.**

Whether you're collecting anime images, saving memes, organizing photography, or transferring media to your PC, Date Resolver helps restore order to your collection.

**Your media, back in the right order.** 💜

