package com.example.date_resolver

import android.content.ContentResolver
import android.content.Context
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Environment
import android.provider.MediaStore
import android.util.Log
import androidx.exifinterface.media.ExifInterface
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import kotlin.math.abs

data class ExifTimestamp(
    val dateTime: String,
    val offsetTime: String,
)

object ExifWriter {
    private const val TAG = "ExifWriter"

    fun formatTimestamp(assignedTimeSec: Long): ExifTimestamp {
        require(assignedTimeSec > 0L) { "assignedTimeSec must be positive" }
        val timeMs = assignedTimeSec * 1000L
        val tz = TimeZone.getDefault()
        val formatter = SimpleDateFormat("yyyy:MM:dd HH:mm:ss", Locale.US).apply {
            timeZone = tz
        }
        val offsetMs = tz.getOffset(timeMs)
        val sign = if (offsetMs >= 0) "+" else "-"
        val totalMinutes = abs(offsetMs) / 60_000
        val offsetStr = String.format(
            Locale.US,
            "%s%02d:%02d",
            sign,
            totalMinutes / 60,
            totalMinutes % 60,
        )
        return ExifTimestamp(
            dateTime = formatter.format(Date(timeMs)),
            offsetTime = offsetStr,
        )
    }

    fun writeAndVerify(jpgFile: File, assignedTimeSec: Long): Boolean {
        val expected = formatTimestamp(assignedTimeSec)
        return try {
            val exif = ExifInterface(jpgFile)
            exif.setAttribute(ExifInterface.TAG_DATETIME_ORIGINAL, expected.dateTime)
            exif.setAttribute(ExifInterface.TAG_DATETIME_DIGITIZED, expected.dateTime)
            exif.setAttribute(ExifInterface.TAG_DATETIME, expected.dateTime)
            exif.setAttribute(ExifInterface.TAG_OFFSET_TIME_ORIGINAL, expected.offsetTime)
            exif.setAttribute(ExifInterface.TAG_OFFSET_TIME, expected.offsetTime)
            exif.setAttribute(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL.toString(),
            )
            exif.saveAttributes()
            verifyFile(jpgFile, expected)
        } catch (e: Exception) {
            Log.e(TAG, "Failed writing EXIF to ${jpgFile.name}", e)
            false
        }
    }

    fun verifyFile(jpgFile: File, expected: ExifTimestamp): Boolean {
        return try {
            matchesExpected(ExifInterface(jpgFile), expected)
        } catch (e: Exception) {
            Log.e(TAG, "Failed verifying EXIF file", e)
            false
        }
    }

    fun verifyUri(resolver: ContentResolver, uri: Uri, assignedTimeSec: Long): Boolean {
        val expected = formatTimestamp(assignedTimeSec)
        return try {
            resolver.openInputStream(uri)?.use { input ->
                matchesExpected(ExifInterface(input), expected)
            } ?: false
        } catch (e: Exception) {
            Log.e(TAG, "Failed verifying EXIF URI", e)
            false
        }
    }

    // Sets outside mtime after publish, then lets MediaScanner rebuild the read-only DATE_MODIFIED.
    // Warning only if the file date itself fails; MediaStore mismatch is log-only (filename only).
    @Suppress("DEPRECATION")
    fun applyAndVerifyFileTime(context: Context, resolver: ContentResolver, uri: Uri, folder: String, targetName: String, assignedTimeSec: Long): String? {
        val targetMs = assignedTimeSec * 1000L
        val issues = ArrayList<String>()
        val pics = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
        val path = resolveDataPath(resolver, uri) ?: File(pics, "$folder/$targetName").path
        val file = File(path)
        if (!file.exists()) {
            issues += "Outside file date not set: exported file not found"
        } else {
            var threw = false
            val setOk = try {
                file.setLastModified(targetMs)
            } catch (e: Exception) {
                threw = true
                issues += "setLastModified threw ${e.javaClass.simpleName}: ${e.message}"
                false
            }
            val latch = CountDownLatch(1)
            try {
                MediaScannerConnection.scanFile(context, arrayOf(path), null) { _, _ -> latch.countDown() }
                if (!latch.await(2, TimeUnit.SECONDS)) Log.w(TAG, "Media scan timed out for $targetName")
            } catch (e: Exception) {
                Log.w(TAG, "Media scan failed for $targetName: ${e.javaClass.simpleName}")
            }
            val actualMs = file.lastModified()
            if (!setOk && !threw) {
                issues += "File.setLastModified returned false (file date ${actualMs / 1000}s, expected $assignedTimeSec s)"
            } else if (setOk && abs(actualMs - targetMs) > 1000L) {
                issues += "Outside file date mismatch (file date ${actualMs / 1000}s, expected $assignedTimeSec s)"
            }
        }
        val storedSec = queryDateModifiedSec(resolver, uri)
        if (storedSec == null || abs(storedSec - assignedTimeSec) > 1L) {
            Log.w(TAG, "MediaStore DATE_MODIFIED not synced for $targetName ($storedSec s, expected $assignedTimeSec s)")
        }
        if (issues.isEmpty()) return null
        val reason = issues.joinToString("; ")
        Log.w(TAG, "File time not verified for $targetName: $reason")
        return reason
    }

    @Suppress("DEPRECATION")
    private fun resolveDataPath(resolver: ContentResolver, uri: Uri): String? {
        return try {
            resolver.query(uri, arrayOf(MediaStore.Images.Media.DATA), null, null, null)?.use { c ->
                if (c.moveToFirst()) c.getString(c.getColumnIndex(MediaStore.Images.Media.DATA)) else null
            }?.takeIf { it.isNotBlank() }
        } catch (_: Exception) {
            null
        }
    }

    private fun queryDateModifiedSec(resolver: ContentResolver, uri: Uri): Long? {
        return try {
            resolver.query(uri, arrayOf(MediaStore.Images.Media.DATE_MODIFIED), null, null, null)?.use { c ->
                if (c.moveToFirst()) c.getLong(c.getColumnIndex(MediaStore.Images.Media.DATE_MODIFIED)) else null
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun matchesExpected(exif: ExifInterface, expected: ExifTimestamp): Boolean {
        val originalDate = exif.getAttribute(ExifInterface.TAG_DATETIME_ORIGINAL)
        val mainDate = exif.getAttribute(ExifInterface.TAG_DATETIME)
        return originalDate == expected.dateTime || mainDate == expected.dateTime
    }
}