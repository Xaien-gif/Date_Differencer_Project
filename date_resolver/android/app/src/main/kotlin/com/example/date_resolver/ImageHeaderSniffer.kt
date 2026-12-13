package com.example.date_resolver

import android.content.ContentResolver
import android.net.Uri

data class ImageHeaderInfo(
    val realFormatHint: String?,
    val isAnimated: Boolean,
)

object ImageHeaderSniffer {
    private const val MAX_PEEK_BYTES = 8192

    fun sniff(resolver: ContentResolver, uri: Uri): ImageHeaderInfo {
        val bytes = readHeaderBytes(resolver, uri)
        if (bytes.isEmpty()) return ImageHeaderInfo(null, false)

        if (isJpeg(bytes)) return ImageHeaderInfo("JPG", false)
        if (isPng(bytes)) return ImageHeaderInfo("PNG", hasPngAcTlChunk(bytes))
        if (isWebp(bytes)) return ImageHeaderInfo("WEBP", isAnimatedWebp(bytes))
        if (isGif(bytes)) return ImageHeaderInfo("GIF", isAnimatedGif(bytes))

        detectIsoBmff(bytes)?.let { return it }

        if (bytes.size >= 2 && bytes[0] == 'B'.code.toByte() && bytes[1] == 'M'.code.toByte()) {
            return ImageHeaderInfo("BMP", false)
        }
        return ImageHeaderInfo(null, false)
    }

    private fun readHeaderBytes(resolver: ContentResolver, uri: Uri): ByteArray {
        return try {
            resolver.openInputStream(uri)?.use { input ->
                val buffer = ByteArray(MAX_PEEK_BYTES)
                var total = 0
                while (total < MAX_PEEK_BYTES) {
                    val count = input.read(buffer, total, MAX_PEEK_BYTES - total)
                    if (count <= 0) break
                    total += count
                }
                buffer.copyOf(total)
            } ?: ByteArray(0)
        } catch (_: Exception) {
            ByteArray(0)
        }
    }

    private fun isJpeg(b: ByteArray): Boolean {
        return b.size >= 3 &&
            (b[0].toInt() and 0xFF) == 0xFF &&
            (b[1].toInt() and 0xFF) == 0xD8 &&
            (b[2].toInt() and 0xFF) == 0xFF
    }

    private fun isPng(b: ByteArray): Boolean {
        if (b.size < 8) return false
        val sig = intArrayOf(0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)
        return sig.indices.all { (b[it].toInt() and 0xFF) == sig[it] }
    }

    private fun hasPngAcTlChunk(b: ByteArray): Boolean {
        var offset = 8
        while (offset + 8 <= b.size) {
            val len = ((b[offset].toLong() and 0xFFL) shl 24) or
                ((b[offset + 1].toLong() and 0xFFL) shl 16) or
                ((b[offset + 2].toLong() and 0xFFL) shl 8) or
                (b[offset + 3].toLong() and 0xFFL)
            val type = ascii(b, offset + 4, 4)
            if (type == "acTL") return true
            if (type == "IDAT" || type == "IEND") return false
            val next = offset.toLong() + 12L + len
            if (next <= offset || next > b.size) return false
            offset = next.toInt()
        }
        return false
    }

    private fun isWebp(b: ByteArray): Boolean {
        return b.size >= 12 && ascii(b, 0, 4) == "RIFF" && ascii(b, 8, 4) == "WEBP"
    }

    private fun isAnimatedWebp(b: ByteArray): Boolean {
        var offset = 12
        while (offset + 8 <= b.size) {
            val id = ascii(b, offset, 4)
            val size = (b[offset + 4].toLong() and 0xFFL) or
                ((b[offset + 5].toLong() and 0xFFL) shl 8) or
                ((b[offset + 6].toLong() and 0xFFL) shl 16) or
                ((b[offset + 7].toLong() and 0xFFL) shl 24)
            if (id == "VP8X" && offset + 8 < b.size && (b[offset + 8].toInt() and 0x02) != 0) {
                return true
            }
            if (id == "ANIM") return true
            val next = offset.toLong() + 8L + size + (size and 1L)
            if (next <= offset || next > b.size) break
            offset = next.toInt()
        }
        return false
    }

    private fun isGif(b: ByteArray): Boolean {
        if (b.size < 6) return false
        val header = ascii(b, 0, 6)
        return header == "GIF87a" || header == "GIF89a"
    }

    private fun isAnimatedGif(b: ByteArray): Boolean {
        if (containsAscii(b, "NETSCAPE2.0") || containsAscii(b, "ANIMEXTS1.0")) return true
        var gceCount = 0
        var i = 0
        while (i + 7 < b.size) {
            if ((b[i].toInt() and 0xFF) == 0x21 &&
                (b[i + 1].toInt() and 0xFF) == 0xF9 &&
                (b[i + 2].toInt() and 0xFF) == 0x04 &&
                (b[i + 7].toInt() and 0xFF) == 0x00
            ) {
                gceCount++
                if (gceCount >= 2) return true
                i += 8
            } else {
                i++
            }
        }
        return false
    }

    private fun detectIsoBmff(b: ByteArray): ImageHeaderInfo? {
        if (b.size < 12 || ascii(b, 4, 4) != "ftyp") return null
        return when (ascii(b, 8, 4)) {
            "heic", "heix", "hevc", "hevx", "mif1" -> ImageHeaderInfo("HEIC", false)
            "msf1" -> ImageHeaderInfo("HEIC", true)
            "avif" -> ImageHeaderInfo("AVIF", false)
            "avis" -> ImageHeaderInfo("AVIF", true)
            else -> null
        }
    }

    private fun ascii(b: ByteArray, start: Int, len: Int): String {
        return String(b, start, len, Charsets.US_ASCII)
    }

    private fun containsAscii(b: ByteArray, target: String): Boolean {
        val needle = target.toByteArray(Charsets.US_ASCII)
        if (b.size < needle.size) return false
        outer@ for (i in 0..(b.size - needle.size)) {
            for (j in needle.indices) {
                if (b[i + j] != needle[j]) continue@outer
            }
            return true
        }
        return false
    }
}