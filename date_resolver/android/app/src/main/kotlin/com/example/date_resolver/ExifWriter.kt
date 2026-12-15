package com.example.date_resolver

import android.content.ContentResolver
import android.content.Context
import android.net.Uri
import android.util.Log
import androidx.exifinterface.media.ExifInterface
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone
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
            exif.setAttribute(ExifInterface.TAG_OFFSET_TIME_DIGITIZED, expected.offsetTime)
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

    // Chat 8 outside file-time logic lives in FileTimeHelper; this entry point is
    // kept unchanged so existing callers keep the exact same behaviour.
    fun applyAndVerifyFileTime(context: Context, resolver: ContentResolver, uri: Uri, folder: String, targetName: String, assignedTimeSec: Long): String? {
        return FileTimeHelper.applyAndVerifyFileTime(context, resolver, uri, folder, targetName, assignedTimeSec)
    }

    private fun matchesExpected(exif: ExifInterface, expected: ExifTimestamp): Boolean {
        val originalDate = exif.getAttribute(ExifInterface.TAG_DATETIME_ORIGINAL)
        val digitizedDate = exif.getAttribute(ExifInterface.TAG_DATETIME_DIGITIZED)
        val mainDate = exif.getAttribute(ExifInterface.TAG_DATETIME)
        val originalOffset = exif.getAttribute(ExifInterface.TAG_OFFSET_TIME_ORIGINAL)
        val digitizedOffset = exif.getAttribute(ExifInterface.TAG_OFFSET_TIME_DIGITIZED)
        val mainOffset = exif.getAttribute(ExifInterface.TAG_OFFSET_TIME)
        return originalDate == expected.dateTime &&
            digitizedDate == expected.dateTime &&
            mainDate == expected.dateTime &&
            originalOffset == expected.offsetTime &&
            digitizedOffset == expected.offsetTime &&
            mainOffset == expected.offsetTime
    }
}