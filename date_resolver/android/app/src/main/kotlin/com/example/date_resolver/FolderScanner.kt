package com.example.date_resolver

import android.content.Context
import android.net.Uri
import android.provider.DocumentsContract
import android.util.Log

/** One top-level SAF child document (V3.3). Pure data: JVM-testable. */
data class FolderCandidate(
    val documentId: String,
    val displayName: String,
    val mimeType: String?,
)

/** Sorted, deduped, capped scan output. [totalFound] counts every
 *  supported top-level file before the cap; [isTruncated] is derived. */
data class FolderScanResult(
    val candidates: List<FolderCandidate>,
    val totalFound: Int,
) {
    val isTruncated: Boolean get() = totalFound > candidates.size
}

/**
 * V3.3 top-level-only SAF folder scan (no recursion, by owner decision:
 * picking Pictures/ must never swallow Pictures/DateResolver/).
 *
 * Queries DocumentsContract child documents on the caller's background
 * thread, keeps only strict-whitelisted image/video MIME types (with an
 * extension fallback only when the provider MIME is null/unknown or
 * application/octet-stream), dedupes by documentId, sorts by
 * (displayName lowercase, documentId) so same-second tie-breaking in
 * TimelineSorter (which falls through to incomingOrder) is
 * deterministic, then caps at [MAX_FOLDER_ITEMS]. Originals are only
 * ever read. File names/URIs are never logged — counts only.
 */
object FolderScanner {
    private const val TAG = "FolderScanner"
    const val MAX_FOLDER_ITEMS = 300
    private const val DIR_MIME = "vnd.android.document/directory"

    // Mirrors MediaStoreResolver image hints + VideoFormatClassifier videos.
    private val SUPPORTED_MIMES = setOf(
        "image/jpeg", "image/jpg", "image/png", "image/webp", "image/gif",
        "image/heic", "image/heif", "image/avif", "image/bmp", "image/x-ms-bmp",
        "video/mp4", "video/quicktime", "video/webm", "video/x-matroska",
        "video/mkv", "video/3gpp", "video/x-msvideo", "video/avi",
    )
    private val IMAGE_EXTENSIONS = setOf(
        ".jpg", ".jpeg", ".png", ".webp", ".gif", ".heic", ".heif", ".avif", ".bmp",
    )
    private const val OCTET_STREAM = "application/octet-stream"

    /**
     * Background-thread scan of the picked tree's direct children.
     * Returns the sorted/capped candidates plus the pre-cap total.
     */
    fun scan(context: Context, treeUri: Uri): FolderScanResult {
        val childrenUri = DocumentsContract.buildChildDocumentsUriUsingTree(
            treeUri, DocumentsContract.getTreeDocumentId(treeUri),
        )
        val projection = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
        )
        val raw = ArrayList<FolderCandidate>()
        context.contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
            val idCol = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DOCUMENT_ID)
            val nameCol = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_DISPLAY_NAME)
            val mimeCol = cursor.getColumnIndex(DocumentsContract.Document.COLUMN_MIME_TYPE)
            while (cursor.moveToNext()) {
                val docId = if (idCol >= 0) cursor.getString(idCol) else null
                if (docId.isNullOrEmpty()) continue
                raw.add(
                    FolderCandidate(
                        documentId = docId,
                        displayName = if (nameCol >= 0) cursor.getString(nameCol) ?: "" else "",
                        mimeType = if (mimeCol >= 0) cursor.getString(mimeCol) else null,
                    ),
                )
            }
        }
        val result = prepare(raw)
        Log.i(
            TAG,
            "Folder scan done: loaded=${result.candidates.size} " +
                "totalFound=${result.totalFound} truncated=${result.isTruncated}",
        )
        return result
    }

    /** Child document URIs for the capped candidates, in scan order. */
    fun toEntries(treeUri: Uri, candidates: List<FolderCandidate>): List<SharedUriEntry> =
        candidates.mapIndexed { index, candidate ->
            SharedUriEntry(
                incomingOrder = index,
                uri = DocumentsContract.buildDocumentUriUsingTree(treeUri, candidate.documentId),
                mimeTypeHint = candidate.mimeType?.trim()?.lowercase(),
            )
        }

    /** Pure pipeline: drop directories, filter, dedupe, sort, cap. */
    internal fun prepare(raw: List<FolderCandidate>): FolderScanResult {
        val seen = HashSet<String>()
        val supported = raw.filter { candidate ->
            candidate.mimeType?.trim()?.lowercase() != DIR_MIME &&
                seen.add(candidate.documentId) &&
                isSupportedMedia(candidate.mimeType, candidate.displayName)
        }
        val sorted = supported.sortedWith(
            compareBy<FolderCandidate> { it.displayName.lowercase() }
                .thenBy { it.documentId },
        )
        return FolderScanResult(sorted.take(MAX_FOLDER_ITEMS), sorted.size)
    }

    /**
     * Strict whitelist rule: any informative provider MIME decides alone
     * (a PDF named `photo.jpg` is still rejected); the extension
     * whitelist is consulted only when MIME is null/blank or
     * application/octet-stream from a lazy provider.
     */
    internal fun isSupportedMedia(mime: String?, displayName: String?): Boolean {
        val normalized = mime?.trim()?.lowercase()
        if (!normalized.isNullOrEmpty() && normalized != OCTET_STREAM) {
            return normalized in SUPPORTED_MIMES
        }
        val extension = VideoFormatClassifier.extensionOf(displayName)
        return extension in IMAGE_EXTENSIONS ||
            VideoFormatClassifier.fromExtension(extension) != null
    }
}
