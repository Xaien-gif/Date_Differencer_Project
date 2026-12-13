package com.example.date_resolver

import android.content.ContentResolver
import android.content.Context
import android.database.Cursor
import android.net.Uri
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.provider.OpenableColumns

private data class DirectUriMeta(
    val displayName: String?,
    val sizeBytes: Long?,
    val cursorId: Long?,
    val dateModifiedSec: Long,
    val mimeType: String?,
)

private data class MediaStoreMatch(
    val id: Long?,
    val displayName: String?,
    val dateModifiedSec: Long,
)

object MediaStoreResolver {
    private const val MEDIA_DOCS_AUTHORITY = "com.android.providers.media.documents"
    private const val COL_DATE_TAKEN = "datetaken"

    fun resolveAll(context: Context, entries: List<SharedUriEntry>): List<Map<String, Any?>> {
        return entries.map { entry -> resolveOne(context, entry) }
    }

    private fun resolveOne(context: Context, entry: SharedUriEntry): Map<String, Any?> {
        val resolver = context.contentResolver
        val direct = queryDirectUri(resolver, entry.uri)

        var mediaStoreId = extractDirectId(context, entry.uri, direct.cursorId)
        var displayName = direct.displayName
        var dateModifiedSec = direct.dateModifiedSec

        // Tier 1: Direct MediaStore _ID lookup for authoritative name/timestamp
        if (mediaStoreId != null) {
            queryMediaStoreRow(
                resolver,
                "${MediaStore.Images.Media._ID} = ?",
                arrayOf(mediaStoreId.toString()),
            )?.let { match ->
                if (displayName.isNullOrBlank()) displayName = match.displayName
                if (match.dateModifiedSec > 0L) dateModifiedSec = match.dateModifiedSec
            }
        }

        // Tier 2: Lookup by DISPLAY_NAME + SIZE when no direct ID was available
        val sizeBytes = direct.sizeBytes ?: 0L
        if (mediaStoreId == null && !displayName.isNullOrBlank() && sizeBytes > 0L) {
            queryMediaStoreRow(
                resolver,
                "${MediaStore.Images.Media.DISPLAY_NAME} = ? AND ${MediaStore.Images.Media.SIZE} = ?",
                arrayOf(displayName, sizeBytes.toString()),
            )?.let { match ->
                mediaStoreId = match.id
                if (dateModifiedSec <= 0L && match.dateModifiedSec > 0L) {
                    dateModifiedSec = match.dateModifiedSec
                }
            }
        }

        // Tier 3: Fallback directly via ContentResolver stream + real-byte header sniff
        val header = ImageHeaderSniffer.sniff(resolver, entry.uri)
        val finalName = sanitizeDisplayName(displayName, entry.uri, entry.incomingOrder)
        val finalFormatHint = header.realFormatHint
            ?: mimeToFormatHint(direct.mimeType ?: entry.mimeTypeHint)

        return mapOf(
            "incomingOrder" to entry.incomingOrder,
            "uriString" to entry.uri.toString(),
            "originalName" to finalName,
            "dateModifiedSec" to dateModifiedSec,
            "mediaStoreId" to mediaStoreId,
            "realFormatHint" to finalFormatHint,
            "isAnimated" to header.isAnimated,
        )
    }

    private fun queryDirectUri(resolver: ContentResolver, uri: Uri): DirectUriMeta {
        return try {
            resolver.query(uri, null, null, null, null)?.use { cursor ->
                if (!cursor.moveToFirst()) return DirectUriMeta(null, null, null, 0L, null)
                DirectUriMeta(
                    displayName = readCursorString(cursor, OpenableColumns.DISPLAY_NAME),
                    sizeBytes = readCursorLong(cursor, OpenableColumns.SIZE),
                    cursorId = readCursorLong(cursor, MediaStore.Images.Media._ID),
                    dateModifiedSec = extractTimestampSec(cursor),
                    mimeType = readCursorString(cursor, MediaStore.MediaColumns.MIME_TYPE)
                        ?: resolver.getType(uri),
                )
            } ?: DirectUriMeta(null, null, null, 0L, resolver.getType(uri))
        } catch (_: Exception) {
            DirectUriMeta(null, null, null, 0L, null)
        }
    }

