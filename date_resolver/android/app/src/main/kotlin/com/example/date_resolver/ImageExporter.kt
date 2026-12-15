package com.example.date_resolver

import android.content.ContentResolver
import android.content.ContentValues
import android.content.Context
import android.net.Uri
import android.os.Environment
import android.provider.MediaStore
import java.io.File
import java.io.FileInputStream
import java.io.IOException

data class ExportFileLog(
    val originalName: String,
    val targetName: String,
    val status: String,
    val errorCode: String?,
    val reason: String?,
) {
    fun toMap(): Map<String, Any?> = mapOf(
        "originalName" to originalName,
        "targetName" to targetName,
        "status" to status,
        "errorCode" to errorCode,
        "reason" to reason,
    )
}

object ImageExporter {
    fun exportBatch(
        context: Context,
        targetFolderName: String,
        items: List<Map<String, Any?>>,
        onProgress: ((current: Int, total: Int) -> Unit)? = null,
    ): Map<String, Any?> {
        val folder = targetFolderName.trim().ifEmpty { "DateResolver" }
        val logs = ArrayList<ExportFileLog>(items.size)
        var succeeded = 0; var warning = 0; var failed = 0

        items.forEachIndexed { index, raw ->
            val result = exportSingle(context, folder, raw)
            logs.add(result)
            when (result.status) { "success" -> succeeded++; "warning" -> warning++; else -> failed++ }
            onProgress?.invoke(index + 1, items.size)
        }

        return mapOf(
            "succeededCount" to succeeded,
            "warningCount" to warning,
            "failedCount" to failed,
            "fileLogs" to logs.map { it.toMap() },
        )
    }

    private fun exportSingle(
        context: Context,
        folderName: String,
        item: Map<String, Any?>,
    ): ExportFileLog {
        val uriStr = item["uriString"] as? String ?: ""
        val targetName = item["targetName"] as? String ?: "export.jpg"
        val originalName = item["originalName"] as? String ?: targetName
        val assignedSec = (item["assignedTimeSec"] as? Number)?.toLong() ?: 0L
        val preserveGps = (item["preserveGps"] as? Boolean) ?: false
        val requestedFormat = item["exportFormat"] as? String
        val jpgQuality = ((item["jpgQuality"] as? Number)?.toInt() ?: 90).coerceIn(1, 100)

        if (uriStr.isBlank() || assignedSec <= 0L) {
            return ExportFileLog(originalName, targetName, "failed", "ERR_BAD_INPUT", "Missing URI or time")
        }

        val sourceUri = Uri.parse(uriStr)
        val resolver = context.contentResolver
        if (!isReadable(resolver, sourceUri)) {
            return ExportFileLog(originalName, targetName, "failed", "ERR_PERMISSION_DENIED", "Cannot read original file")
        }

        val sniffed = ImageHeaderSniffer.sniff(resolver, sourceUri)
        val effective = ExportFormatHelper.resolve(requestedFormat, sniffed.realFormatHint, sniffed.isAnimated, targetName)

        val tempFile = File(context.cacheDir, "tmp_${System.currentTimeMillis()}_$targetName")
        val outcome = ExportFormatHelper.writeToTemp(context, resolver, sourceUri, effective, jpgQuality, tempFile)
        if (!outcome.ok) {
            tempFile.delete()
            return ExportFileLog(originalName, targetName, "failed", outcome.errorCode, outcome.reason)
        }

        // EXIF strict only for JPG; best-effort PNG/WEBP, skipped for
        // animated byte-copies (bytes stay exact; dates via MediaStore).
        if (effective.tryExif && !ExifWriter.writeAndVerify(tempFile, assignedSec) && effective.strictExif) {
            tempFile.delete()
            return ExportFileLog(originalName, targetName, "failed", "ERR_EXIF_FAILED", "EXIF write or verify failed")
        }

        if (effective.byteCopy && !preserveGps && effective.tryExif) {
            ExportFormatHelper.stripGpsBestEffort(tempFile)
        }
        // Byte-copies already carry source GPS; only encoded outputs need a copy.
        val gpsWarning = if (effective.byteCopy) null else GpsExifHelper.copyGpsIfNeeded(resolver, sourceUri, tempFile, preserveGps)
        return publishToMediaStore(context, folderName, tempFile, originalName, targetName, assignedSec, gpsWarning, effective.mimeType, effective.strictExif)
    }

    private fun publishToMediaStore(
        context: Context,
        folder: String,
        tempFile: File,
        origName: String,
        targetName: String,
        timeSec: Long,
        gpsWarning: String?,
        mimeType: String,
        strictExif: Boolean,
    ): ExportFileLog {
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.Images.Media.DISPLAY_NAME, targetName)
            put(MediaStore.Images.Media.MIME_TYPE, mimeType)
            put(MediaStore.Images.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/$folder/")
            put(MediaStore.Images.Media.IS_PENDING, 1)
            put(MediaStore.Images.Media.DATE_TAKEN, timeSec * 1000L)
            put(MediaStore.Images.Media.DATE_MODIFIED, timeSec)
        }

        var newUri: Uri? = null
        try {
            newUri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                ?: throw IOException("MediaStore insert failed")

            var bytesWritten = 0L
            resolver.openOutputStream(newUri)?.use { out ->
                FileInputStream(tempFile).use { bytesWritten = it.copyTo(out) }
            } ?: throw IOException("Failed to write to MediaStore")

            if (bytesWritten <= 0L) {
                throw IOException("Write to MediaStore produced 0 bytes")
            }

            // Strict EXIF read-back only for JPG; other formats may drop
            // EXIF legitimately (dates carried by MediaStore + file time).
            val exifVerified = ExifWriter.verifyUri(resolver, newUri, timeSec)
            if (strictExif && !exifVerified) {
                throw IOException("EXIF verification failed after write")
            }

            val publishValues = ContentValues().apply { put(MediaStore.Images.Media.IS_PENDING, 0) }
            resolver.update(newUri, publishValues, null, null)
            val mtimeIssue = ExifWriter.applyAndVerifyFileTime(context, resolver, newUri, folder, targetName, timeSec)
            return when {
                mtimeIssue != null -> ExportFileLog(origName, targetName, "warning", "WARN_FILE_TIME_FAILED", listOfNotNull(mtimeIssue, gpsWarning).joinToString("; "))
                gpsWarning != null -> ExportFileLog(origName, targetName, "warning", "WARN_GPS_FAILED", gpsWarning)
                else -> ExportFileLog(origName, targetName, "success", null, null)
            }
        } catch (e: Exception) {
            newUri?.let { try { resolver.delete(it, null, null) } catch (_: Exception) {} }
            return ExportFileLog(origName, targetName, "failed", "ERR_EXPORT_FAILED", e.message ?: "Export error")
        } finally {
            if (tempFile.exists()) tempFile.delete()
        }
    }

    private fun isReadable(resolver: ContentResolver, uri: Uri): Boolean {
        return try {
            resolver.openInputStream(uri)?.use { true } ?: false
        } catch (_: Exception) {
            false
        }
    }
}