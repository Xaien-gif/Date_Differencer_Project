package com.example.date_resolver

import android.content.ClipData
import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build

data class SharedUriEntry(
    val incomingOrder: Int,
    val uri: Uri,
    val mimeTypeHint: String?,
)

object ShareReceiver {
    fun extractSharedUris(context: Context, intent: Intent?): List<SharedUriEntry> {
        if (intent == null) return emptyList()
        val action = intent.action ?: return emptyList()
        if (action != Intent.ACTION_SEND && action != Intent.ACTION_SEND_MULTIPLE) {
            return emptyList()
        }

        val resolver = context.contentResolver
        val rawUris = collectRawUris(intent)
        val validEntries = ArrayList<SharedUriEntry>(rawUris.size)

        rawUris.forEachIndexed { index, uri ->
            if (!isSupportedScheme(uri)) return@forEachIndexed
            val mimeType = safeGetMimeType(resolver, uri)
            if (!isAllowedMediaMime(mimeType)) return@forEachIndexed
            if (!isUriReadable(resolver, uri)) return@forEachIndexed

            validEntries.add(
                SharedUriEntry(
                    incomingOrder = index,
                    uri = uri,
                    mimeTypeHint = mimeType,
                ),
            )
        }
        return validEntries
    }

    private fun collectRawUris(intent: Intent): List<Uri> {
        val result = ArrayList<Uri>()
        val seen = HashSet<String>()

        fun addUnique(uri: Uri?) {
            if (uri != null && seen.add(uri.toString())) {
                result.add(uri)
            }
        }

        when (intent.action) {
            Intent.ACTION_SEND -> {
                addUnique(readSingleStreamUri(intent))
                if (result.isEmpty()) {
                    readClipDataUris(intent.clipData).forEach(::addUnique)
                }
            }
            Intent.ACTION_SEND_MULTIPLE -> {
                val streamUris = readMultipleStreamUris(intent)
                if (streamUris.isNotEmpty()) {
                    streamUris.forEach(::addUnique)
                } else {
                    readClipDataUris(intent.clipData).forEach(::addUnique)
                }
            }
        }
        return result
    }

    private fun readSingleStreamUri(intent: Intent): Uri? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(Intent.EXTRA_STREAM)
        }
    }

    private fun readMultipleStreamUris(intent: Intent): List<Uri> {
        val list = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM)
        }
        return list ?: emptyList()
    }

    private fun readClipDataUris(clipData: ClipData?): List<Uri> {
        if (clipData == null) return emptyList()
        val uris = ArrayList<Uri>(clipData.itemCount)
        for (i in 0 until clipData.itemCount) {
            clipData.getItemAt(i)?.uri?.let(uris::add)
        }
        return uris
    }

    private fun isSupportedScheme(uri: Uri): Boolean {
        val scheme = uri.scheme?.lowercase()
        return scheme == ContentResolver.SCHEME_CONTENT || scheme == ContentResolver.SCHEME_FILE
    }

    private fun safeGetMimeType(resolver: ContentResolver, uri: Uri): String? {
        return try {
            resolver.getType(uri)?.lowercase()
        } catch (_: Exception) {
            null
        }
    }

    private fun isAllowedMediaMime(mimeType: String?): Boolean {
        if (mimeType.isNullOrBlank()) return true
        return mimeType.startsWith("image/") ||
            mimeType.startsWith("video/") ||
            mimeType == "application/octet-stream" ||
            mimeType == "*/*"
    }

    private fun isUriReadable(resolver: ContentResolver, uri: Uri): Boolean {
        return try {
            resolver.openInputStream(uri)?.use { true } ?: false
        } catch (_: SecurityException) {
            false
        } catch (_: Exception) {
            false
        }
    }
}