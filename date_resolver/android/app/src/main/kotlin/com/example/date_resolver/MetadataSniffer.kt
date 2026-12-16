package com.example.date_resolver

import android.content.ContentUris
import android.content.Context
import android.net.Uri
import android.provider.MediaStore
import androidx.exifinterface.media.ExifInterface

/**
 * V3.1 intake enrichment (chained after VideoIntakeHelper, so the
 * 188-line MediaStoreResolver stays untouched). Read-only: sniffs
 * embedded media dates beside the filesystem/MediaStore dates.
 * Photos: EXIF DateTimeOriginal/DateTimeDigitized/GPS date stamp.
 * Videos: MP4/MOV mvhd creation via Mp4CreationSniffer (seekable
 * descriptor, no temp copy; best-effort null on any failure).
 * Adds: embeddedDateTimeOriginalSec, embeddedDateTimeDigitizedSec,
 * embeddedGpsDateStamp (raw string), embeddedMediaCreatedSec,
 * dateAddedSec. Every failure degrades to null, never throws.
 */
object MetadataSniffer {
    fun enrich(context: Context, resolved: List<Map<String, Any?>>): List<Map<String, Any?>> =
        resolved.map { enrichOne(context, it) }

    private fun enrichOne(context: Context, item: Map<String, Any?>): Map<String, Any?> {
        val uri = (item["uriString"] as? String)?.let { runCatching { Uri.parse(it) }.getOrNull() }
        val mediaStoreId = (item["mediaStoreId"] as? Number)?.toLong()
        val isVideo = item["isVideo"] as? Boolean ?: false
        var dateTimeOriginal: Long? = null
        var dateTimeDigitized: Long? = null
        var gpsDateStamp: String? = null
        var mediaCreated: Long? = null
        if (uri != null) {
            if (isVideo) {
                mediaCreated = Mp4CreationSniffer.sniffMediaCreatedSec(context, uri)
            } else {
                val photo = sniffPhoto(context, uri)
                dateTimeOriginal = photo.dateTimeOriginalSec
                dateTimeDigitized = photo.dateTimeDigitizedSec
                gpsDateStamp = photo.gpsDateStamp
            }
        }
        return item + mapOf(
            "embeddedDateTimeOriginalSec" to dateTimeOriginal,
            "embeddedDateTimeDigitizedSec" to dateTimeDigitized,
            "embeddedGpsDateStamp" to gpsDateStamp,
            "embeddedMediaCreatedSec" to mediaCreated,
            "dateAddedSec" to queryDateAddedSec(context, uri, mediaStoreId, isVideo)
        )
    }

    private data class PhotoDates(val dateTimeOriginalSec: Long?, val dateTimeDigitizedSec: Long?, val gpsDateStamp: String?)

    private fun sniffPhoto(context: Context, uri: Uri): PhotoDates {
        val empty = PhotoDates(null, null, null)
        return try {
            context.contentResolver.openInputStream(uri)?.use { stream ->
                val exif = ExifInterface(stream)
                PhotoDates(
                    ExifDateParser.parseToEpochSec(
                        exif.getAttribute(ExifInterface.TAG_DATETIME_ORIGINAL),
                        exif.getAttribute(ExifInterface.TAG_OFFSET_TIME_ORIGINAL)
                    ),
                    ExifDateParser.parseToEpochSec(
                        exif.getAttribute(ExifInterface.TAG_DATETIME_DIGITIZED),
                        exif.getAttribute(ExifInterface.TAG_OFFSET_TIME_DIGITIZED)
                    ),
                    ExifDateParser.validGpsDateStamp(exif.getAttribute(ExifInterface.TAG_GPS_DATESTAMP))
                )
            } ?: empty
        } catch (_: Exception) {
            empty
        }
    }

    private fun queryDateAddedSec(context: Context, uri: Uri?, mediaStoreId: Long?, isVideo: Boolean): Long? {
        val resolver = context.contentResolver
        val column = MediaStore.Images.Media.DATE_ADDED
        val candidates = listOfNotNull(
            uri,
            mediaStoreId?.let { id ->
                val base = if (isVideo) MediaStore.Video.Media.EXTERNAL_CONTENT_URI else MediaStore.Images.Media.EXTERNAL_CONTENT_URI
                ContentUris.withAppendedId(base, id)
            }
        )
        for (candidate in candidates) {
            val sec = queryColumnSec(resolver, candidate, column)
            if (sec != null) return sec
        }
        return null
    }

    private fun queryColumnSec(resolver: android.content.ContentResolver, uri: Uri, column: String): Long? =
        try {
            resolver.query(uri, arrayOf(column), null, null, null)?.use { cursor ->
                if (!cursor.moveToFirst()) null else {
                    val idx = cursor.getColumnIndex(column)
                    if (idx < 0 || cursor.isNull(idx)) null else normalizeSec(cursor.getLong(idx))
                }
            }
        } catch (_: Exception) {
            null
        }

    private fun normalizeSec(value: Long): Long? = when {
        value <= 0L -> null
        value > 10_000_000_000L -> value / 1000L
        else -> value
    }
}
