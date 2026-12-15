package com.example.date_resolver

import android.content.ContentResolver
import android.content.ContentValues
import android.content.Context
import android.net.Uri
import android.os.Environment
import android.provider.MediaStore
import android.provider.OpenableColumns
import java.io.File
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream

/**
 * V2.5 Part 2 lossless video export. Originals are sacred: bytes are
 * stream-copied verbatim (opened read-only, never decoded/re-encoded)
 * into a pending MediaStore Video row under Pictures/<folder>/, copied
 * size must equal source size, MP4/MOV header dates are patched +
 * verified in place, other containers warn honestly. One file at a time.
 */
object VideoExporter {
    private const val COPY_BUFFER = 64 * 1024

    fun exportSingle(context: Context, folderName: String, item: Map<String, Any?>): ExportFileLog {
        val uriStr = item["uriString"] as? String ?: ""
        val targetName = item["targetName"] as? String ?: "video.mp4"
        val originalName = item["originalName"] as? String ?: targetName
        val assignedSec = (item["assignedTimeSec"] as? Number)?.toLong() ?: 0L
        if (uriStr.isBlank() || assignedSec <= 0L) {
            return ExportFileLog(originalName, targetName, "failed", "ERR_BAD_INPUT", "Missing URI or time")
        }
        val sourceUri = Uri.parse(uriStr)
        val resolver = context.contentResolver
        if (!isReadable(resolver, sourceUri)) {
            return ExportFileLog(originalName, targetName, "failed", "ERR_PERMISSION_DENIED", "Cannot read original file")
        }
        return try {
            exportVideo(context, resolver, sourceUri, folderName, originalName, targetName, assignedSec)
        } catch (e: Exception) {
            ExportFileLog(originalName, targetName, "failed", "ERR_EXPORT_FAILED", e.message ?: "Export error")
        }
    }

    private fun exportVideo(
        context: Context, resolver: ContentResolver, sourceUri: Uri, folder: String,
        origName: String, targetName: String, timeSec: Long,
    ): ExportFileLog {
        val sourceMime = try { resolver.getType(sourceUri)?.lowercase() } catch (_: Exception) { null }
        val kind = VideoFormatClassifier.classify(sourceMime, targetName, null) ?: VideoFormatClassifier.OTHER
        val mimeType = if (VideoFormatClassifier.isVideoMime(sourceMime)) {
            VideoFormatClassifier.fromMime(sourceMime)?.mimeType ?: sourceMime!!
        } else kind.mimeType
        val inputSize = querySize(resolver, sourceUri)
        val values = ContentValues().apply {
            put(MediaStore.Video.Media.DISPLAY_NAME, targetName)
            put(MediaStore.Video.Media.MIME_TYPE, mimeType)
            put(MediaStore.Video.Media.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/$folder/")
            put(MediaStore.Video.Media.IS_PENDING, 1)
            put(MediaStore.Video.Media.DATE_TAKEN, timeSec * 1000L)
            put(MediaStore.Video.Media.DATE_MODIFIED, timeSec)
        }
        val newUri = resolver.insert(MediaStore.Video.Media.EXTERNAL_CONTENT_URI, values)
            ?: throw IOException("MediaStore insert failed")
        try {
            val copied = streamCopy(resolver, sourceUri, newUri)
            if (copied <= 0L) throw IOException("Copy produced 0 bytes")
            if (inputSize > 0L && copied != inputSize) {
                deleteQuietly(resolver, newUri)
                return ExportFileLog(origName, targetName, "failed", "ERR_VIDEO_SIZE_MISMATCH", "Copied $copied of $inputSize bytes")
            }
            val warn = patchOrWarn(resolver, newUri, folder, targetName, timeSec, copied, kind)
            resolver.update(newUri, ContentValues().apply { put(MediaStore.Video.Media.IS_PENDING, 0) }, null, null)
            val mtimeIssue = FileTimeHelper.applyAndVerifyFileTime(context, resolver, newUri, folder, targetName, timeSec)
            return when {
                warn != null -> ExportFileLog(origName, targetName, "warning", warn.first, listOfNotNull(warn.second, mtimeIssue).joinToString("; "))
                mtimeIssue != null -> ExportFileLog(origName, targetName, "warning", "WARN_FILE_TIME_FAILED", mtimeIssue)
                else -> ExportFileLog(origName, targetName, "success", null, null)
            }
        } catch (e: Exception) {
            deleteQuietly(resolver, newUri)
            throw e
        }
    }

    /** MP4/MOV: patch + verify header dates. Others: honest warning. */
    private fun patchOrWarn(
        resolver: ContentResolver, newUri: Uri, folder: String, targetName: String,
        timeSec: Long, copiedBytes: Long, kind: VideoKind,
    ): Pair<String, String>? {
        if (!kind.isMp4Container) {
            return "WARN_VIDEO_NO_MP4_HEADER" to "No MP4 header dates in ${kind.hint}; MediaStore + file-time dates only"
        }
        val file = resolveOutputFile(resolver, newUri, folder, targetName)
        val patched = file.exists() && try { Mp4BoxDatePatcher.patchDates(file, timeSec) } catch (_: Exception) { false }
        return if (patched && file.length() == copiedBytes) null
        else "WARN_VIDEO_PATCH_FAILED" to "MP4 header date patch or verify failed"
    }

    private fun streamCopy(resolver: ContentResolver, source: Uri, dest: Uri): Long {
        val input = resolver.openInputStream(source) ?: throw IOException("Cannot read original file")
        val output = resolver.openOutputStream(dest) ?: throw IOException("Cannot write video file")
        return input.use { ins -> output.use { outs -> copyCounted(ins, outs) } }
    }

    private fun copyCounted(input: InputStream, output: OutputStream): Long {
        val buffer = ByteArray(COPY_BUFFER)
        var total = 0L
        while (true) {
            val count = input.read(buffer)
            if (count < 0) break
            if (count > 0) { output.write(buffer, 0, count); total += count }
        }
        output.flush()
        return total
    }

    private fun resolveOutputFile(resolver: ContentResolver, uri: Uri, folder: String, targetName: String): File {
        val path = try {
            resolver.query(uri, arrayOf(MediaStore.Video.Media.DATA), null, null, null)?.use { c ->
                if (c.moveToFirst()) c.getString(c.getColumnIndex(MediaStore.Video.Media.DATA)) else null
            }
        } catch (_: Exception) { null }
        val pics = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
        return if (!path.isNullOrBlank()) File(path) else File(pics, "$folder/$targetName")
    }

    private fun querySize(resolver: ContentResolver, uri: Uri): Long {
        return try {
            resolver.query(uri, arrayOf(OpenableColumns.SIZE), null, null, null)?.use { c ->
                if (c.moveToFirst() && !c.isNull(0)) c.getLong(0) else 0L
            } ?: 0L
        } catch (_: Exception) { 0L }
    }

    private fun deleteQuietly(resolver: ContentResolver, uri: Uri) {
        try { resolver.delete(uri, null, null) } catch (_: Exception) { }
    }

    private fun isReadable(resolver: ContentResolver, uri: Uri): Boolean {
        return try { resolver.openInputStream(uri)?.use { true } ?: false } catch (_: Exception) { false }
    }
}
