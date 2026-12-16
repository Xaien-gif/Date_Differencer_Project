package com.example.date_resolver

import android.content.Context
import android.net.Uri
import java.io.FileInputStream
import java.io.IOException
import java.nio.ByteBuffer
import java.nio.channels.FileChannel

/**
 * V3.1: MP4/MOV mvhd creation-time read over a seekable descriptor.
 * Split out of MetadataSniffer to keep both files <=170 lines.
 * Best-effort: any failure returns null, never throws.
 */
object Mp4CreationSniffer {
    private const val QUICKTIME_EPOCH_OFFSET_SEC = 2_082_844_800L

    fun sniffMediaCreatedSec(context: Context, uri: Uri): Long? =
        try {
            context.contentResolver.openFileDescriptor(uri, "r")?.use { pfd ->
                FileInputStream(pfd.fileDescriptor).channel.use { channel ->
                    val limit = channel.size()
                    val moov = findBox(channel, 0L, limit, "moov") ?: return null
                    val mvhd = findBox(channel, moov.contentStart, moov.end, "mvhd") ?: return null
                    readMvhdCreationSec(channel, mvhd)
                }
            }
        } catch (_: Exception) {
            null
        }

    private data class Mp4Box(val type: String, val start: Long, val headerSize: Long, val end: Long) {
        val contentStart: Long get() = start + headerSize
    }

    private fun findBox(channel: FileChannel, rangeStart: Long, rangeEnd: Long, wanted: String): Mp4Box? {
        var start = rangeStart
        while (start + 8 <= rangeEnd) {
            val box = readBoxHeader(channel, start, rangeEnd) ?: return null
            if (box.type == wanted) return box
            start = box.end
        }
        return null
    }

    private fun readBoxHeader(channel: FileChannel, start: Long, limitEnd: Long): Mp4Box? {
        val head = readFullyAt(channel, start, 8) ?: return null
        val buf = ByteBuffer.wrap(head)
        val size32 = buf.int
        val type = String(head, 4, 4, Charsets.US_ASCII)
        var headerSize = 8L
        var boxSize = size32.toLong() and 0xFFFF_FFFFL
        if (size32 == 1) {
            val wide = readFullyAt(channel, start + 8, 8) ?: return null
            headerSize = 16L
            boxSize = ByteBuffer.wrap(wide).long
        }
        if (boxSize == 0L) boxSize = limitEnd - start
        if (boxSize < headerSize) return null
        val end = start + boxSize
        if (end > limitEnd) return null
        return Mp4Box(type, start, headerSize, end)
    }

    private fun readMvhdCreationSec(channel: FileChannel, mvhd: Mp4Box): Long? {
        val version = readFullyAt(channel, mvhd.contentStart, 1)?.get(0)?.toInt()?.and(0xFF) ?: return null
        val qtSec = when (version) {
            1 -> ByteBuffer.wrap(readFullyAt(channel, mvhd.contentStart + 4, 8) ?: return null).long
            0 -> ByteBuffer.wrap(readFullyAt(channel, mvhd.contentStart + 4, 4) ?: return null).int.toLong() and 0xFFFF_FFFFL
            else -> return null
        }
        val unixSec = qtSec - QUICKTIME_EPOCH_OFFSET_SEC
        return unixSec.takeIf { it > 0L }
    }

    private fun readFullyAt(channel: FileChannel, position: Long, count: Int): ByteArray? {
        val bytes = ByteArray(count)
        val buf = ByteBuffer.wrap(bytes)
        var pos = position
        while (buf.hasRemaining()) {
            val read = channel.read(buf, pos)
            if (read < 0) throw IOException("Unexpected EOF at $pos")
            pos += read
        }
        return bytes
    }
}
