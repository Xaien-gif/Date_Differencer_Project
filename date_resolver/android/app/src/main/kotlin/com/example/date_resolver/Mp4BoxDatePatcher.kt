package com.example.date_resolver

import java.io.File
import java.io.IOException
import java.io.RandomAccessFile

/**
 * Patches creation/modification timestamps inside MP4/MOV boxes on disk.
 * Only small box headers are read; payloads (e.g. mdat) are seek-skipped.
 */
object Mp4BoxDatePatcher {

    // Seconds between the QuickTime epoch (1904-01-01 UTC) and Unix epoch.
    const val EPOCH_OFFSET_SEC = 2_082_844_800L

    private data class Box(val type: String, val start: Long, val headerSize: Long, val end: Long) {
        val contentStart: Long get() = start + headerSize
    }

    /**
     * Overwrites creation/modification in mvhd and every tkhd (MP4 epoch),
     * then re-opens and verifies. False if no mvhd or verification fails.
     */
    fun patchDates(file: File, targetUnixSec: Long): Boolean {
        val mp4Sec = targetUnixSec + EPOCH_OFFSET_SEC
        var patched = 0
        RandomAccessFile(file, "rw").use { raf ->
            forEachHeaderBox(raf) { box ->
                writeHeaderTimes(raf, box, mp4Sec)
                patched++
            }
        }
        return patched > 0 && verifyDates(file, targetUnixSec)
    }

    /**
     * Independent read-back: fresh read-only open and full re-parse. True only
     * when an mvhd exists and mvhd + every tkhd time equals the expected value.
     */
    fun verifyDates(file: File, expectedUnixSec: Long): Boolean {
        val expectedMp4 = expectedUnixSec + EPOCH_OFFSET_SEC
        var sawMvhd = false
        var allMatch = true
        RandomAccessFile(file, "r").use { raf ->
            forEachHeaderBox(raf) { box ->
                if (box.type == "mvhd") sawMvhd = true
                if (!timesMatch(readHeaderTimes(raf, box), expectedMp4)) allMatch = false
            }
        }
        return sawMvhd && allMatch
    }

    /** Reads mvhd creation_time back as Unix seconds, or null if no mvhd. */
    fun readMvhdCreationUnixSec(file: File): Long? {
        var result: Long? = null
        RandomAccessFile(file, "r").use { raf ->
            forEachHeaderBox(raf) { box ->
                if (box.type == "mvhd") result = readHeaderTimes(raf, box).first - EPOCH_OFFSET_SEC
            }
        }
        return result
    }

    private fun timesMatch(times: Pair<Long, Long>, expectedMp4: Long): Boolean =
        times.first == expectedMp4 && times.second == expectedMp4

    // Invokes onHeader for moov's mvhd and each trak's tkhd, in file order.
    private fun forEachHeaderBox(raf: RandomAccessFile, onHeader: (Box) -> Unit) {
        walkBoxes(raf, 0L, raf.length()) { _, box ->
            if (box.type == "moov") {
                walkBoxes(raf, box.contentStart, box.end) { _, child ->
                    when (child.type) {
                        "mvhd" -> onHeader(child)
                        "trak" -> walkBoxes(raf, child.contentStart, child.end) { _, track ->
                            if (track.type == "tkhd") onHeader(track)
                        }
                    }
                }
            }
        }
    }

    // Visits each direct child box in [contentStart, end). Next iteration seeks
    // straight to box.end, so large payloads are skipped, never read.
    private fun walkBoxes(
        raf: RandomAccessFile,
        contentStart: Long,
        end: Long,
        handler: (RandomAccessFile, Box) -> Unit
    ) {
        var cursor = contentStart
        while (true) {
            val box = readHeader(raf, cursor, end) ?: return
            handler(raf, box)
            cursor = box.end
        }
    }

    private fun readHeader(raf: RandomAccessFile, start: Long, limitEnd: Long): Box? {
        if (start >= limitEnd) return null
        if (start + 8 > limitEnd) throw IOException("Truncated box header at $start")
        raf.seek(start)
        val size32 = raf.readInt()
        val typeBytes = ByteArray(4).also { raf.readFully(it) }
        val type = typeBytes.toString(Charsets.US_ASCII)
        var headerSize = 8L
        var boxSize = size32.toLong() and 0xFFFF_FFFFL
        if (size32 == 1) { // 64-bit largesize follows the type
            if (start + 16 > limitEnd) throw IOException("Truncated largesize header at $start")
            headerSize = 16L
            boxSize = raf.readLong()
        }
        if (boxSize == 0L) boxSize = limitEnd - start // box extends to parent end
        if (boxSize < headerSize) throw IOException("Invalid size $boxSize for box $type")
        val end = start + boxSize
        if (end > limitEnd) throw IOException("Box $type at $start extends past end of file")
        return Box(type, start, headerSize, end)
    }

    private fun requireFits(box: Box, bytesFromContent: Long) {
        if (box.contentStart + bytesFromContent > box.end) throw IOException("Truncated ${box.type} box at ${box.start}")
    }

    private fun writeHeaderTimes(raf: RandomAccessFile, box: Box, mp4Sec: Long) {
        requireFits(box, 4)
        raf.seek(box.contentStart)
        val version = raf.read()
        raf.seek(box.contentStart + 4) // skip version(1) + flags(3)
        when (version) {
            1 -> {
                requireFits(box, 4 + 16)
                raf.writeLong(mp4Sec)
                raf.writeLong(mp4Sec)
            }
            0 -> {
                requireFits(box, 4 + 8)
                if (mp4Sec < 0 || mp4Sec > 0xFFFF_FFFFL) throw IllegalArgumentException("MP4 seconds out of 32-bit range: $mp4Sec")
                raf.writeInt(mp4Sec.toInt())
                raf.writeInt(mp4Sec.toInt())
            }
            else -> throw IOException("Unsupported ${box.type} version $version")
        }
    }

    private fun readHeaderTimes(raf: RandomAccessFile, box: Box): Pair<Long, Long> {
        requireFits(box, 4)
        raf.seek(box.contentStart)
        val version = raf.read()
        raf.seek(box.contentStart + 4) // skip version(1) + flags(3)
        return when (version) {
            1 -> {
                requireFits(box, 4 + 16)
                Pair(raf.readLong(), raf.readLong())
            }
            0 -> {
                requireFits(box, 4 + 8)
                Pair(
                    raf.readInt().toLong() and 0xFFFF_FFFFL,
                    raf.readInt().toLong() and 0xFFFF_FFFFL
                )
            }
            else -> throw IOException("Unsupported ${box.type} version $version")
        }
    }
}
