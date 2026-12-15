package com.example.date_resolver

import android.content.ContentResolver
import android.content.Context
import android.graphics.Bitmap
import android.net.Uri
import android.util.Log
import androidx.exifinterface.media.ExifInterface
import java.io.File
import java.io.FileOutputStream

/** Effective output encoding for one export item (V2.3). */
data class EffectiveExport(
    val mimeType: String,
    val compressFormat: Bitmap.CompressFormat?,
    val byteCopy: Boolean,
    val strictExif: Boolean,
    val tryExif: Boolean,
)

data class EncodeOutcome(val ok: Boolean, val errorCode: String? = null, val reason: String? = null)

/**
 * V2.3 format resolution + encoding. JPG is encoded at the requested
 * quality with strict EXIF (V1 behaviour). PNG is encoded losslessly
 * with best-effort EXIF. Keep Original re-encodes JPG/PNG and byte-copies
 * everything else (WEBP/GIF/HEIC/AVIF/BMP) so bytes/animation survive;
 * animated byte-copies are left byte-exact (timeline still guaranteed by
 * MediaStore DATE_TAKEN/DATE_MODIFIED + FileTimeHelper at publish).
 */
object ExportFormatHelper {
    private const val TAG = "ExportFormatHelper"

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

    fun resolve(
        requestedWire: String?,
        hint: String?,
        isAnimated: Boolean,
        targetName: String,
    ): EffectiveExport {
        return when (requestedWire?.trim()?.lowercase()) {
            "png" -> pngEncode()
            "keeporiginal", "keep_original", "keep" ->
                resolveKeep(hint, isAnimated, targetName)
            else -> jpegEncode() // jpg + missing/unknown = V1 default
        }
    }

    private fun resolveKeep(hint: String?, isAnimated: Boolean, targetName: String): EffectiveExport {
        return when (hint?.trim()?.uppercase()) {
            "JPG", "JPEG" -> jpegEncode()
            "PNG" -> if (isAnimated) byteCopy("image/png", true) else pngEncode()
            "WEBP" -> byteCopy("image/webp", isAnimated)
            "GIF" -> byteCopy("image/gif", isAnimated)
            "HEIC", "HEIF" -> byteCopy("image/heic", isAnimated)
            "AVIF" -> byteCopy("image/avif", isAnimated)
            "BMP" -> byteCopy("image/bmp", isAnimated)
            else -> keepFromExtension(extensionOf(targetName), isAnimated)
        }
    }

    private fun keepFromExtension(ext: String, isAnimated: Boolean): EffectiveExport {
        return when (ext) {
            ".png" -> if (isAnimated) byteCopy("image/png", true) else pngEncode()
            ".webp" -> byteCopy("image/webp", isAnimated)
            ".gif" -> byteCopy("image/gif", isAnimated)
            ".heic", ".heif" -> byteCopy("image/heic", isAnimated)
            ".avif" -> byteCopy("image/avif", isAnimated)
            ".bmp" -> byteCopy("image/bmp", isAnimated)
            else -> jpegEncode()
        }
    }

    private fun jpegEncode() =
        EffectiveExport("image/jpeg", Bitmap.CompressFormat.JPEG, false, strictExif = true, tryExif = true)

    private fun pngEncode() =
        EffectiveExport("image/png", Bitmap.CompressFormat.PNG, false, strictExif = false, tryExif = true)

    private fun byteCopy(mimeType: String, isAnimated: Boolean) =
        EffectiveExport(mimeType, null, byteCopy = true, strictExif = false, tryExif = !isAnimated)

    private fun extensionOf(targetName: String): String {
        val dot = targetName.lastIndexOf('.')
        return if (dot > 0 && dot < targetName.length - 1) {
            targetName.substring(dot).lowercase()
        } else {
            ""
        }
    }

    /** Writes the encoded (or byte-copied) image bytes to [tempFile]. */
    fun writeToTemp(
        context: Context,
        resolver: ContentResolver,
        sourceUri: Uri,
        effective: EffectiveExport,
        quality: Int,
        tempFile: File,
    ): EncodeOutcome {
        if (effective.byteCopy) {
            return if (copyOriginalBytes(resolver, sourceUri, tempFile)) {
                EncodeOutcome(ok = true)
            } else {
                EncodeOutcome(false, "ERR_COPY_FAILED", "Failed to copy original bytes")
            }
        }
        val bitmap = ImageDecodeHelper.decodeSafely(context, sourceUri)
            ?: return EncodeOutcome(
                false,
                "ERR_DECODE_FAILED",
                ImageDecodeHelper.lastError ?: "Failed to decode image bytes",
            )
        val format = effective.compressFormat ?: Bitmap.CompressFormat.JPEG
        val encodeQuality = if (format == Bitmap.CompressFormat.PNG) 100 else quality.coerceIn(1, 100)
        val compressed = try {
            FileOutputStream(tempFile).use { bitmap.compress(format, encodeQuality, it) }
        } finally {
            bitmap.recycle()
        }
        return if (compressed) {
            EncodeOutcome(ok = true)
        } else {
            EncodeOutcome(false, "ERR_COMPRESS_FAILED", "Image encode failed")
        }
    }

    private fun copyOriginalBytes(resolver: ContentResolver, uri: Uri, tempFile: File): Boolean {
        return try {
            val copied = resolver.openInputStream(uri)?.use { input ->
                FileOutputStream(tempFile).use { output -> input.copyTo(output) }
            } ?: 0L
            copied > 0L && tempFile.length() > 0L
        } catch (e: Exception) {
            Log.w(TAG, "Byte copy failed: ${e.message}")
            false
        }
    }

    /**
     * Best-effort GPS removal for byte-copied files when the owner chose
     * "strip GPS": the source bytes would otherwise carry GPS over.
     * Failures are silent (unsupported formats simply keep their bytes);
     * never fails the export.
     */
    fun stripGpsBestEffort(file: File) {
        try {
            val exif = ExifInterface(file)
            GPS_TAGS.forEach { exif.setAttribute(it, null) }
            exif.saveAttributes()
        } catch (e: Exception) {
            Log.w(TAG, "GPS strip skipped for ${file.name}: ${e.message}")
        }
    }
}
