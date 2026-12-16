package com.example.date_resolver

import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

/**
 * Pure-Java EXIF date parsing (no Android APIs, JVM-unit-testable).
 * Accepts EXIF "yyyy:MM:dd HH:mm:ss" values in the 1980..2100 window.
 * A valid OffsetTime* ("+HH:mm" / "-HH:mm") wins; anything else
 * (missing/malformed offset) falls back to the device local timezone.
 * Invalid values return null so callers fall back cleanly.
 */
object ExifDateParser {
    private const val MIN_YEAR = 1980
    private const val MAX_YEAR = 2100
    private val OFFSET_REGEX = Regex("^([+-])(\\d{2}):(\\d{2})$")

    fun parseToEpochSec(value: String?, offset: String?): Long? {
        val text = value?.trim().orEmpty()
        if (text.length != 19) return null
        val year = text.substring(0, 4).toIntOrNull() ?: return null
        if (year < MIN_YEAR || year > MAX_YEAR) return null
        val formatter = SimpleDateFormat("yyyy:MM:dd HH:mm:ss", Locale.US).apply {
            isLenient = false
            timeZone = offsetTimeZone(offset) ?: TimeZone.getDefault()
        }
        val date = try {
            formatter.parse(text)
        } catch (_: Exception) {
            null
        } ?: return null
        val sec = date.time / 1000L
        return sec.takeIf { it > 0L }
    }

    /** Validates a GPS date stamp ("yyyy:MM:dd"); returns it trimmed, or null. */
    fun validGpsDateStamp(value: String?): String? {
        val text = value?.trim().orEmpty()
        if (text.length != 10) return null
        val year = text.substring(0, 4).toIntOrNull() ?: return null
        if (year < MIN_YEAR || year > MAX_YEAR) return null
        val formatter = SimpleDateFormat("yyyy:MM:dd", Locale.US).apply { isLenient = false }
        val date = try {
            formatter.parse(text)
        } catch (_: Exception) {
            null
        } ?: return null
        return text.takeIf { formatter.format(date) == text }
    }

    private fun offsetTimeZone(offset: String?): TimeZone? {
        val match = OFFSET_REGEX.matchEntire(offset?.trim().orEmpty()) ?: return null
        val hours = match.groupValues[2].toInt()
        val minutes = match.groupValues[3].toInt()
        if (hours > 23 || minutes > 59) return null
        val sign = if (match.groupValues[1] == "-") "-" else "+"
        return TimeZone.getTimeZone("GMT$sign%02d:%02d".format(hours, minutes))
    }
}
