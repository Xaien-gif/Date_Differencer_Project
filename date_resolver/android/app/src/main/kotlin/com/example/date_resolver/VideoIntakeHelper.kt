package com.example.date_resolver

import android.content.Context
import android.net.Uri
import android.util.Log

/**
 * V2.5 Part 2 intake enrichment: MediaStoreResolver (frozen) knows only
 * images, so the bridge post-processes its maps here. For video items we
 * add `isVideo`, `mimeType`, and a sniffed/MIME `realFormatHint`; image
 * maps are returned unchanged (photo path stays byte-identical).
 * Read-only peek of the first bytes only — never writes the source.
 */
object VideoIntakeHelper {
    private const val TAG = "VideoIntakeHelper"
    private const val PEEK_BYTES = 16

    private val MP4_BRANDS = setOf(
        "isom", "iso2", "iso3", "iso4", "iso5", "iso6",
        "mp41", "mp42", "avc1", "dash", "mmp4",
    )

    fun enrich(context: Context, resolved: List<Map<String, Any?>>): List<Map<String, Any?>> {
        return resolved.map { enrichOne(context, it) }
    }

    private fun enrichOne(context: Context, item: Map<String, Any?>): Map<String, Any?> {
        val uriStr = item["uriString"] as? String ?: return item
        val name = item["originalName"] as? String ?: ""
        val uri = try {
            Uri.parse(uriStr)
        } catch (_: Exception) {
            return item
        }
        val mime = safeMime(context, uri)
        val sniffedHint = sniffVideoHint(context, uri)
        if (!VideoFormatClassifier.isVideo(mime, name, sniffedHint)) return item

        val kind = VideoFormatClassifier.classify(mime, name, sniffedHint)
            ?: VideoFormatClassifier.OTHER
        Log.i(TAG, "Video intake: ${kind.hint} (${item["incomingOrder"]})")
        return item + mapOf(
            "isVideo" to true,
            "mimeType" to (mime ?: kind.mimeType),
            "realFormatHint" to kind.hint,
        )
    }

    private fun safeMime(context: Context, uri: Uri): String? {
        return try {
            context.contentResolver.getType(uri)?.lowercase()
        } catch (_: Exception) {
            null
        }
    }

    /**
     * Header peek: ISO-BMFF `ftyp` brand -> MP4/MOV, EBML magic -> null
     * here (WebM vs MKV is decided by MIME/extension in the classifier).
     */
    private fun sniffVideoHint(context: Context, uri: Uri): String? {
        val bytes = try {
            context.contentResolver.openInputStream(uri)?.use { input ->
                val buffer = ByteArray(PEEK_BYTES)
                var total = 0
                while (total < PEEK_BYTES) {
                    val count = input.read(buffer, total, PEEK_BYTES - total)
                    if (count <= 0) break
                    total += count
                }
                buffer.copyOf(total)
            } ?: ByteArray(0)
        } catch (_: Exception) {
            ByteArray(0)
        }
        if (bytes.size >= 12 && ascii(bytes, 4, 4) == "ftyp") {
            val brand = ascii(bytes, 8, 4)
            return when {
                brand == "qt  " -> "MOV"
                brand == "M4V " || brand in MP4_BRANDS -> "MP4"
                else -> null // unknown BMFF brand: fall back to MIME/ext
            }
        }
        return null
    }

    private fun ascii(b: ByteArray, start: Int, len: Int): String =
        String(b, start, len, Charsets.US_ASCII)
}
