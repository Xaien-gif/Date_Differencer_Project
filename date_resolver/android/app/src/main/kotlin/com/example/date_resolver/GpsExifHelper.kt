package com.example.date_resolver

import android.content.ContentResolver
import android.net.Uri
import android.util.Log
import androidx.exifinterface.media.ExifInterface
import java.io.File

/**
 * V2.2 GPS copy: reads whichever GPS EXIF tags exist on the source image
 * and writes them onto the freshly exported JPG, then verifies read-back.
 *
 * Returns a warning reason only when the source actually had GPS tags but
 * copying/verifying them failed. Returns null (silent success) when GPS
 * preservation is OFF, when the source has no GPS tags (e.g. WEBP/PNG or a
 * photo taken with location off), or when the source stream cannot be read
 * as EXIF at all.
 */
object GpsExifHelper {
    private const val TAG = "GpsExifHelper"

    private val GPS_TAGS = listOf(
        ExifInterface.TAG_GPS_LATITUDE,
        ExifInterface.TAG_GPS_LATITUDE_REF,
        ExifInterface.TAG_GPS_LONGITUDE,
        ExifInterface.TAG_GPS_LONGITUDE_REF,
        ExifInterface.TAG_GPS_ALTITUDE,
        ExifInterface.TAG_GPS_ALTITUDE_REF,
        ExifInterface.TAG_GPS_TIMESTAMP,
        ExifInterface.TAG_GPS_DATESTAMP,
        ExifInterface.TAG_GPS_PROCESSING_METHOD,
    )

    fun copyGpsIfNeeded(
        resolver: ContentResolver,
        sourceUri: Uri,
        targetFile: File,
        preserveGps: Boolean,
    ): String? {
        if (!preserveGps) return null
        val gps = readGps(resolver, sourceUri)
        if (gps.isNullOrEmpty()) return null
        return try {
            val exif = ExifInterface(targetFile)
            gps.forEach { (tag, value) -> exif.setAttribute(tag, value) }
            exif.saveAttributes()
            if (verifyGps(targetFile, gps)) {
                null
            } else {
                "GPS copy or verify failed"
            }
        } catch (e: Exception) {
            Log.e(TAG, "GPS copy failed for ${targetFile.name}", e)
            "GPS copy or verify failed"
        }
    }

    private fun readGps(resolver: ContentResolver, sourceUri: Uri): Map<String, String>? {
        return try {
            resolver.openInputStream(sourceUri)?.use { input ->
                val exif = ExifInterface(input)
                GPS_TAGS.mapNotNull { tag ->
                    exif.getAttribute(tag)
                        ?.trimEnd('\u0000')
                        ?.takeIf { it.isNotEmpty() }
                        ?.let { tag to it }
                }.toMap()
            }
        } catch (e: Exception) {
            Log.d(TAG, "No readable EXIF GPS on source", e)
            null
        }
    }

    private fun verifyGps(targetFile: File, expected: Map<String, String>): Boolean {
        return try {
            val exif = ExifInterface(targetFile)
            expected.all { (tag, value) ->
                exif.getAttribute(tag)?.trimEnd('\u0000') == value
            }
        } catch (e: Exception) {
            Log.e(TAG, "GPS verify failed for ${targetFile.name}", e)
            false
        }
    }
}
