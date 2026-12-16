package com.example.date_resolver

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import android.util.Log

/** One user-picked document (V3.4 multi-file pick). Pure data. */
data class PickedDoc(
    val uriString: String,
    val mimeType: String?,
    val displayName: String?,
)

/** Prepared picks: capped [picked] plus the supported pre-cap total. */
data class PickedPrepareResult(
    val picked: List<PickedDoc>,
    val totalFound: Int,
) {
    val isTruncated: Boolean get() = totalFound > picked.size
}

/**
 * V3.4 helpers for ACTION_OPEN_DOCUMENT multi-picks: URI extraction
 * (clipData first, then single data), best-effort persistable grants
 * (providers may refuse — never crash), per-URI type/name lookup, and
 * the pure [preparePicked] pipeline (dedupe by URI keeping first,
 * strict [FolderScanner.isSupportedMedia] filter, user pick order
 * preserved as incomingOrder, 300-file cap). Originals stay
 * read-only; URIs/names are never logged — counts only.
 */
object DocumentPickHelper {
    private const val TAG = "DocumentPickHelper"

    /** All picked URIs in user pick order; empty when data is null. */
    fun extractUris(data: Intent?): List<Uri> {
        if (data == null) return emptyList()
        val clip = data.clipData
        if (clip != null && clip.itemCount > 0) {
            return (0 until clip.itemCount).mapNotNull { clip.getItemAt(it).uri }
        }
        return listOfNotNull(data.data)
    }

    /**
     * Best-effort persistable read grant for one picked URI. Only
     * attempted when the result intent offers it; any refusal is
     * ignored so third-party SAF providers never crash the flow
     * (the session grant still covers the immediate scan/preview).
     */
    fun takePersistableSafely(context: Context, intent: Intent?, uri: Uri) {
        try {
            if (intent != null &&
                (intent.flags and Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION) != 0
            ) {
                context.contentResolver.takePersistableUriPermission(
                    uri, Intent.FLAG_GRANT_READ_URI_PERMISSION,
                )
            }
        } catch (_: SecurityException) {
            // Provider refused persistence: session grant still applies.
        } catch (_: Exception) {
            // Best-effort only; processing continues either way.
        }
    }

    /**
     * Background-thread glue: provider MIME type + display name per
     * picked URI. Either may be null for lazy providers; the strict
     * filter's extension fallback covers that case downstream.
     */
    fun collectPicked(context: Context, uris: List<Uri>): List<PickedDoc> =
        uris.map { uri ->
            val mime = try {
                context.contentResolver.getType(uri)
            } catch (_: Exception) {
                null
            }
            val name = try {
                context.contentResolver.query(
                    uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null,
                )?.use { cursor ->
                    if (cursor.moveToFirst()) cursor.getString(0) else null
                }
            } catch (_: Exception) {
                null
            }
            PickedDoc(uri.toString(), mime, name)
        }.also {
            Log.i(TAG, "Picked documents probed: count=${it.size}")
        }

    /** Pure pipeline: dedupe (first wins), filter, cap. Order kept. */
    fun preparePicked(raw: List<PickedDoc>): PickedPrepareResult {
        val seen = HashSet<String>()
        val supported = raw.filter { doc ->
            seen.add(doc.uriString) &&
                FolderScanner.isSupportedMedia(doc.mimeType, doc.displayName)
        }
        return PickedPrepareResult(
            supported.take(FolderScanner.MAX_FOLDER_ITEMS),
            supported.size,
        )
    }

    /** Resolver entries in pick order; incomingOrder = pick index. */
    fun toEntries(picked: List<PickedDoc>): List<SharedUriEntry> =
        picked.mapIndexed { index, doc ->
            SharedUriEntry(
                incomingOrder = index,
                uri = Uri.parse(doc.uriString),
                mimeTypeHint = doc.mimeType?.trim()?.lowercase(),
            )
        }

    /** Folder-tree picker intent (V3.3): plain OPEN_DOCUMENT_TREE. */
    fun folderIntent(): Intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
    }

    /**
     * Multi-file picker intent (V3.4): any openable document with
     * multiple selection; MIME types steer providers to media while
     * the strict post-filter in [preparePicked] makes final calls.
     */
    fun filesIntent(): Intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
        addCategory(Intent.CATEGORY_OPENABLE)
        type = "*/*"
        putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/*", "video/*"))
        putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        addFlags(Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION)
    }

    /** Exact bridge enrichment chain (frozen Zone 2 reused as-is). */
    fun enrichAll(context: Context, entries: List<SharedUriEntry>) =
        MetadataSniffer.enrich(
            context,
            VideoIntakeHelper.enrich(
                context,
                MediaStoreResolver.resolveAll(context, entries),
            ),
        )
}