    private fun extractDirectId(context: Context, uri: Uri, cursorId: Long?): Long? {
        if (uri.authority == MediaStore.AUTHORITY) {
            uri.lastPathSegment?.toLongOrNull()?.takeIf { it > 0L }?.let { return it }
            if (cursorId != null && cursorId > 0L) return cursorId
        }
        if (uri.authority == MEDIA_DOCS_AUTHORITY && DocumentsContract.isDocumentUri(context, uri)) {
            val parts = DocumentsContract.getDocumentId(uri).split(":")
            if (parts.size == 2 && parts[0] == "image") {
                parts[1].toLongOrNull()?.takeIf { it > 0L }?.let { return it }
            }
        }
        return null
    }

    private fun queryMediaStoreRow(
        resolver: ContentResolver,
        selection: String,
        selectionArgs: Array<String>,
    ): MediaStoreMatch? {
        return try {
            val projection = arrayOf(
                MediaStore.Images.Media._ID,
                MediaStore.Images.Media.DISPLAY_NAME,
                MediaStore.Images.Media.DATE_MODIFIED,
                COL_DATE_TAKEN,
            )
            resolver.query(
                MediaStore.Images.Media.EXTERNAL_CONTENT_URI,
                projection,
                selection,
                selectionArgs,
                "${MediaStore.Images.Media.DATE_MODIFIED} ASC",
            )?.use { cursor ->
                if (!cursor.moveToFirst()) return null
                MediaStoreMatch(
                    id = readCursorLong(cursor, MediaStore.Images.Media._ID)?.takeIf { it > 0L },
                    displayName = readCursorString(cursor, MediaStore.Images.Media.DISPLAY_NAME),
                    dateModifiedSec = extractTimestampSec(cursor),
                )
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun extractTimestampSec(cursor: Cursor): Long {
        readCursorLong(cursor, MediaStore.Images.Media.DATE_MODIFIED)?.takeIf { it > 0L }?.let {
            return if (it > 10_000_000_000L) it / 1000L else it
        }
        readCursorLong(cursor, COL_DATE_TAKEN)?.takeIf { it > 0L }?.let { return it / 1000L }
        readCursorLong(cursor, DocumentsContract.Document.COLUMN_LAST_MODIFIED)
            ?.takeIf { it > 0L }
            ?.let { return it / 1000L }
        return 0L
    }

    private fun readCursorString(cursor: Cursor, column: String): String? {
        val idx = cursor.getColumnIndex(column)
        return if (idx >= 0 && !cursor.isNull(idx)) cursor.getString(idx) else null
    }

    private fun readCursorLong(cursor: Cursor, column: String): Long? {
        val idx = cursor.getColumnIndex(column)
        return if (idx >= 0 && !cursor.isNull(idx)) cursor.getLong(idx) else null
    }

    private fun sanitizeDisplayName(rawName: String?, uri: Uri, incomingOrder: Int): String {
        val candidate = rawName?.substringAfterLast('/')?.trim()
        if (!candidate.isNullOrEmpty()) return candidate
        val segment = uri.lastPathSegment?.substringAfterLast('/')?.trim()
        return if (!segment.isNullOrEmpty()) segment else "image_${incomingOrder + 1}"
    }

    private fun mimeToFormatHint(mime: String?): String? {
        return when (mime?.lowercase()) {
            "image/jpeg", "image/jpg" -> "JPG"
            "image/webp" -> "WEBP"
            "image/png" -> "PNG"
            "image/heic", "image/heif" -> "HEIC"
            "image/gif" -> "GIF"
            "image/avif" -> "AVIF"
            "image/bmp", "image/x-ms-bmp" -> "BMP"
            else -> null
        }
    }
}