package com.example.date_resolver

/**
 * Pure video container classification (V2.5 Part 2). No Android imports,
 * so it is unit-testable on the JVM like Mp4BoxDatePatcher.
 * Priority is always: sniffed hint, then provider MIME, then extension.
 */
data class VideoKind(
    val hint: String,
    val mimeType: String,
    val isMp4Container: Boolean,
)

object VideoFormatClassifier {

    val MP4 = VideoKind("MP4", "video/mp4", true)
    val MOV = VideoKind("MOV", "video/quicktime", true)
    val WEBM = VideoKind("WEBM", "video/webm", false)
    val MKV = VideoKind("MKV", "video/x-matroska", false)
    val THREE_GP = VideoKind("3GP", "video/3gpp", false)
    val AVI = VideoKind("AVI", "video/x-msvideo", false)
    val OTHER = VideoKind("VIDEO", "video/mp4", false)

    private val byHint = mapOf(
        "MP4" to MP4, "M4V" to MP4, "MOV" to MOV, "WEBM" to WEBM,
        "MKV" to MKV, "3GP" to THREE_GP, "3GPP" to THREE_GP, "AVI" to AVI,
    )

    private val byMime = mapOf(
        "video/mp4" to MP4, "video/quicktime" to MOV, "video/webm" to WEBM,
        "video/x-matroska" to MKV, "video/mkv" to MKV,
        "video/3gpp" to THREE_GP, "video/x-msvideo" to AVI, "video/avi" to AVI,
    )

    private val byExtension = mapOf(
        ".mp4" to MP4, ".m4v" to MP4, ".mov" to MOV, ".webm" to WEBM,
        ".mkv" to MKV, ".3gp" to THREE_GP, ".3gpp" to THREE_GP, ".avi" to AVI,
    )

    fun isVideoMime(mime: String?): Boolean =
        mime?.trim()?.lowercase()?.startsWith("video/") == true

    fun fromHint(hint: String?): VideoKind? =
        byHint[hint?.trim()?.uppercase()]

    fun fromMime(mime: String?): VideoKind? =
        byMime[mime?.trim()?.lowercase()]

    fun fromExtension(extension: String?): VideoKind? {
        val ext = extension?.trim()?.lowercase() ?: return null
        return byExtension[if (ext.startsWith(".")) ext else ".$ext"]
    }

    /** Lowercase extension (with dot) of a file name, or "" when none. */
    fun extensionOf(name: String?): String {
        val tail = name?.substringAfterLast('/')?.substringAfterLast('\\') ?: return ""
        val dot = tail.lastIndexOf('.')
        return if (dot > 0 && dot < tail.length - 1) tail.substring(dot).lowercase() else ""
    }

    /**
     * Best-effort kind for one item: sniffed [hint] wins (real bytes beat
     * names, the V1 rule), then provider [mime], then extension/name.
     * Returns OTHER for a video MIME we do not know by name.
     */
    fun classify(mime: String?, nameOrExtension: String?, hint: String?): VideoKind? {
        fromHint(hint)?.let { return it }
        fromMime(mime)?.let { return it }
        fromExtension(
            if (nameOrExtension?.contains('.') == true) extensionOf(nameOrExtension)
            else nameOrExtension,
        )?.let { return it }
        return if (isVideoMime(mime)) OTHER else null
    }

    /** True when bytes/MIME prove video; extension alone only if MIME unknown. */
    fun isVideo(mime: String?, name: String?, hint: String?): Boolean {
        if (fromHint(hint) != null || isVideoMime(mime)) return true
        return mime.isNullOrBlank() && fromExtension(extensionOf(name)) != null
    }
}
