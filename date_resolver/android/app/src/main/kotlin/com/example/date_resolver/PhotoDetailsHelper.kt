package com.example.date_resolver

import android.content.ContentResolver
import android.net.Uri
import androidx.exifinterface.media.ExifInterface
import java.io.File

/**
 * V3.1 camera/shot EXIF copy, mirroring GpsExifHelper semantics.
 * Whitelist only: repaired DateTime and OffsetTime families and Orientation are
 * never touched, and GPS tags are NEVER copied here — GPS stays gated
 * solely by preserveGps in GpsExifHelper (privacy separation).
 * Warning returned only when the source had tags but copy/verify failed.
 */
object PhotoDetailsHelper {
    val CAMERA_TAGS = listOf(
        ExifInterface.TAG_MAKE, ExifInterface.TAG_MODEL,
        ExifInterface.TAG_LENS_MAKE, ExifInterface.TAG_LENS_MODEL,
        ExifInterface.TAG_LENS_SPECIFICATION,
        ExifInterface.TAG_ISO_SPEED_RATINGS, ExifInterface.TAG_PHOTOGRAPHIC_SENSITIVITY,
        ExifInterface.TAG_EXPOSURE_TIME, ExifInterface.TAG_F_NUMBER,
        ExifInterface.TAG_APERTURE_VALUE, ExifInterface.TAG_MAX_APERTURE_VALUE,
        ExifInterface.TAG_FOCAL_LENGTH, ExifInterface.TAG_FOCAL_LENGTH_IN_35MM_FILM,
        ExifInterface.TAG_EXPOSURE_PROGRAM, ExifInterface.TAG_EXPOSURE_MODE,
        ExifInterface.TAG_METERING_MODE, ExifInterface.TAG_EXPOSURE_BIAS_VALUE,
        ExifInterface.TAG_LIGHT_SOURCE, ExifInterface.TAG_FLASH,
        ExifInterface.TAG_WHITE_BALANCE, ExifInterface.TAG_COLOR_SPACE,
        ExifInterface.TAG_DIGITAL_ZOOM_RATIO, ExifInterface.TAG_SUBJECT_DISTANCE,
        ExifInterface.TAG_SCENE_CAPTURE_TYPE, ExifInterface.TAG_CONTRAST,
        ExifInterface.TAG_SATURATION, ExifInterface.TAG_SHARPNESS,
        ExifInterface.TAG_SENSING_METHOD
    )

    private val FORBIDDEN_PREFIXES = listOf("DateTime", "OffsetTime", "GPS")

    /** Safety net for tests/future edits: whitelist must never gain a forbidden tag. */
    fun whitelistIsSafe(): Boolean =
        CAMERA_TAGS.none { tag -> FORBIDDEN_PREFIXES.any { tag.startsWith(it) } || tag == ExifInterface.TAG_ORIENTATION }

    fun readCameraTags(resolver: ContentResolver, sourceUri: Uri): Map<String, String> =
        try {
            resolver.openInputStream(sourceUri)?.use { readCameraTags(ExifInterface(it)) } ?: emptyMap()
        } catch (_: Exception) {
            emptyMap()
        }

    private fun readCameraTags(exif: ExifInterface): Map<String, String> =
        CAMERA_TAGS.mapNotNull { tag ->
            val value = exif.getAttribute(tag)?.trimEnd('\u0000')?.trim().orEmpty()
            if (value.isEmpty()) null else tag to value
        }.toMap()

    fun copyIfNeeded(
        resolver: ContentResolver,
        sourceUri: Uri,
        targetFile: File,
        preservePhotoDetails: Boolean
    ): String? {
        if (!preservePhotoDetails) return null
        val tags = readCameraTags(resolver, sourceUri)
        if (tags.isEmpty()) return null
        return try {
            val exif = ExifInterface(targetFile)
            tags.forEach { (tag, value) -> exif.setAttribute(tag, value) }
            exif.saveAttributes()
            if (verifyCameraTags(targetFile, tags)) null else "Photo details could not be fully preserved."
        } catch (_: Exception) {
            "Photo details could not be preserved."
        }
    }

    private fun verifyCameraTags(targetFile: File, expected: Map<String, String>): Boolean {
        val exif = ExifInterface(targetFile)
        return expected.all { (tag, value) -> exif.getAttribute(tag)?.trimEnd('\u0000')?.trim() == value }
    }

    /** Best-effort strip for byte-copied files when preserve is OFF. */
    fun stripBestEffort(file: File) {
        try {
            val exif = ExifInterface(file)
            CAMERA_TAGS.forEach { exif.setAttribute(it, null) }
            exif.saveAttributes()
        } catch (_: Exception) {
            // Best effort only; encoded outputs never carry source tags anyway.
        }
    }

    /**
     * Single metadata finish step for ImageExporter (keeps that file small):
     * encoded -> copy photo details (if ON) + GPS (if ON); byte-copy ->
     * strip camera/GPS tags (if OFF) only when EXIF rewriting is safe.
     * Returns the merged warning, or null when nothing went wrong.
     */
    fun finishExport(
        resolver: ContentResolver,
        sourceUri: Uri,
        targetFile: File,
        preserveGps: Boolean,
        preservePhotoDetails: Boolean,
        byteCopy: Boolean,
        tryExif: Boolean
    ): String? {
        val warnings = mutableListOf<String>()
        if (!byteCopy) {
            copyIfNeeded(resolver, sourceUri, targetFile, preservePhotoDetails)?.let { warnings += it }
            GpsExifHelper.copyGpsIfNeeded(resolver, sourceUri, targetFile, preserveGps)?.let { warnings += it }
        } else if (tryExif) {
            if (!preservePhotoDetails) stripBestEffort(targetFile)
            if (!preserveGps) ExportFormatHelper.stripGpsBestEffort(targetFile)
        }
        return warnings.joinToString(" ").ifEmpty { null }
    }
}
